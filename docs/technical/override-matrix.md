# Игра, CommonLib и JAZZ

## Визуальная сборка оружия и предметов

В `Code/System_WeaponComponent_Set.lua` обработчик `FirearmBase:UpdateVisualObj` вызывает штатную сборку один раз. Для затронутых предметов затем согласует детали с текущим выбором. `GrenadeVisual:GameInit` сохраняет штатное создание FX и подменяет только оформление ожидаемого дочернего объекта. Методы `CreateVisualObj` отдельных предметов задают внешний вид на стенде. В `Code/System_WeaponRemovableModify.lua` проверяются начальное кадрирование в `ModifyWeaponDlg:UpdateWeaponProps` и выбор значка в `GetWeaponComponentIcon`. На экземпляре меню в `WeaponComponentWindowClass:ToggleOptions` задаются границы, размещение карточки и проверка попадания указателя по ней и по ряду кнопок. Общий класс `XPopup` не изменяется. Существующий обработчик `GetWeaponSpotPosForModifyUI` уточняет экранную позицию указателя, когда у нескольких частей модели общее начало координат. Контроль повтора ведётся по AC-033.

В `Code/Weapon_ImportedLaunchers.lua` метод `Panzerfaust3:UpdateVisualObj` отделяет отображение при осмотре от обновления штатного объекта. В окне модификации проверяют наличие одной передней детали у заполненного варианта и её отсутствие у пустого. При проверке учитывают также вложенные объекты.

## Исправление предпросмотра ствола 28.09.2026

`Code/System_WeaponRemovableModify.lua` напрямую исправляет существующий vanilla `GetComponentBlocksAnyOfAttachedSlots`: отсутствующее значение components[slot] считается пустым. Без новых globals, сохранённых base-функций и дополнительного wrap. Сохраняются проверки реально занятого недефолтного слота; исходная ошибка и исправление исполнены на штатном `ModifyWeaponDlg:CanModifySlot` в offline harness. Остальной кабинет и сеть не переопределяются.


`JAZZ-APPEAR-001`: `System_LegionArmorVisuals.lua` — единственный JAZZ-wrap `Unit:UpdateItemAppearance` из CommonLib. Сначала вызывается CommonLib, затем для `JAZZ_Legion_*` обновляются `parts.Armor` (Torso) и `parts.Hat` (Head). `Unit:ApplyAppearance`, `AttachInventoryItem`, item AttachEntries и боевые методы не переопределяются. Проверено против CommonLib main `f1e02404` (2026-09-15), метод совпадает с извлечённым Workshop source. Повторная установка на том же классе не захватывает чужую обёртку. Runtime acceptance ожидается.

## Как читать матрицу

Загрузка рассматривается как последовательность:

```text
vanilla JA3 → JA3_CommonLib → JAZZ
```

Если каждый слой объявляет одну глобальную функцию или метод под тем же именем, последнее определение заменяет предыдущее. В поддерживаемой конфигурации итоговую функцию предоставляет JAZZ. Однако CommonLib может до этого зарегистрировать обработчики, изменить presets или выполнить мутации данных; такие эффекты не отменяются повторным объявлением функции.

JAZZ поддерживает только последнюю опубликованную CommonLib. Перед каждым анализом сначала проверить официальный `main` и metadata, затем строить эту матрицу по найденной версии. Срез на 1 сентября 2026 года: версия 1.11, build 1060, commit `6758d82e5fccbf6bdd01b0173d2496b925982c3e`; это датированный снимок, не pin. Полная таблица символов ниже — наследник июльского аудита; после 1056 в CLib не появилось новых одноимённых пересечений с колонкой JAZZ.

Полная замена любого vanilla-класса в JAZZ всегда сохраняет исходные class name и preset ID и оформляется парой `UndefineClass('<Id>')` непосредственно перед `DefineClass.<Id> = { ... }`. Объявление под новым именем, включая `JAZZ_`-префикс, создаёт параллельный класс и не заменяет vanilla. Это общепроектное правило; каждое такое пересечение отдельно заносится в матрицу и повторно сравнивается после обновления игры.

