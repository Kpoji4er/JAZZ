import assert from 'node:assert/strict';
import test from 'node:test';
import { announcement, publish } from './discord-suite-release.mjs';

const tagName = 'v0.20.6255';
const url = 'https://github.com/Kpoji4er/JAZZ/releases/tag/' + tagName;
const release = {
  isDraft: false, name: 'JAZZ 0.20-6255', tagName, url,
  body: '# JAZZ 0.20-6255\r\n\r\n## Изменения\r\n\r\n- Исправлены модели SIG.\r\n\r\n' +
    '## Установка\r\n\r\nРаспакуйте ZIP.\r\n\r\n## Проверка\r\n\r\nПроверено в игре.',
  assets: ['core.zip', 'assets-part01.zip', 'assets-part02.zip', 'units.zip', 'maps.zip',
    'SHA256SUMS', 'jazz-release-' + tagName + '.json'].map(name => ({name, url: url + '/' + name})),
};
const webhook = 'https://discord.com/api/webhooks/1/example';
const oldId = '123456789012345678';
const legacy = { title: release.name, url, description: 'assets-part01.zip SHA256SUMS' };

function discord(embed = legacy) {
  const calls = [];
  async function request(target, options) {
    const { method, body } = options;
    calls.push({ method, target, payload: body && JSON.parse(body) });
    const id = method === 'POST' ? String(calls.length) : oldId;
    return Response.json({ id, channel_id: 'channel', embeds: [embed] });
  }
  return { calls, request };
}

test.beforeEach(t => { t.mock.method(console, 'log', () => {}); });

test('one changelog followed by one complete download post', async () => {
  const {calls, request} = discord();
  await publish(release, webhook, '', request);
  assert.deepEqual(calls.map(c => c.method), ['POST', 'POST']);
  const [first, second] = calls.map(c => c.payload.embeds[0]);
  assert.match(first.description, /модели SIG/);
  assert.match(first.description, /Проверено в игре/);
  assert.doesNotMatch(first.description, /Установка|Распакуйте|SHA256SUMS|\.zip/);
  assert.match(second.description, /Распакуйте ZIP/);
  for (const asset of release.assets) assert.ok(second.description.includes(asset.url));
  for (const c of calls) {
    assert.equal(c.target.searchParams.get('wait'), 'true');
    assert.deepEqual(c.payload.allowed_mentions.parse, []);
  }
});

test('convert the existing post in place, then send links', async () => {
  const {calls, request} = discord();
  await publish(release, webhook, oldId, request);
  assert.deepEqual(calls.map(c => c.method), ['GET', 'PATCH', 'POST']);
  assert.equal(calls[0].target.href, webhook + '/messages/' + oldId);
  assert.equal(calls[1].target.href, calls[0].target.href);
  assert.deepEqual(calls.slice(1).map(c => c.payload), announcement(release));
});

test('do not overwrite other releases or repeat a completed repair', async () => {
  for (const embed of [{...legacy, url: url + '0'}, ...announcement(release).map(p => p.embeds[0])]) {
    const {calls, request} = discord(embed);
    await assert.rejects(publish(release, webhook, oldId, request), /original links/);
    assert.deepEqual(calls.map(c => c.method), ['GET']);
  }
});

test('a rejected changelog must never be followed by links', async () => {
  const calls = [];
  await assert.rejects(publish(release, webhook, '', async (_, {method}) => {
    calls.push(method);
    return new Response(null, {status: 403});
  }), /HTTP 403/);
  assert.deepEqual(calls, ['POST']);
});

test('validate both posts before sending anything', async () => {
  const {calls, request} = discord();
  for (const bad of [{isDraft:true}, {body:''}, {body:'# JAZZ 0.20-6255'},
    {body:'x'.repeat(4097)}, {assets: []}, {assets: release.assets.slice(0, 6)}]) {
    await assert.rejects(publish({...release, ...bad}, webhook, '', request));
  }
  await assert.rejects(publish(release, webhook, '../bad', request), /message ID/);
  assert.equal(calls.length, 0);
});
