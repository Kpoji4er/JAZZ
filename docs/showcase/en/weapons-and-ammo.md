# Weapons and components

## Inspecting a weapon

Rotate the SIG to see the outside of the stock from both sides. The Korth preview shows each barrel and grip combination. On the Mk 14 EBR, the shorter magazine sits closer to the body. Flashlight options in the workshop now say whether the light is on or off.

The M14 and M21 are one rifle on the existing models. The sniper kit costs 1000 parts, fits the existing ART scope, renames the rifle M-21, switches it to the sniper class, disables automatic fire, and raises grouping to 45. The shop keeps the M14. The modify cabinet has not been checked in game yet.


## Visual fixes, 28 September 2026

Fixed short-barrel previews for the M4 and M16A4. The M14 optics mount now follows the optic, and its bipod attaches to the gas cylinder. EBR attachments use its RIS rails; the M203 option was removed. Corrected the pale Vz.58 grip border, refined AK-103 smoothing, and refreshed icons including the coloured M14 MkIII. Installed locally; acceptance in a fresh game process is still pending.


The local visual update dated 27 September 2026 adjusts hard joins and materials on the AK-103, Mk14 EBR and Vz.58, slightly darkens M14 wood and R4 metal, and gives the standard M14 an AK-style bipod model. Seven weapon icons were rendered again. In-game acceptance is still pending, including a fresh check of the M4 short barrel.

The local M14 update dated 27 September 2026 assigns Mk14 EBR to T3-1. The standard M14 keeps only a bipod in its underbarrel slot; lights sit by the barrel without a separate rail. Attachment placement and a subtle wood sheen were adjusted, and EBR/Mk III mesh faces were repaired. In-game acceptance is still pending.

AK-74M and AK-105: the local material adjustment dated 2026-09-27 brings their tones closer. AK-74M has reduced gloss, especially on polymer; AK-105 metal is slightly lighter and glossier. Comparison under in-game lighting is still pending.

The Vektor R4 joins early Tier 2: a heavy, reliable 5.56 mm rifle with a 35-round magazine and standard iron sights. Legion troops receive it as regular service equipment from Tier 2-1, with a selection weight comparable to AK rifles. Bobby Ray stocks it for 5500. This local addition still awaits in-game acceptance.

The AK-103 update dated 27 September 2026 restores its original dust cover and surface detail, rebakes normal maps to remove false ripples in stock highlights, and refreshes the icon. Both stock positions and weapon stats are preserved. The new appearance has been checked in offline renders; in-game confirmation is still required.

The local model corrections dated 23 September 2026 await in-game acceptance: fixed M14-family barrels, independent M4 barrel and handguard choices, M4/M16 front sights that leave with the iron-sight module, and RIS requirements for fore-end attachments. The M16 keeps its standard stock; M4/M16 use the straight vanilla 20-round magazine model. These changes have not yet been rechecked in game.

[Overview](home.md) · [Weapon classes](weapon-classes.md) · [Русский](../ru/weapons-and-ammo.md)

## Tier and sub-tier

AK74M, AK105, SR-3M and L42A1 enter the test roster through suitable Legion loadouts and Bobby Ray's catalog. One Ivan loadout also uses AK74M. Prices and combat stats remain provisional; Mosin variants keep their existing availability gates.

The PU scope fits only the long sniper Mosin. Remove it before switching to the M38 or Obrez configuration.

The weapon condition percentage in the bottom panel and inventory uses the same current resource value. This display fix does not change wear or repair costs.

A **tier** is a noticeable power band inside a class. Moving up a major tier raises overall combat value; it does not have to raise every individual stat.

A **sub-tier** orders close variants (magazine, RoF, range, reliability, modules) without a major-tier power jump.

`UNIQ` means a unique variant. Items with no tier are quest/technical or not yet classified.

## How to read the stats

The AK-47 and AKM have a nominal cyclic rate of 600 rounds per minute: a short burst fires 3 rounds and a long burst fires 6.

| Field | Meaning |
| --- | --- |
| Damage | Base damage per bullet before armor and other effects. |
| Penetration | Armor class scale 1–5; ammo sets class plus a fractional tenth-step bonus. A loaded weapon shows the same number as its ammo (e.g. `.30 Cal` **1.6**). |
| Mag | Magazine capacity. |
| AP shot / reload | Attack tempo and upkeep cost. |
| Aim | Aim clicks × value per click. |
| BDR / range | End of the effective zone / hard shot limit. The Overwatch number on the card is cone width **at BDR**; closer is wider, max range is a strip. |
| Accuracy hold | How well precision holds past the effective zone (read with BDR and range). Machine guns drop over about **16 tiles** after that zone, not across the full max range. |
| Recoil | How hard follow-up bullets lose accuracy; lower is easier to control. Platform mass, size, and cyclic rate differentiate guns in the same caliber (compact/high-RPM SMGs climb harder than heavy low-RPM ones). |
| Modes | Single, burst, auto, and special actions. |