## Прямые пересечения CommonLib и JAZZ

| Символ | Было в игре | CommonLib | JAZZ, загружается позже | Итог и риск |
| --- | --- | --- | --- | --- |
| `AICreateContext` / `AIPlayAttacks` / `AIFindDestinations` / `AIPrecalcDamageScore` / `AIUpdateDestLosCache` / `AIGetAttackTargetingOptions` / `AIEnumValidDests` / `AIFindOptimalLocation` | `Lua/Tactical/CombatAI.lua` | `Code/FixAI.lua` | `Code/CombatAI.lua` + `Code/AiActions.lua` dispatch; `Code/System_AI_VanillaBeasts.lua` | **Humans:** JAZZ. **Animals (`species ~= Human`):** vanilla copies (`JazzAI_Vanilla*`). CLib FixAI не вызывается для этих символов у зверей. |
| `AIChooseSignatureAction` | `Lua/Tactical/CombatAI.lua` | `Code/FixAI.lua` | `Code/CombatAI.lua` | JAZZ (humans); animals rarely have signatures (`Beast_Hyena` charge uses vanilla `MatchUnit`) |
| `AIGetAttackTargetingOptions` | `Lua/Tactical/CombatAI.lua` | `Code/FixAI.lua` | `Code/AiActions.lua` | JAZZ; проверить targeting и выбор attack action |
| `AIPolicyIndoorsOutdoors:EvalDest` | `Lua/ClassDefs/ClassDef-AI.generated.lua` | `Code/FixAI.lua` | `Code/AiActions.lua` | JAZZ; проверить оценку indoor/outdoor позиции |
| `AIPolicyProximity:EvalDest` | `Lua/ClassDefs/ClassDef-AI.generated.lua` | `Code/FixAI.lua` | `Code/AIPolicy.lua` | JAZZ; проверить дистанционные веса |
| `AIScoreReachableVoxels` | `Lua/Tactical/CombatAI.lua` | — | `Code/CombatAI.lua` (wrap) | JAZZ-AI-SNIPER-001: sniper/marksman stay-hold if `dest_target_score[stay]>0`; JAZZ-AI-008: line perch stay if CheckLOS to egress; JAZZ-AI-009: FallBack peel dest + OW vacated tile |
| `AIBehavior:GetTurnPhase` | `Lua/Tactical/AIBehaviors.lua` | — | `Code/AIBehaviours.lua` | JAZZ-AI-CMD-002: MapVar act slot then vanilla Threatened→Late |
| `Combat:AITurn` | `Lua/Tactical/Combat.lua` | — | `Code/CombatAI.lua` (wrap) | JAZZ-AI-CMD-002: `JazzAI_AssignTeamActSlots` then PERF-001 timing |
| `CombatPath:RebuildPaths` | `Lua/Tactical/CombatPath.lua` | — | `Code/CombatAI.lua` (wrap) | JAZZ-AI-PERF-003: AI-only AP `restrict_area` bbox + gated log (no Sleep) |
| `Unit:StartAI` | `Lua/Tactical/Unit.lua` | — | `Code/CombatAI.lua` (wrap) | JAZZ-AI-PERF-003: `Sleep(1)` after think so Execute's all-unit StartAI yields |
| `Unit:SelectArchetype` / `UnitProperties:SelectArchetype` | `Lua/Tactical/Unit.lua` + `Lua/ClassDefs/ClassDef-Zulu.generated.lua` | — | `Code/CombatAI.lua` (wrap both) | JAZZ-AI-007: `JazzAI_PickCombatStance` (bound from jazz-units) before scout; `Scout_LastLocation` only via `JazzAI_ShouldRecontactScout`. Unit.lua calls the Unit method — wrapping UnitProperties alone does not intercept. |
| `AIActionThrowGrenade:Execute` | `Lua/Tactical/AIActions.lua` | — | `Code/AiActions.lua` (one wrap) | JAZZ-AI-CMD-002 budget + JAZZ-AI-BARK-001 `JazzAI_BarkOnGrenade` **before** vanilla throw. Install-once; do not add a second Execute wrap (ModsReloaded re-base → stack overflow). Does **not** inject `voiceResponse` — `Unit:ThrowGrenade` already plays `AIThrowGrenade`. |
| `AIActionHeavyWeaponAttack:Execute` | `Lua/Tactical/AIActions.lua` | — | `Code/AiActions.lua` | Passes `voiceResponse` (`AIThrowGrenade` fallback) + `JazzAI_BarkOnGrenade` from ammo `aoeType`. Vanilla built a fresh `{target=}` and muted GL/RL. |
| `AISelectAction` | `Lua/Tactical/CombatAI.lua` | `Code/FixAI.lua` | `Code/CombatAI.lua` | JAZZ; сигнатуры слоёв различаются, высокий риск |
| `AIPickScoutLocation` | `Lua/Tactical/CombatAI.lua` | — | `Code/CombatAI.lua` | JAZZ-AI-PERF-003: bbox `5*guim` (80 m hung Dump on 513 maps) |
| `AICalcAOETargetPoints` | `Lua/Tactical/CombatAI.lua` | — | `Code/CombatAI.lua` | JAZZ-AI-PERF-003: scout-scan only if enemy point pool empty |
| `Firearm:GetAttackResults` / `ProjectileFly` / `Unit:PrepareAttackArgs` | `Lua/Tactical/Weapon.lua` / `Unit.lua` | — | `Code/System_OR_Weapons.lua`, `Code/ExecFirearmAttacks.lua` | JAZZ-AI-PERF-003: Dump `jazz_ai_dump` skips per-bullet GetLoFData/`Collide`; PERF-004 one prediction `GetLoFData` (CombatAI args) fills Dump hits or stuck; TargetOpts/BasicAttack abort on `stuck`; Dump at model needs team LOS + clear LoF (personal LOS not required); AI TargetOpts CTH via CalcChanceToHit; player firearms vanilla; wrap snaps 2D fly points via `SetTerrainZ` |
| `Firearm:GetBaseAttack` | `Lua/Tactical/Weapon.lua` | — | `Code/System_Firearm_AddProperties.lua` | `EnableBurst`/`EnableFullAuto` prepend Burst/Auto if missing from preset (M2/Mini14 Overwatch); baked-in order unchanged |
| `GetRandomSquadLogo` | `Lua/Satellite/SatelliteSquad.lua` | `Code/ModItems.lua` | `Code/SatelliteSquad.lua` | JAZZ; проверить пользовательские squad logos |
| `gameOverState` (`MapVar`) | `Lua/Satellite/SatelliteSquad.lua` | — | `Code/SatelliteSquad.lua` использует значение, но не регистрирует его | Владелец registration — vanilla; повторный `MapVar` в JAZZ вызывает cold-load assert |
| `OnMsg.SatelliteTick` | `Lua/Satellite/SatelliteSquad.lua` | — | JAZZ-HOTFIX-002: **не регистрируется** (был identical duplicate; `OnMsg` append) | Один handler — vanilla; global `SatelliteUnitsTick` и др. по-прежнему заменяются по имени |
| `GetMineIncome` | `Lua/Satellite/SatelliteView.lua` | — | `Code/POI Extension.lua` (сумма mine/farm/donations/wood/slon; `nil` при 0) | JAZZ; `SectorsTick` early-out на секторах без дохода |
| `SetupCrocodilePatrolSquad` | `Lua/HotDiamonds.lua` | — | maps `Code/System_JAZZ_CrocodilePatrol.lua` | Дом/маршрут I18–I19–J19 вместо G14/G13–G15 (ремап wetlands) |
| `OnMsg.ReachSectorCenter` (crocodile) | `Lua/HotDiamonds.lua` | jazz `SatelliteSquad.lua` hides `enemy_squad_def` off G13–G14 before Msg | maps `System_JAZZ_CrocodilePatrol.lua` (`JAZZ_UpdateCrocodilePatrolOnReachSectorCenter` + Msg wrap/`rawset`) | Vanilla `for i=1,place` падает при place=nil; core call-site guard обязателен — Msg wrap alone не держался на NewGame InitialSquad |
| `InitializeGuardposts` / `OnMsg.InitSatelliteView` | `Lua/Guardpost.lua` | — | `Code/Guardpost.lua` (`Guardpost:Update` only; **no** second `OnMsg` — append!) | Initial `Update("initial")` ждёт `OpenSatelliteView`, иначе spawn индексирует `squad_to_wnd == false` |
| `GenerateUnitsFromTemplates` | `Lua/Guardpost.lua` | — | core `Code/Guardpost.lua`, затем NoMaps `Code/NoMaps_Autonomy.lua` wrapper | COMPAT-009: только `InitialSquad*` при активном NoMaps — первые 30 templates после `BodyCount`; maps и динамические squads делегируются без cap |
| `GenerateEnemySquad` | `Lua/Guardpost.lua` | — | core `Code/Guardpost.lua`, затем NoMaps wrapper | COMPAT-010/011: skip `DiamondRedSquad` / F5 beach / `FortressPierre`; иначе `lRemapSquadId`. I1 не sector-skip. |
| `CreateUnitData` | engine UnitData | — | NoMaps `Code/NoMaps_Autonomy.lua` wrapper | COMPAT-004 class-remap; COMPAT-010/011 `g_JAZZ_NoMapsSkipUnitRemap` для quest/story (Pierre keep, не I1) |
| `UnitMarker:SpawnObjects` | `Lua/ClassDefs/ClassDef-Zulu.generated.lua` | jazz `UnitPropertiesStats.lua` class method | RIS wrap (`System_RIS_Combat.lua`, install-once, never re-base) → NoMaps wrap | COMPAT-004 mutates generic Legion DefId; COMPAT-010 skip `LegionWaterWell`; COMPAT-011 Pierre keep + Pierrot `conflict_ignore`. RIS must not re-install over NoMaps (C stack overflow / empty I1). |
| `GetSectorTravelTime` | `Lua/Satellite/SatelliteSquad.lua` | — | core `Code/SatelliteSquad.lua`, затем maps wrapper `Code/System_JAZZ_Vehicles.lua` | Maps ускоряет/блокирует путь для mounted squad; грузить maps после core |
| `GetCombatPath` | `Lua/Tactical/Combat.lua` | — | maps `Code/System_JAZZ_VehicleCombat.lua` | Фильтр reachable для `JAZZ_IsVehicle` (поворот ≤±90°) |
| `Unit:CombatGoto` | `Lua/Tactical/Unit.lua` | — | maps `Code/System_JAZZ_VehicleCombat.lua` | Snap-move без Walk-анимов для боевого транспорта |
| `Unit:GotoSlab` | `Lua/Tactical/Unit.lua` | — | maps `Code/System_JAZZ_VehicleCombat.lua` | Exploration-move для боевого транспорта |
| `Unit:EnumUIActions` | `Lua/UI/UnitCaching.lua` | `Code/TweaksUI.lua` | core `Code/System_OR_Unit.lua`, затем maps `Code/System_JAZZ_VehicleCombat.lua` | Core меняет UI actions; maps добавляет Pivot/Turret для vehicle unit — грузить maps после core |
| `AmountOfSalvagedMeds` / `SalvageItem` | `Lua/Inventory.lua` | — | `Code/System_JazzStackableMedicine.lua` wrap | INV-005: `JAZZ_Bandage` / `JAZZ_Morphine` → 1 Meds, consume 1 stack; kits keep vanilla `max_meds_parts` |
| `Unit:EnterEmplacement` | `Lua/Tactical/UnitActions.lua` | — | `Code/System_EmplacementAmmo.lua` (wrap) | HOTFIX-004: skip `SetPos(nil)` until weapon/visual exist; LoadGame reseat |
| `MachineGunEmplacement:Update` | `Lua/Tactical/Emplacement.lua` | — | `Code/System_EmplacementAmmo.lua` (wrap) | ammo remap + runtime `target_dist` = gun MaxRange (`Jazz_EmplacementConeDist`; `updating` guard) |
| `MachineGunEmplacement:EndInteraction` | `Lua/Tactical/Emplacement.lua` | — | `Code/System_EmplacementAmmo.lua` (wrap) | cone length from gun MaxRange; placed `cone_angle` = 45° (`Jazz_EmplacementConeAngle`), not COMBAT-009 `GetOverwatchConeAngle(d)` |
| `CombatActions.Overwatch.GetMaxAimRange` | `Data/CombatAction.lua` | — | `Code/System_OR_Weapons.lua` (wrap) | skip sight clamp only for `emplacement_weapon` / `ManningEmplacement` |
| `IsLineInSmoke` | Не найдено как глобальный символ в экспортированном source | `Code/_Utils.lua` | `Code/System_OR_Unit.lua` | JAZZ заменяет функцию, введённую CLib |
| `Unit:RunAndGun` | `Lua/Tactical/UnitActions.lua` | `Code/FixAI.lua` | `Code/CombatActions.lua` | JAZZ; проверить AP, движение, очередь и AI |
| `Unit:UpdateMeleeTrainingVisual` | `Lua/Tactical/UnitOverwatch.lua` | `Code/FixesFromFys.lua` | `Code/System_OR_Unit.lua` | JAZZ; проверить очистку визуализации |
| `Unit:Retaliate` | `Lua/Tactical/UnitActions.lua` | — | `Code/System_OR_Unit.lua` (wrap) | JAZZ-COMBAT-003: suppression mul ×90/80/70/60, pinned → no retaliate |
| `Unit:LightningReactionCheck` | `Lua/Tactical/UnitActions.lua` | — | `Code/System_OR_Unit.lua` | JAZZ-COMBAT-003: default 50%, skip stealth/Hidden; suppression mul, pinned=0 |
| `UpdateSuspicion` | `Lua/Tactical/UnitAwareness.lua` | `Code/FixAI.lua` | `Code/UnitAwareness.lua` | JAZZ; высокий риск для stealth/awareness |
| `PlacementCursorAttachmentTerrainDecal.flags.efCameraRepulse` | `CommonLua/Classes/Shapeshifter.lua` (diamond + `TerrainDecal`/`EntityClass`, no own flag) | — | `Code/VanillaDesyncFixes.lua` `ClassesGenerate` forces `false` | Без своего флага `ResolveFlagInheritance` на LoadDlcs/ReloadLua: `ambiguously inherited from ShapeshifterClass and EntityClass`. Vanilla без модов этот rebuild не ловит. |

