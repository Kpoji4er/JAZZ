---
id: JAZZ-WEAPON-PRESENTATION-001
status: approved
owner: project-owner
systems:
  - weapon-presentation
repositories:
  - jazz
  - jazz_assets
risk: medium
generated_data: true
runtime_validation: required
write_set:
  - docs/tools/_decode_vz58_hgm.py
  - ../jazz_assets/Entities/Meshes/*.hgm
  - ../jazz_assets/Entities/*.ent
  - ../jazz_assets/Entities/JAZZ_DisplayProps.lua
  - ../jazz_assets/items.lua
  - ../jazz_assets/metadata.lua
  - ../jazz_assets/Entities/Materials/JAZZ_Winchester1887_Mesh.mtl
  - Code/System_WeaponRemovableModify.lua
  - Code/Weapon_*Modular.lua
  - Code/Weapon_ImportedLaunchers.lua
  - Code/WeaponClasses.lua
  - Code/WeaponIconBake.lua
  - WeaponComponent/*.lua
  - InventoryItem/*.lua
  - UI/WeaponQA/*
  - docs/tools/weapon_visual_qa/*
  - items.lua
  - InventoryItem/AK103.lua
  - InventoryItem/AK47.lua
  - InventoryItem/Type56.lua
  - InventoryItem/Zastava_M70.lua
  - InventoryItem/ZastavaM92.lua
  - metadata.lua
  - Code/InventoryUI.lua
  - Code/System_WeaponResourceMaintenance.lua
  - Code/System_WeaponComponent_Set.lua
  - WeaponIcons/Live/*
  - Localization/*
  - Russian.csv
  - English.csv
  - docs/tools/weapon_layer_icons/*
  - docs/tools/README.md
  - .agents/docs/index.md
  - docs/design/weapon-layer-icons/live/*
  - docs/technical/systems/ui-audio-fx.md
  - docs/technical/override-matrix.md
  - docs/wiki/weapons-and-ammo.md
  - docs/showcase/ru/weapons-and-ammo.md
  - docs/showcase/en/weapons-and-ammo.md
  - docs/specs/active/JAZZ-WEAPON-PRESENTATION-001.md
exclusive_resources:
  - mod-editor-state
  - items.lua
  - metadata.lua
  - weapon-presentation-hooks
  - localization-runtime-export
approved_by: project-owner
---

# JAZZ-WEAPON-PRESENTATION-001: установка живых иконок и структурных имён

## Проблема

Проверенные снимки и имена существуют только в staged review, игра их не использует.

## Цели

Установить подготовленный набор в рабочий мод и проверить его в живом runtime.

## Non-goals

Отдельный редактор креплений, новые модели, публикация и изменение баланса. Послойная композиция входит в расширение от 29.09.2026. Имена Mosin принадлежат отдельной модельной задаче.

В рамках исправления всех замечаний AC-033 разрешены варианты существующих предметов. Одна вспомогательная сущность оформления `JAZZ_DisplayProps` объединяет декоративные состояния для стенда, для которых нет подходящей штатной формы. Она не добавляет предметов, слотов или свойств в сохранения.

## Требования

- `JAZZ-WEAPON-PRESENTATION-001-REQ-MAG-030` — approved владельцем 03.10.2026: заменить штатный магазин AK103 моделью установленного АКМ; исправить посадку донорских ванильных магазинов по скриншоту. Сохранить ёмкость/баланс и прочие оружия. Менять существующий AK103 UpdateVisualObj, без второго wrap. AC-MAG-030: component binding и отсутствие накопления offset проверены; посадка в шахте проверяется отдельными ракурсами, игровой verdict владельца не подменять численным тестом.

- `JAZZ-WEAPON-PRESENTATION-001-REQ-001` — точный снимок по классу, entity и полному эффективному набору компонентов; неизвестное сочетание использует прежнюю иконку.
- `JAZZ-WEAPON-PRESENTATION-001-REQ-002` — подтверждённые структурные имена AK74/AKM/VZ58 доступны на русском и английском; прочие классы и неподтверждённый SVDS сохраняют имя.
- `JAZZ-WEAPON-PRESENTATION-001-REQ-003` — установить файлы с резервными копиями активного мода, сохранить чужие изменения и attachment chips.

## Инварианты и ограничения

Никакого runtime bake, новых ID предметов, изменения инвентаря игрока или RNG. Не использовать ошибочный старый Blender-снимок магазина M4. Metadata/load order и generated item definitions не меняются.

## Acceptance criteria

- `JAZZ-WEAPON-PRESENTATION-001-AC-001` — static: все снятые конфигурации выбирают существующий снимок; неизвестные сочетания и entity возвращают fallback.
- `JAZZ-WEAPON-PRESENTATION-001-AC-002` — static/runtime: смена и возврат приклада меняют имена только поддерживаемых классов; RU/EN без коллизий.
- `JAZZ-WEAPON-PRESENTATION-001-AC-003` — runtime: M4 с прямым магазином и AK с изменённым прикладом возвращают установленный путь; UI загружает PNG, chips сохраняются.

## Impact и совместимость

- Vanilla/CommonLib/JAZZ: дополнение существующего InventoryItem icon hook и существующего setter, без второго wrap.
- Saves: производное представление восстанавливается из компонентов, ID предмета прежний.
- Network/determinism: нет RNG и изменения боевых данных.
- Generated data: без изменения items/metadata/companions.
- Cross-package references: только чтение assets/localization для проверки.
- Rollback/recovery: резервные копии каждого затронутого активного файла.

## План и ownership

- Пакет-владелец: jazz.
- Исполнитель и Reviewer: текущий агент, самостоятельная проверка по поручению пользователя; human acceptance отдельно.
- Declared write set: YAML выше; активная копия тех же runtime-файлов.
- Exclusive resources: runtime presentation hooks, localization export; соседняя модельная задача не активна.

## Решение владельца

- Статус: approved.
- Кто подтвердил: пользователь, «ставь», после просмотра staged/review.html.
- Дата: 2026-09-28.

## Evidence

- `JAZZ-WEAPON-PRESENTATION-001-AC-001`: `PASS` — static: 1739 установленных PNG, Lua-harness полного каталога, неизвестные host/component возвращают fallback.
- `JAZZ-WEAPON-PRESENTATION-001-AC-002`: `BLOCKED` — имена не установлены: существующий конфликт RussianManual.csv (AnchorID 890000000020255); файлы локализации не изменялись.
- `JAZZ-WEAPON-PRESENTATION-001-AC-003`: `PASS` — runtime: M4A1 с малым магазином и AK74 со сложенным прикладом отрисованы в XImage/XInventoryItem; chips остаются отдельными дочерними окнами. Evidence: `layer-runtime-verification.json`, `layer-runtime-combinations.png`.

## Documentation delta

UI technical, weapons wiki и showcase RU/EN фиксируют exact-match snapshots и структурные имена с ограничениями.

## Промежуточная установка

Пользователь уточнил «ладно, ставь как есть пока» после разъяснения неполного охвата комбинаций. Установлены снимки и exact-match selector. Полная спецификация остаётся approved: REQ-002 и runtime acceptance ещё не завершены. Не объявлять implemented/accepted. Резервные копии активных двух Lua-файлов сохранены вне репозитория, путь указан в installation-verification и отчёте установки.


Уточнение владельца: отключённое оружие не снимать. AR15, M4Commando и MP5 (`catalog_status=excluded_disabled`) исключены из установки, основной галереи и будущих capture batches. 53 иконки удалены только из WeaponIcons/Live; staged/raw архив сохранён. Проверка селектора после фильтрации: 5281 PASS.


## Исправление масштаба и тона — одобрено владельцем

Основание: скриншот инвентаря, замечания о размере и бледности, «поправь все иконки». REQ-001 дополнен: реальные границы силуэта нормализуются в формат исходного Icon (длинное оружие обычно 324×165, пистолеты 162×110); сохраняются пропорции, прозрачность и безопасный отступ. Все активные снимки проходят одинаковую умеренную коррекцию контраста/насыщенности; raw RGBA не меняется. Смена отступов не меняет game UI или состав оружия. Проверка static: размеры по original Icon, alpha края, покрытие всех установленных иконок; visual: сравнение до/после с оригинальными иконками. Фактическое отображение после обновления требует отдельного runtime подтверждения.


## Цвет v3: ближе к прежним иконкам

Владелец запросил цветокоррекцию ближе к исходным игровым иконкам. Общая формула v2 заменяется фиксированной монотонной кривой яркости и коэффициентом насыщенности для каждого класса, измеренными по default capture и original Icon. Все варианты класса используют одинаковую калибровку, а не auto exposure каждого кадра. Для отсутствующего локального референса — медианный профиль измеренного набора с явным списком fallback. Размер, геометрия, alpha и отступы v2 сохраняются. Проверка: сравнение оригинал/v2/v3, статистика яркости default, прежние проверки установленных файлов.


Дополнительное одобрение владельца: «и обводку еще, да». Усилить контур до 2 px, RGB 5/6/7; сохранять размер холста и масштаб оружия, проверить отсутствие обрезки контура.


Уточнение после v3: DesertEagle и HiPower выглядят пятнисто. Для этих двух семейств заменить резкую квантильную кривую на гладкую степенную аппроксимацию с ограничением усиления контраста до 2; сохранить прежние размеры, alpha и обводку. Основание — замечание владельца «дигл и хайпаур странные». Проверить все варианты двух классов и сравнить оригинал/до/после.


## Полные сочетания модулей — 29.09.2026

Решение владельца: «надо сделать все комбинации аттачей у оружия чтоб были видны». Это разрешает расширить прежний exact-match scope: все допустимые сочетания активного оружия должны одновременно отображать установленные видимые детали. Отключённое оружие и служебный DebugAuto не снимать. Невидимые механические модификации не требуют отдельного изображения.

- `JAZZ-WEAPON-PRESENTATION-001-REQ-004`: подготовить зарегистрированные слои из настоящих visual objects игры; использовать фактические entity, parent/spot, transform и состояние корпуса. Зависимость модуля от ствола/цевья/крепления учитывается в ключе. Не вычитать детали из старых полных снимков.
- `JAZZ-WEAPON-PRESENTATION-001-REQ-005`: композиция обновляется в существующем image binder без изменения предмета/сохранения; единое кадрирование по объединённому силуэту, единые профили цвета, приближённые к исходным иконкам, обводка под всеми цветными слоями. Неактуальные слои удаляются при замене, снятии, смене оружия и закрытии UI.
- `JAZZ-WEAPON-PRESENTATION-001-REQ-006`: крепления имеют отдельные layer IDs и зависимости, пригодные для последующей переделки. На этом этапе не меняется их игровая модульность.
- `JAZZ-WEAPON-PRESENTATION-001-AC-004`: runtime/visual — АК с магазином + прицелом + прикладом одновременно; сравнить целый игровой снимок с композицией, включая перекрытия, отверстия и размеры.
- `JAZZ-WEAPON-PRESENTATION-001-AC-005`: static/runtime — аудит всех активных классов и доступных визуальных вариантов; проверка зависимых пар, пустых слотов, A→B→A и отсутствия устаревших слоёв. Отдельно перечислить незакрытые конфигурации, не объявлять частичное покрытие полным.

Стратегия: сначала подтвердить native layer capture на АК; затем общий каталог слоёв и зависимостей, интеграция существующего binder и проверка полного арсенала. Полный плоский декартов продукт не является выбранным форматом хранения. Прежние запреты runtime bake, компрессорных hooks и изменения боевых данных сохраняются. Файлы разработки/сырой съёмки остаются в docs/design/weapon-layer-icons/live и docs/tools/weapon_layer_icons; установка готовых слоёв — WeaponIcons/Live. Игра уже запущена владельцем, подтверждён ModEditor и read-only live DAP, без initialize/pause.

Evidence AC-004/005: PASS для native composition — см. итоговое evidence ниже; старые 1739 exact-match PNG остаются fallback.

Уточнение write set для того же одобренного scope: два `run_after` шаблона `UIWeaponDisplay` в `items.lua` вызывают тот же binder, чтобы обе панели оружия сразу показывали состав модулей. У `ModItemXTemplate/UIWeaponDisplay` нет companion Lua; runtime подтвердил `GetCodeFileName() == nil`. Правка выполняется через `CompileFunc`/свойство ModItem и официальный save/reload после завершения съёмки. `metadata.lua` меняется штатным сохранением; порядок кода и другие ModItem не меняются намеренно. Перед сохранением проверить актуальность загруженных items и сохранить внешний baseline, затем проверить scoped diff и round-trip.


Уточнение владельца 29.09.2026: «ещё обработать бы картинки чтоб ± было как раньше выглядело». Для native layers утверждена плавная коррекция по текущим default captures и исходным Icon; один ограниченный профиль яркости/насыщенности на семейство, без усиления отдельных диапазонов бликов. `layer-color-profiles.json`, `calibrate_layers.py` и сравнение original/previous/smooth входят в существующий write set инструментов и visual evidence. Геометрия/alpha/цветовая согласованность модулей сохраняются.

Промежуточное evidence нового scope: AC-004 — runtime PASS на реальных XImage/XInventoryItem для AK74, M4A1, DesertEagle с несколькими модулями одновременно. AC-005 — offline PASS 448950 случаев, 9797 native graphs; 76286 BlockSlots-конфликтов явно исключены. Все 178 активных классов имеют композицию, compile issues=0. Цветовой проход v4 установлен: 1928 PNG, alpha сохранена побайтно, визуально проверены исходные/новые иконки и реальный открытый инвентарь. Evidence: `docs/design/weapon-layer-icons/live/layer-verification.json`. Полная spec остаётся approved из-за открытого AC-002 по именам; завершение иконок не означает выполнение переименований.

## Уточнение 29.09.2026: магазины АК-103 и внешний контур

Решение владельца: «сороковка и бубен от акма, быстросъемный убрать вообще»; также показана пропавшая обводка. Этот scope утверждён текущим сообщением без повторного согласования.

- `JAZZ-WEAPON-PRESENTATION-001-REQ-006` — АК-103 использует те же визуальные модели сороковки и барабана, что АКМ, с индивидуальной посадкой. Быстросъёмный магазин исключён из AvailableComponents только АК-103.
- `JAZZ-WEAPON-PRESENTATION-001-REQ-007` — внешний тёмный контур композиции сохраняет видимую толщину в реальной ячейке инвентаря, без швов между деталями.
- `JAZZ-WEAPON-PRESENTATION-001-AC-006` — runtime: корректная посадка 30/40/75, смена 30→40→75→30 не накапливает смещение; quick отсутствует в каталоге; соответствующие иконки совпадают с моделью.
- `JAZZ-WEAPON-PRESENTATION-001-AC-007` — runtime: сравнение контура на реальном тёмном фоне при размере игровой ячейки, все детали переднего плана рисуются после всех силуэтов.

Generated delta: items.lua и InventoryItem/AK103.lua синхронно меняют список магазинов; визуал drum в ModItemWeaponComponent получает ApplyTo=AK103. Метод AK103:UpdateVisualObj в существующем System_WeaponComponent_Set.lua вызывает родительский метод один раз, затем выставляет абсолютную локальную посадку. Баланс, вместимость, другие классы оружия не меняются. Write set дополнен InventoryItem/AK103.lua. Editor state/items/metadata остаются исключительными ресурсами текущей задачи.

Evidence: AC-006 и AC-007 — BLOCKED до новых runtime captures. Предыдущие результаты относятся к версии 6231 и не закрывают замечания владельца.

AC-006 — PASS runtime: шесть переключений 30→40→75 дважды, абсолютные offsets 0/-30/-35, повторный rebuild без накопления. Quick отсутствует в списке. Съёмка профиль/45°; 294 обновлённых AK103 native graphs, 6443 scoped cases. AC-007 — PASS runtime: EffectPixels=6 в слое, реальная ячейка и повторный ReloadLua; orphan-группы удаляются с восстановлением исходного tint. Новая агрегатная проверка: 446882 случаев, 75606 запрещённых сочетаний исключены. Имена AC-002 по-прежнему BLOCKED.

## Hybrid processing prototype — 02.10.2026

Решение владельца: «а без этого? скомбинировать с нашим» — разрешён прототип объединения присланного gen_weapon_icons.py с существующим native-layer pipeline, без недостающего capture.lua. Используем текущие снимки, фиксированные цветовые профили, Lua selector и размеры; переносим идею мягкого общего контура и лёгкой резкости. Runtime-установка и публикация в этот прототип не входят.

- `JAZZ-WEAPON-PRESENTATION-001-REQ-008`: optional offline hybrid style, контур от общей alpha после композиции, фиксированный масштаб параметров относительно высоты 110 px, исходные RGBA неизменны.
- `JAZZ-WEAPON-PRESENTATION-001-AC-008`: static/visual — сравнение current / soft / soft+sharp для AK103 (30/40/drum), AK74, DesertEagle и HiPower; размеры и placement тела совпадают, непрозрачный RGB soft-only неизменен, отсутствие alpha на краях и исходные файлы не меняются. Проверка runtime glow отдельно, до её выполнения preview не объявляется установленным.

Evidence AC-008: PASS (static/visual) — 7 builds, 25 source PNG unchanged, current fit byte-identical to HEAD, opaque RGB soft-only unchanged, dimensions and transparent edges PASS. Reviewed hybrid-review/comparison.png; preferred candidate is soft-only, sharpening remains optional. Artifacts: docs/design/weapon-layer-icons/live/hybrid-review/{review.html,verification.json,comparison.png}. Runtime glow is not verified or installed.

## Installation and AK-family magazines — 02.10.2026

Owner approval: «давай ... проверь ... на ак103 ... быстрый магазин можешь от акма взять ... на ак47 и заставах ... как и на тип56». Install soft-only treatment, verify actual UI. Re-enable AK103 quick magazine from AKM donor; review all four magazine types on AK103/AK47/Type56/Zastava_M70/ZastavaM92 against AKM, correct per-class visuals/attachment fit where necessary, recapture affected layer identities. ZastavaM76 only audit: different caliber, no unverified compatibility expansion. Preserve existing unrelated VZ58 file bytes. No commit/push/release requested for this change.

- `JAZZ-WEAPON-PRESENTATION-001-REQ-009`: native soft outline with color pass after all silhouette passes; no sharpening, unchanged scale and tint. Verify joint darkness and small inventory rendering; offline previews must not substitute runtime evidence.
- `JAZZ-WEAPON-PRESENTATION-001-REQ-010`: AKM magazine donor entities fit target receivers; quick magazine available on AK103; effective component graphs and rendered icons agree. Existing IDs and capacity definitions unchanged.
- `JAZZ-WEAPON-PRESENTATION-001-AC-009`: runtime — installed glow visible on full and inventory-sized icons, no black joints or tint loss after ReloadLua.
- `JAZZ-WEAPON-PRESENTATION-001-AC-010`: editor/runtime — official save/reload; 30/quick/40/drum cycle has correct entities and stable transforms; side/oblique captures checked for five target weapons, native selector regenerated/tested for affected builds.

AC-009 — PASS: nine installed full/small UI builds, glow=6, all silhouettes behind color, binder lifecycle/tint tests and reload verified. AC-010 — PASS: clean official editor save/reload revision 6235; 90 magazine transitions / 270 repeated updates; side and oblique captures reviewed; 448965 selector cases PASS. Evidence: docs/design/weapon-layer-icons/live/hybrid-installed/ and layer-verification.json. Full spec remains approved with AC-002 naming unresolved. Runtime glow differs from the offline Gaussian reference; legacy flat fallbacks keep the previous outline. Two pre-existing missing chip PNGs remain outside this delta.

## Evidence MAG-030 — 03.10.2026

Штатный магазин АК103 заменён в items.lua на существующий AKMWaffleMag/AKM Icon; отдельного generated companion нет, metadata не менялась. Исправления включены в существующий UpdateVisualObj. AC-MAG-030: PASS static — четырём вариантам выставляются абсолютные смещения, bbox верхних 20 мм совпадает с native reference до 0,7 мм; actual Lua 10 rebuilds без drift для каждого варианта. Quick items, wrap-cycle, generated sync PASS (0 blocking). Runtime/editor/human и пересъёмка составных иконок PENDING, прежний PASS по посадке не распространяется на новый скриншот владельца. [Evidence](../../design/weapon-texture-audit-20261003.md).

## Уточнение владельца 03.10.2026: пересъёмка и складной приклад

Approved: «иконки перегенерить», «когда складываешь через кнопку приклад иконка не обновляется».
- `JAZZ-WEAPON-PRESENTATION-001-REQ-REFRESH-031`: после финальных материалов переснять затронутые семейства и сохранить остальные; существующий setter и refresh UI должны обновлять HUD и inventory при fold/unfold без переоткрытия окна и без дополнительного wrap.
- `JAZZ-WEAPON-PRESENTATION-001-AC-REFRESH-031`: executable regression fold/unfold, проверка registry/слоёв, runtime UI и визуальная приёмка отдельно. NOT_RUN.

## Исправления визуального аудита 01.01.2027

Решение владельца от 01.01.2027 — исправить все отмеченные в аудите визуальные дефекты, включая вывернутые нормали SIG и остальных подтверждённых моделей. Перепроверить в игре. Разрешение относится к рабочим пакетам, без публикации и изменения сохранений.

- `JAZZ-WEAPON-PRESENTATION-001-REQ-032` — восстановить ориентацию граней и нормалей подтверждённых мешей, проверить дополнительные состояния этих же сущностей. Сохранить исходные UV, материалы, контракты сущностей и слотов.
- `JAZZ-WEAPON-PRESENTATION-001-REQ-033` — устранить визуальные пропуски, пересечения, неверные подписи, значки и кадрирование по журналу проверки. Не менять правила совместимости, боевую логику, характеристики или инвентарь.
- `JAZZ-WEAPON-PRESENTATION-001-AC-032` — static и runtime: сравнить ориентацию до и после, проверить освещение в JA3 при повороте.
- `JAZZ-WEAPON-PRESENTATION-001-AC-033` — runtime: повторить отмеченные сочетания на тестовых экземплярах, проверить два ракурса, экранные подписи и сохранение исходного выбора. Явно отметить неподтверждённое.

### Проверка визуальных исправлений 01.01.2027

- AC-032. Из 30 проверенных HGM изменены 29. Для 92 533 треугольников исправлено направление. После обработки нет отрицательных замкнутых оболочек в этих файлах. В JA3 проверены 24 ракурса SIG и 18 ракурсов девяти других предметов. В том числе исправлены две небольшие открытые взгляду замкнутые детали ВКС, у которых торцы выступают за окружающую поверхность. Неоднозначные результаты измерений остальных сущностей сами по себе не считаются доказательством ошибки.
- AC-033. На копиях в JA3 повторно собраны 1 327 различных конфигураций 120 предметов. Два последовательных обновления дали одинаковое представление и сохранили набор слотов. Снимки сделаны по всем 138 ID с замечаниями. Для 128 ID проверяли трёхмерный вид, для остальных десяти повторяли замечание к ячейке.
- В отдельной проверке Panzerfaust 3 проверены пустой и заполненный вид с учётом вложенных объектов. У первого нет дополнительной видимой модели, у второго есть ровно одна.
- Локальные доказательства в каталоге `jazz-visual-qa-20261231` включают `fixes.html`, `fixes.csv`, `fix-frames.csv`, `fix-engine.csv` и `fix-normals.csv`. В журнале различаются совпадающие сборки, тот же модуль в другой сборке и замеры в движке без повторного кадра. Последние не подтверждают визуальное качество конкретного ракурса. Все возможные сочетания не перебирались. Результаты относятся только к AC-032 и AC-033.

### Досъёмка по контрольной точке 01.01.2027

- AC-033. В русской версии JA3 при 2560 × 1440 на тестовых копиях повторены и осмотрены 894 замечания по 89 игровым ID. В очереди 882 номера конфигураций. После объединения четырёх пар с одинаковыми заполненными слотами у M14 Mk III остаётся 878 разных сборок. Исходные номера сохранены.
- В основном журнале 2 675 снимков. Для 887 выборов есть экран с меню, модель без подсказки и оборот. Для семи видов без меню сняты две стороны. Сверены выбранные слоты, видимые части, границы модели, положение указателя и подписи. Разница между экранной координатой JA3 и центром метки на снимке не превысила двух пикселей по каждой оси. Это измерение проверяет отрисовку, а место метки на модели проверялось по снимкам.
- При повторной проверке исправлены наложение карточек, переполнение текста, неверные значки и положение указателя. Отдельно проверены опоры на AA12 и Mini-Beryl, боковые элементы G36 и G36c, возврат к пустому слоту USAS12 и детали сборок R870, UZI и VZ58. Визуальные правки не меняют правила совместимости.
- Локальные результаты в `jazz-visual-qa-20261231` — `recheck-894.html`, `recheck-894.csv`, `resume894/marker-check.csv` и сводный `fixes-1454.csv`. В сводном журнале 1 386 повторов в той же сборке, 33 отдельных поворота, 27 проверок ячеек и 8 проверок на стенде. Снимки сверх очереди перечислены в отчёте отдельно. Охват ограничен замечаниями из журнала.