The `Handling` weapon stat has been removed from weapons and UI.

## Resource and servicing
Regular repair restores current resource only; it does not restore lost reliability capacity. Vicki’s Elbow Grease restores **1% of current resource per hour** on equipped weapons and armor — it does not restore lost maximum wear. Ordinary **Parts** in Item Repair are billed from **condition percent** (about 1 Part per ~5% restored), not from the large absolute weapon-resource pool. **Barrel Parts** are used for barrel work; if a removable scope is installed, repair also costs **Scope Parts**. Scrapping a firearm yields ordinary **Parts** (from the weapon’s scrap value) into the squad bag; a successful Mechanical roll can also grant **Barrel Parts** equal to the barrel’s install cost (typically 1–3), not the modification price. The weapon card shows effective jam chance: it respects the **weapon’s own Reliability** (about 5…95; at **95** even poor ammo adds no base jam) and its ammunition, but peaks near 5% on a perfect gun (and at most ~7-10% in the high-80s band) even with poor ammo. Current condition and permanently lost maximum resource add risk through soft steps (full worse wear + half the other); an MP40 is roughly 0% / 2% / 7% at 100% / 90% / 80% condition after a smooth -5pp softener at perfect service, mid wear on a reliable gun stays around ~8% dry / ≤~20% in rain, and reaches 100% only when fully broken. Mechanical reduces the result. **Unjam** costs **4…1 AP** by Mechanical. A failed merc unjam can cut max resource by 1–3%; NPC/AI clear jams without that wear. Removable attachments become inventory items when successfully removed; the rollover title lists which firearms they fit (including magazines), and hovering or dragging highlights compatible weapons. Identical modules (several bipods of the same type) stack in the squad bag and survive bag sort and save/load; different modules (collimator vs compensator) do not merge. Reinstall via the modification cabinet or drag-and-drop (Mechanical ≥30, grenade launcher ≥40 — best Mechanical in the squad). A failed removal always cuts max by 1%; on a worn gun the module may **break** (scopes salvage as Scope Parts). An **integrated suppressor** (PB, Val, MP5SD, etc.) is part of the gun: it cannot be removed and is not ejected when the weapon is scrapped.

## Crafting ammo
Ammo crafting makes only **handloaded** JAZZ rounds and **12-gauge saltshot**. Handloads are not junk below Poor: they are an **alternative to ordinary FMJ** — jam/reliability better than Poor, worse than FMJ, with hollow-point-like crits and a bit more penetration. Factory FMJ/AP/match stay loot, city market stalls (including Ernie’s smuggler market: a handful of 7.62×39 FMJ or 12-gauge buckshot), and Bobby Ray. Each batch costs **100 Parts** plus powder; yield depends on caliber (9×18=50, 9×19=40, .45=30, intermediate rifle=30, full-power 7.62 and 9×39=20, salt=20). Powder also comes from grenadiers and GL troops, from snipping TNT/C4/PETN bricks (2/3/4 powder), and sometimes as a whole brick when you disarm a mine. Thrown proximity C4 sits as a mine and blows when someone steps into its tile.

## Per-round top-up
Tube-fed shotguns, break-actions, and revolvers use normal Reload when empty. Once they hold at least one round, that same slot becomes **Top up** and loads exactly one round for a rounded-up share of the full reload cost (minimum 1 AP). AA12 and USAS-12 retain full reloads because they use detachable magazines. The flare gun has its own fire button; flare cartridges reload from the backpack or ammo row. Spare bandages and morphine salvage one item at a time for **1 Meds** in the squad bag.

**12-gauge shells:** ammo type sets the pellet packet — buckshot ≈9, birdshot/salt ≈20; slug is a single projectile. **Saltshot** immediately fills **Pain** to the cap (8) on a non-graze hit, even when armor absorbs all damage.