Это реальные коллизии имён, а не автоматически подтверждённые ошибки. Большинство переопределений JAZZ намеренны, поскольку мод меняет соответствующие системы. Риск состоит в том, что обновление CommonLib может исправить исходную реализацию, но JAZZ продолжит заменять её старой или независимой версией.

## Крупные переопределения vanilla-кода JAZZ

Следующие модули имеют прямой смысловой аналог в исходниках игры и содержат существенно изменённые или частичные копии vanilla-логики:

| JAZZ | Vanilla JA3 | Область |
| --- | --- | --- |
| `Code/AiActions.lua` | `Lua/Tactical/AIActions.lua` | AI actions и targeting |
| `Code/CombatActions.lua` | `Lua/CombatActions.lua` | Боевые действия юнита |
| `Code/CombatAI.lua` | `Lua/Tactical/CombatAI.lua` | Выбор AI-действия |
| `Code/CrossHairUI.lua` | `Lua/UI/CrosshairUI.lua` | Crosshair и CTH UI |
| `Code/Deployment.lua` | `Lua/Tactical/Deployment.lua` | Размещение на карте |
| `Code/Guardpost.lua` | `Lua/Guardpost.lua` | Guardposts и патрули |
| `Code/IModeCombatAreaAim.lua` | `Lua/UI/IModeCombatAreaAim.lua` | Режим area aim |
| `Code/Inventory.lua` | `Lua/Inventory.lua` | Инвентарь и предметы |
| `Code/InventoryUI.lua` | `Lua/UI/InventoryUI.lua` | UI инвентаря |
| `Code/SatelliteSquad.lua` | `Lua/Satellite/SatelliteSquad.lua` | Стратегические отряды |
| `Code/UnitAwareness.lua` | `Lua/Tactical/UnitAwareness.lua` | Обнаружение и подозрение |
| `Code/Weather.lua` | `Lua/Weather.lua` | Погода и эффекты |
| `CharacterEffect/DamageReduction.lua` | vanilla-класс `DamageReduction` | Намеренная полная замена CharacterEffect с сохранением исходного class name и preset ID |

