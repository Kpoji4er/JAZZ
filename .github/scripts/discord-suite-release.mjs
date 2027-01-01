// Explicit dispatch only, after the suite downloads have been verified.
import fs from 'node:fs';
import { pathToFileURL } from 'node:url';

function message(title, description, url) {
  if (!title || title.length > 256 || !description || description.length > 4096) {
    throw new Error('Invalid Discord embed length');
  }
  return {
    allowed_mentions: { parse: [] },
    embeds: [{ title, ...(url && { url }), description, color: 0xb49a60 }],
  };
}

export function announcement(release) {
  if (release.isDraft !== false || !/^v\d+\.\d+\.\d+$/.test(release.tagName)) {
    throw new Error('Published suite release required');
  }
  const assets = release.assets.filter(a => /\.zip$|\.json$|^SHA256SUMS$/.test(a.name));
  if (assets.length < 6 || assets.some(a => !a.url) ||
      !assets.some(a => a.name === 'SHA256SUMS') ||
      !assets.some(a => a.name === 'jazz-release-' + release.tagName + '.json')) {
    throw new Error('Suite assets incomplete');
  }

  // Keep the release notes in the first post and the installation links in the second.
  const sections = (release.body || '').replaceAll('\r\n', '\n').trim()
    .replace(/^#\s+JAZZ[^\n]*(?:\n|$)/i, '')
    .split(/(?=^## )/m);
  const install = section => /^## (?:Установка|Скачивание|Downloads?|Installation)\s*$/im.test(section);
  const format = parts => parts.join('').replace(/^## (.+)$/gm, '**$1**').trim();
  const changes = format(sections.filter(section => !install(section)));
  const instructions = format(sections.filter(install));
  if (!changes) throw new Error('Missing release changelog');
  const downloads = [
    '[Страница релиза](' + release.url + ')', '',
    ...assets.map(a => '[' + a.name + '](' + a.url + ')'), '',
    instructions || 'Скачайте все ZIP комплекта и распакуйте в общий каталог Mods. Нужны все части JAZZ-assets. Склеивать архивы не нужно.',
  ].join('\n');
  const prefix = release.isPrerelease ? 'Предварительный релиз · ' : '';
  return [
    message(prefix + release.name + ' · Изменения', changes),
    message(release.name + ' · Скачать', downloads, release.url),
  ];
}

export async function publish(release, webhook, replaceId = '', request = fetch) {
  const [changes, downloads] = announcement(release);
  const base = new URL(webhook);
  if (base.protocol !== 'https:' || !['discord.com', 'discordapp.com'].includes(base.hostname) ||
      !/^\/api\/(?:v\d+\/)?webhooks\/\d+\/[^/]+\/?$/.test(base.pathname)) {
    throw new Error('Invalid Discord webhook');
  }
  if (replaceId && !/^\d{17,20}$/.test(replaceId)) throw new Error('Invalid message ID');

  async function send(method, payload, id) {
    const url = new URL(base);
    if (id) url.pathname = url.pathname.replace(/\/$/, '') + '/messages/' + id;
    if (method === 'POST') url.searchParams.set('wait', 'true');
    const response = await request(url, {
      method, redirect: 'error',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });
    if (!response.ok) throw new Error('Discord ' + method + ' HTTP ' + response.status);
    const result = await response.json();
    if (!result.id || !result.channel_id || (id && result.id !== id)) {
      throw new Error('Unconfirmed Discord message');
    }
    return result;
  }

  if (replaceId) {
    const old = await send('GET', undefined, replaceId);
    const embed = old.embeds?.[0];
    // Only upgrade the old, single-post announcement of this specific release.
    if (old.content || old.embeds?.length !== 1 || embed?.url !== release.url ||
        embed.title !== release.name || !embed.description?.includes('SHA256SUMS')) {
      throw new Error('Target is not the original links post for this release');
    }
  }
  const first = replaceId ? await send('PATCH', changes, replaceId) : await send('POST', changes);
  console.log(JSON.stringify({ status: replaceId ? 'edited' : 'sent', part: 'changelog',
    tag: release.tagName, message_id: first.id, channel_id: first.channel_id }));
  const second = await send('POST', downloads);
  if (first.channel_id !== second.channel_id || first.id === second.id) {
    throw new Error('Unexpected Discord message pair');
  }
  console.log(JSON.stringify({ status: 'sent', part: 'downloads',
    tag: release.tagName, message_id: second.id, channel_id: second.channel_id }));
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const release = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
  if (process.argv.includes('--dry-run')) {
    console.log(JSON.stringify(announcement(release), null, 2));
  } else {
    await publish(release, process.env.DISCORD_WEBHOOK_URL, process.env.REPLACE_LINKS_MESSAGE_ID);
  }
}