## Disposable launchers
**M72 LAW** has one embedded shot: it cannot be reloaded or repaired. After any shot that is fired, including a mishap, the launcher leaves the inventory and a visible empty tube remains on the ground. The **RPG-7** remains reusable and reloads separate rounds from the backpack. The last round is fully consumed: no leftover `0/1` dummy, and Reload will not spend AP on an empty stack.

Loadout ammo stacks do not grow past the pocket cap. If a stack is already over that cap, the extra rounds go to the **squad bag** instead of disappearing.

Enemy corpses do not leave a full belt in the gun: loaded rounds are capped by difficulty, harder on machine guns. **First Blood** keeps about half an MG magazine, **Commando** about a third, **Mission Impossible** about a fifth (PKM 100 → **50 / 30 / 18**). If the fighter already spent past that cap, you get the real remainder. Spare pocket ammo is still uncommon.

## Components

- **Optics** — change weapon **specialization**, not flat CTH: aim clicks, zone shift and optic AimAccuracy% **only after** enough aim; strong scopes hurt up close even on snap.
- **Reflex sights** — better **vs irons**: `MinAim` + −1 MaxAim + CloseRange soft; AimAccuracy% 120→160 from aim≥1 (~+20% CQB at top); **overwatch** without AA% (Open/Pistol get **2** OW shots). **Eotech** Universal T4: 135 + mid OW.
- **Combat scopes** (2–4×) — **mid** specialization; AimAccuracy% 125→155 gated by AimLevel; mild near; no ShotAP/crit. ACOG unlocks earlier than PSO; at full aim PSO ≈ ACOG.
- **Long scopes** — buff **max aim** (+ long plateau): T1 vintage (PU/2×, AA% ~110); T2 PSO (AA% 155 @ AimLevel 3); T3+ 6×…10× (mild AA% 115→125). ShotAP, crit, near tax.
- **Night scopes** — dark + near/OW tax.
- **Barrels** — effective distance: short better up close (−BDR, near↑, Recoil↑); long better far (+BDR, near-tax, Recoil↓); R ±1 only.
- **Muzzle devices** — compensator = Recoil; suppressor ladder = quiet + StealthKill↑ by tier (pay Grouping/Rel/Jam, no Recoil); M2/M3 flash hider = Recoil + StealthKill, does not silence; chokes = buckshot pattern. No range from muzzle.
- **Bipods** — single `Bipod`: prone CTH+10 and +1 shot before recoil while prone (Under variants match).
- **Side** — flashlight = dark ignore + light (on/off); tac device = light + OW/Mark; laser = distance-capped CTH with falloff after 5 tiles; UV = night laser + stealth.
- **Stocks** — Normal = empty default; Heavy Recoil−5+AimAccuracy%; Light≡Unfolded Recoil+2 (Light cannot fold); folded/no-stock = ShootAP−1 + Recoil+5 + AA↓ + OW+2.
- **Grips** — small & cheap: vertical = Recoil−1 (queue control); tactical / wrap = CloseFactor+5 up close; ergo = AimAccuracy 105%.
- **Magazines** — the number on a magazine is its exact capacity: small = fewer rounds + Reload**−1**/Rel↑; expanded = more rounds + Reload**+1** (no Rel/AA); large = Reload**+2** + Rel−/AA−.
- **Mounts** are paid in parts, not money: dovetail 300, rail or NATO adapter 100, railed handguard 500, full gunsmith conversion 1000. A conversion, and the FN FAL tactical handguard, rename the gun while fitted. An AKM with the folding stock is named AKMS, with the side rail AKMN, and with both AKMSN. The Dragunov SVD, AK-74M, AK-103, AK-105, VSS and AS Val do not take a dovetail: eastern optics fit immediately, western optics after the NATO adapter. Irons, grenade launchers and bipods do not need a mount. Prepared loadouts already include the mount a sight needs.

Full tables:

- [Weapon catalog by tier](../../wiki/weapons/README.md) (currently Russian)
- [All components](../../wiki/weapons/components.md)

Numbers are built from canonical CSVs via `scripts/docs/weapons-docs.mjs` and published to the GitHub Wiki with the showcase — do not hand-edit them on the wiki.

<!-- JAZZ-WEAPON-VZ58-001 -->
### vz. 58

The lightweight Czechoslovak 7.62×39 mm rifle joins T2-2 with a 30-round magazine, an 800 RPM cyclic rate, 4/8-round bursts and a 5 AP shot. Regular Legion troops can carry it, and Bobby Ray stocks it from shop tier two.