### Точечные UI wrappers пилота Legion Global AI

| Символ | Vanilla JA3 | JAZZ | Граница совместимости |
| --- | --- | --- | --- |
| `GetSatelliteIconImages` | `Lua/UI/XSatelliteObjects.lua` | `POI Extension.lua` (load order), затем late re-wrap `JAZZ_LegionAIGetSatelliteIconImages` | После POI Legion AI снова становится итоговым владельцем для managed squad: icon по role PNG; unmanaged/POI делегируется сохранённой base (POI) |
| `GetSatelliteIconImagesSquad` | `Lua/UI/XSatelliteObjects.lua` | `Code/Guardpost_Patrols.lua` | Managed squad: role PNG без `_2`/`_s`; unmanaged → base |
| `TFormat.SquadNameColored` | `Lua/Tactical/Utility.lua` | сохранённая base-реализация | Заголовок managed/unmanaged squad остаётся vanilla; task больше не встраивается в name |
| `SquadWindow:CreateRolloverWindow` | `Lua/UI/XSatelliteObjects.lua` | `JAZZ_LegionAICreateRolloverWindow` в `Guardpost_Patrols.lua` | После vanilla spawn/open добавляет сворачиваемый `idJAZZLegionAITask` под составом; обновляет его при cycle squad, unmanaged скрывает |
| `SquadWindow:GetRolloverText` | `Lua/UI/XSatelliteObjects.lua` | passthrough `self.context` | Не мутирует persistent `Name`; CreateRolloverWindow этот путь для заголовка не использует |
| `PDAMoneyText:Open` | `Lua/UI/PDA.lua` | `Code/System_MERC_Account.lua` (`g_JAZZ_MERC_MoneyOpenFn`) | JAZZ-UI-MERC-002: после base Open, если это `PDADialogSatellite.idMoney`, рисует chip `idJazzMERCDebt`. Install-once, без re-base. AIM/AME/MERC browser money не трогает |

`Guardpost_Patrols.lua` сохраняет base через `rawget(_G, ...)` и переустанавливает icon/rollover wrappers на `ModsReloaded` / `LoadGame` / `InitSatelliteView`. Base `SquadWindow:CreateRolloverWindow` хранится отдельно и не перехватывается повторно, поэтому ReloadLua не строит recursive chain.

CommonLib 1.11 / commit `1adf9f232680d3b011248d180fd0ad1e609a8e2c` эти символы не переопределяет. После обновления игры или CommonLib повторно проверять сигнатуры и rollover template.

При обновлении игры эти файлы требуют трёхстороннего сравнения: старая vanilla-версия, новая vanilla-версия и JAZZ-версия. Простое копирование нового vanilla-файла поверх JAZZ уничтожит механику мода. Слепое сохранение старой копии может вернуть исправленные разработчиками игры ошибки.

**Unwrap (JAZZ-AI-HYG-001):** не чистить эти копии пачкой. Один символ за коммит: wrap JAZZ-логики вокруг актуальной vanilla/CLib (`g_JAZZ_*Base`, как `AIScoreReachableVoxels`), удалить только доказанно идентичный хвост, обновить эту матрицу и [technical-debt.md](technical-debt.md) в том же коммите. Не смешивать с feature-коммитами CMD/PERF. Unwrap CombatAI в change set PERF-002/CMD-002 **не** делался.