Replace its classic furniture with a modern stock, pistol grip and railed handguard. The VZ.58V metal stock, a suppressor and a native magazine with a quick-reload pull loop are also available. The reflex sight and foregrip require the railed handguard. The metal stock folds and unfolds for 4 AP.

A second local Mosin visual pass adjusts the brightness and hue of both M38 and Obrez wood toward the long rifle while preserving the original grain. The earlier forward adjustment to the Obrez support-hand grip remains. The updated in-game appearance still awaits verification.

The vz. 58 uses subdued matte brown furniture. The vz. 58 and R4 models include a fix for missing surfaces.

M16A4 and M4A1 models are slightly larger to seat their magazines. The short M16 barrel ends closer to the handguard; M4 optics sit farther forward while the carry handle keeps its receiver position.

The vz. 58 now has dark wood grain inspired by the AKM and a horizontal side-view inventory icon. Its metal finish and the R4 finish have reduced normal-map relief and higher roughness. A near-degenerate R4 face that produced a zero normal during export was removed. Offline renders were checked; in-game appearance still awaits acceptance.

With the railed handguard, the vz. 58 supports four reflex sights: closed, compact, EOTech and M68.

## Weapon configuration icons

Icons for 178 active weapon models combine photographed native parts: installed magazines, sights, stocks, muzzle devices and other modules appear together in their in-game positions. An unknown component restores the complete standard icon instead of showing a partial assembly. A dovetail, rail, side rail or full conversion does not do that: the photographed parts stay, and the mount itself is not drawn as its own layer. Attachment badges remain available; automatic stock-dependent names are not enabled yet.

Icons now fill their original weapon tile formats: excess transparent margins are removed and pistols use the compact format. Color and brightness follow the previous in-game icons; all configurations of a weapon share the same color profile. A stronger dark outline improves readability.

AK-103 supports the AKM quick magazine again, with checked quick/40-round/drum mounting. Type 56 has corrected quick/drum models and donor mounting; M92 now shows the AKM quick magazine. AK47 and M70 retain checked AKM models on their existing sockets. Composite weapon icons use a soft dark outline without extra sharpening. M76 retains its own magazine.

The weapon modification screen can also use removable attachments carried by other mercs in the same squad. There is no need to transfer the sight first. It checks the weapon owner, the squad bag, then the other squad members.

Original textures have been restored for the Vz.58, Vektor R4 and AK-103. The Vz.58 again uses mottled composite furniture, and the AK-103 standard magazine uses the AKM model. The updated magazine fit is awaiting visual validation.

Material maps for the other recently imported AKs, M4/M16s, M14s, L42A1, Mosin variants and FAL furniture have also been corrected without repainting their color textures.

The M38 and Mosin Obrez use the battle rifle class with Single Shot and Salvo, matching the MAS36. The full-length Mosin retains its sniper class and abilities. Changing the barrel switches the set accordingly. This local change still awaits in-game verification.


The AEK is installed as a candidate for testing. Its conversion kit switches between the 971 and 973S, changing caliber and model. The standard stock folds and the icon follows its position. Sights are included in the update below; in-game verification is pending.

The local R4 and Vz.58 update restores authored shading boundaries on the metal bodies and refreshes their side-view icons. Textures are unchanged. After installation, the owner confirmed that both weapons look better.

Both AEK variants now offer five removable sights. The HK416 has an underbarrel slot for a grip or M203 and a side slot for a laser/light. Its optic sits lower on the rail, and inward-facing exterior surfaces have been corrected. The local update still needs in-game verification.

## Large squad bags

The local update dated 3 October 2026 reduces repeated bag processing and stack matching while preserving stack limits and sorting rules. Offline checks passed; the improvement in the live inventory UI still needs in-game confirmation.

### Attachments in existing saves

Catalog attachments retain their component binding again, so existing items can be recognized for installation without starting a new campaign. The AUG launcher requires its matching inventory module instead of crafting with Parts. AUG, M16A4 and AKM/AK-74 GP-25 launchers are not interchangeable. The M16A4 launcher still requires the RIS handguard.

Validated by offline Lua checks; an in-game check after this fix is still pending.

## Modular SCAR (2026-10-08)

SCAR now has L/H caliber kits with matching magazines, three barrel lengths, a folding stock, optics, muzzle devices, grips/bipods and light/laser options. Short configurations are carbines. The SSR kit converts it into a semi-automatic 7.62x51 battle rifle with its own stock and a fixed long barrel. A long barrel alone does not enable SSR.

The package is installed locally and ready for combined in-game testing. EGLM and PDW are not included yet.