`DamageReduction` — отдельный намеренный override, а не новое глобальное имя JAZZ. Его generated companion должен сначала удалить vanilla-определение через `UndefineClass('DamageReduction')`, а затем объявить замену через `DefineClass.DamageReduction`. Имя нельзя менять на `JAZZ_DamageReduction`: совпадение class name и preset ID необходимо, чтобы заменить vanilla-класс и сохранить существующие обращения к `DamageReduction`. Поэтому правило о префиксе `JAZZ_` к этому символу не применяется; предмет аудита здесь — полнота замены и совместимость с обновлениями vanilla, а не отсутствие namespace-префикса.

## Что является собственным кодом JAZZ

К собственным подсистемам относятся расширенная формула CTH и дальности, отдача очередей, новые свойства оружия и брони, специализированные слоты инвентаря, бронеплиты, собственные ранения, дополнительные AI-политики, POI extension, World Flip, специализации и большая часть предметных definitions.

Даже собственный файл может вызывать или заменять vanilla/CLib API. Классификация «собственный» означает происхождение подсистемы, а не отсутствие зависимостей.

## Дубли внутри JAZZ

Найдены повторные определения, где итог зависит от порядка metadata:

- `FirearmBase:GetScrapParts` и связанные методы состояния определяются в оружейных модулях более одного раза;
- `GrenadeLauncher:GetBaseDegradePerShot`, `RocketLauncher:GetBaseDegradePerShot` и `Mortar:GetBaseDegradePerShot` определяются в `System_OR_Grenade.lua`, затем в `WeaponClasses.lua`;
- `PatrollingSquadSetDestination` есть в загружаемом `Guardpost.lua` и незагружаемом `PatrollingFix.lua`.

До рефакторинга необходимо зафиксировать, какая последняя реализация реально работает, и сохранить её без изменения поведения.

## Процедура перед каждой задачей и после обновления CommonLib

1. Запросить текущие HEAD ветки `main` и metadata в официальном GitLab; зафиксировать найденные version/build/commit и сверить локальную или установленную копию.
2. Повторить поиск всех имён из таблицы и найти новые совпадения.
3. Сравнить сигнатуры, возвраты, side effects и сообщения.
4. Для каждого пересечения решить: принять fix CLib, перенести его в JAZZ или осознанно оставить JAZZ override.
5. Выполнить AI, UI, awareness, Run and Gun, smoke и satellite smoke-тесты.
6. Обновить этот документ.

## PROGRESSION-001: NewGameMenuGameRules

`Code/GameRules_HideAdvanced.lua` inserts two cycling choices into the vanilla template and registers hidden GameRuleDef presets at DataLoaded/ModsReloaded. Existing hide-advanced behavior remains. No function wrapper or replacement of the base template. Runtime UI smoke is pending.

JAZZ-WEAPON-PRESENTATION-001: existing InventoryItem:GetItemUIIcon hook in System_WeaponResourceMaintenance.lua now delegates exact photographed configurations to JazzWeaponIcon_GetCaptured. No second wrapper; original fallback and removable attachment branch preserved. Native layer composition uses the existing InventoryUI binder, XInventoryItem context hook and both UIWeaponDisplay weapon callbacks. Real XImage/XInventoryItem rendering and cleanup passed on ModEditor.

JAZZ-WEAPON-PRESENTATION-001 (6235): `AK103:UpdateVisualObj` и `Type56:UpdateVisualObj` в `Code/System_WeaponComponent_Set.lua` вызывают FirearmBase.UpdateVisualObj один раз и задают абсолютные локальные offsets только ожидаемым donor entity/component. Новых глобалов и цепочек wrap нет; cycle 90 steps PASS.
