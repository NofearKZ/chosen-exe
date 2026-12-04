# CHOSEN.EXE — настройка Studio для первого тестового матча

Код синхронизирует Rojo (`rojo serve` + плагин Rojo → **Connect**). Руками в Studio создаются только карта и ассеты из этого списка.
Все имена ниже — точные: сервер ищет объекты по имени. Если ассета нет, игра не падает: в Output появится одно предупреждение `[StyleApplier]`, `[AltarSystem]`, `[ShowdownCombat]` или `[GameManager]` со ссылкой на этот файл.

Rojo сам создаёт (не трогать руками):

| Где | Что |
|---|---|
| `ReplicatedStorage.Shared` | конфиги, Remotes, Signal |
| `ReplicatedStorage.Remotes` | создаётся сервером при старте |
| `ServerScriptService.Server` | серверный bootstrap + модули |
| `StarterPlayer.StarterPlayerScripts.Client` | клиентский bootstrap + контроллеры |

---

## 1. Workspace

В Studio-тесте лобби и арена — одно и то же место. Держите арену в стороне от `SpawnLocation`.

- [ ] **SpawnLocation** (уже есть в Baseplate) — это лобби. Сюда же возвращаются выбывшие и сбежавшие (зрители) и все игроки после матча. Отодвиньте его от арены, например в `(0, 0.5, -200)`.

- [ ] **Folder `SurvivorSpawns`** — 4–6 Part в арене.
  - Свойства: `Anchored = true`, `CanCollide = false`, `Transparency = 1`, размер `2×1×2`.
  - Выжившие появляются на 3 стада выше детали, по кругу.

- [ ] **Folder `KillerSpawns`** — 1 Part, свойства как у `SurvivorSpawns`, на другом конце арены.

- [ ] **Folder `Altars`** — 9–10 алтарей. Каждый — Part (например `4×3×4`, `Anchored`) **или** Model с заданным `PrimaryPart`.
  - Имя объекта = ID алтаря, имена должны быть уникальными: `Altar01` … `Altar10`.
  - Радиус взаимодействия — 8 стадов от центра (Pivot), пинка убийцы — тоже 8.
  - Расставьте их минимум в 40 стадах друг от друга.
  - Завершённый алтарь сервер красит в зелёный неон. Цвет и материал вашей детали — исходный вид.

- [ ] **Folder `Portals`** — 2 портала эвакуации. Каждый — Part (`8×10×1`, `Anchored`, `CanCollide = false`) или Model с `PrimaryPart`.
  - Выживший сбегает, подойдя на 8 стадов к центру портала.
  - Состояние сервер пишет в атрибут `PortalState` (`Open` / `Locked`) и сам меняет цвет.

- [ ] **Folder `RingSpawns`** — 10–20 точек для колец на карте: маленькие Part, `Anchored`, `CanCollide = false`, `Transparency = 1`.
  - Кольцо появляется на 2.5 стада выше точки.
  - Интервал спавна зависит от гандикапа: атрибут `Workspace.RingSpawnInterval`.

- [ ] **Folder `Barriers`** — низкие стенки для перелезания (vault). Это Part (`Anchored`, высота **4–5** стадов, толщина 1).
  - Vault: **Space** вплотную к стенке, лицом к ней (до 4.5 стада). Runner перелезает быстрее.
  - Стенку выше 6 стадов над ногами перелезть нельзя.

- [ ] **Folder `Springs`** — пружины-трамплины: Part `4×1×4`, `Anchored`, можно `Material = Neon`.
  - Подбрасывают по `UpVector` детали: наклоните деталь, чтобы бросало вбок.
  - Скорость по умолчанию 90. Своя скорость задаётся атрибутом `LaunchSpeed` (Number) на детали.

- [ ] **StarterPlayer → `CharacterJumpHeight = 3`** (по умолчанию 7.2). Иначе 4–5-стадовые барьеры просто перепрыгиваются и vault теряет смысл.
  - На Super-морф это не влияет: у морфа свой Humanoid (см. ниже).

---

## 2. ServerStorage

### 2.1 Folder `StyleAccessories`

Внутри — объекты **Accessory**, имя строго как в `GameConfigs.Styles[*].Accessories` / `GameConfigs.Killers[*].Accessories`.

Как собрать один аксессуар:

1. Создайте Part или MeshPart и переименуйте его в **`Handle`**. Свойства: `Anchored = false`, `CanCollide = false`, `Massless = true`, размер ~`1×1×1`.
2. Внутрь `Handle` положите **Attachment** со стандартным именем точки аватара. Сервер крепит аксессуар через `Humanoid:AddAccessory`, поэтому имя должно совпадать с attachment'ом в R15-персонаже:
   - `HatAttachment` / `HairAttachment` — голова;
   - `FaceFrontAttachment` — лицо;
   - `BodyBackAttachment` — спина;
   - `WaistBackAttachment` — хвосты;
   - `LeftFootAttachment` / `RightFootAttachment` — обувь;
   - `LeftGripAttachment` / `RightGripAttachment` — оружие, перчатки.
3. Сгруппируйте: создайте **Accessory** и положите `Handle` внутрь.

**Минимум для первого теста** (стартовый стиль и все 4 убийцы):

| Имя Accessory | Attachment в Handle |
|---|---|
| `Acc_Speedster_Default_Head` | `HatAttachment` |
| `Acc_Killer_OriginalX_Head` | `HatAttachment` |
| `Acc_Killer_AncientX_Head` | `HatAttachment` |
| `Acc_Killer_CursedPlush_Head` | `HatAttachment` |
| `Acc_Killer_Mimic_Head` | `HatAttachment` |

**Для Ranked-драфта** нужны дефолтные аксессуары всех 10 героев. Все имеют вид `Acc_<Hero>_Default_Head`, кроме двух:

- `Acc_Project50_Default_Head`
- `Acc_Overdrive_Default_Head`
- `Acc_Guardian_Default_Head`
- `Acc_Hammer_Default_Head`
- `Acc_Crocodile_Default_Head`
- TwinTail — два аксессуара: `Acc_TwinTail_Default_Head` и `Acc_TwinTail_Default_Tails` (на `WaistBackAttachment`)
- Rabbit — `Acc_Rabbit_Default_Ears` (`HatAttachment`)
- `Acc_Sol_Default_Head`
- `Acc_Psychic_Default_Head`

Аксессуары гача-стилей (Rare…Mythic) перечислены в `src/shared/Configs/GameConfigs.luau`. Их можно добавлять постепенно: отсутствующий аксессуар даёт только warning.

### 2.2 Folder `SuperMorphs`

Внутри — модели **`Morph_<StyleId>`** для финальной фазы. Минимум для теста: `Morph_Speedster_Default`. Для Ranked — `Morph_<Hero>_Default` для всех 10 героев.

Самый быстрый способ сделать морф:

1. **Avatar → Rig Builder → R15 → Block Rig**: в Workspace появится `Dummy`.
2. Переименуйте его в `Morph_Speedster_Default`.
3. Проверьте структуру:
   - [ ] есть **Humanoid** с `RigType = R15`;
   - [ ] есть **HumanoidRootPart**;
   - [ ] у Model задан **`PrimaryPart = HumanoidRootPart`**;
   - [ ] **все** части `Anchored = false` (сервер дополнительно снимает Anchored при клонировании);
   - [ ] суставы — Motor6D (Rig Builder создаёт их сам).
4. Перекрасьте (например, в золотой `Neon`), можно добавить аксессуары прямо в модель.
5. У Humanoid морфа поставьте `JumpHeight = 7.2` (или больше): удержание **Space** в воздухе даёт парение Super-формы.
6. Перенесите модель в `ServerStorage.SuperMorphs`.

Без морфа Избранный трансформируется «на месте»: сервер вешает золотой `Highlight` (`SuperAura`), и всё остальное работает.

---

## 3. Настройки для теста

Все значения — в `src/shared/Configs/GameConfigs.luau`. Сохраните файл, и Rojo синхронизирует его сам.

| Что | Значение для теста | Зачем |
|---|---|---|
| `IsStudioTestMode` | `true` (уже) | матч идёт на том же сервере, без телепортов |
| `Matchmaking.StudioTestAllowSoloSurvivor` | `true` (уже) | матч из одного выжившего без убийцы |
| `Altars.ChargePercentPerSecond` | временно `20` | алтарь за 5 с вместо 100 с; до Super-фазы нужно 7 алтарей |
| `Data.StartingNormalSpins` | временно `200` | спины для проверки гачи и гаранта Mythic на 150-м спине. Без включённого API Services профиль хранится в памяти, поэтому каждый Play — новый профиль |

**Перед релизом верните эти значения.**

---

## 4. Сценарии проверки

### A. Соло (Play / F5)

1. Справа внизу панель лобби: **Survivor** → **Play Casual**. Через ~3 с начнётся матч без убийцы.
2. Проверьте:
   - [ ] спавн на `SurvivorSpawns`, аксессуар на голове;
   - [ ] HUD: таймер 30:00, 7 изумрудов, полоса 60/40;
   - [ ] надпись **YOU ARE THE CHOSEN**: единственный выживший всегда Избранный;
   - [ ] **Shift**: спринт, полоса стамины, истощение при 0;
   - [ ] **Space** у барьера: vault; пружины подбрасывают;
   - [ ] удержание **E** у алтаря: прогресс; периодически skill-check: **Space** в белой зоне (Good) или в золотой (Great +4%), промах — −10%;
   - [ ] 7 алтарей → Super-форма (морф или золотая подсветка), полоса Super-колец убывает 1/с;
   - [ ] **LMB / Q / E** (E — Aura Dash за 3 кольца), **Space** в воздухе — парение;
   - [ ] заход в портал → ESCAPED → экран результатов → через 12 с возврат в лобби.

### B. 1 на 1 (Test → Clients and Servers, 2 игрока)

1. Player1: **Killer → Play Casual**, Player2: **Survivor → Play Casual**.
2. Убийца:
   - [ ] **LMB** — удар (дальность 7 стадов, ±70° от взгляда, перезарядка 1.6 с);
   - [ ] **E** у заряженного алтаря — пинок (−15%, блок 10 с);
   - [ ] провал QTE выжившего показывает убийце красный «!» на месте шума.
3. Выживший:
   - [ ] удары ведут по цепочке Healthy (кольца) → Injured → Downed → Cocoon (2 стадии × 35 с) → Eliminated;
   - [ ] убийца **никогда** не видит метку Избранного.
4. При одном выжившем Super-фаза сразу переходит в **дуэль**: порталы заблокированы, у EXE полоса HP.

### C. 3+ клиентов

- [ ] Пинги на **G**: зажать, навести, отпустить. Их видят только выжившие.
- [ ] Метка «★ CHOSEN» над союзником.
- [ ] Спасение из кокона: удержание **E** рядом, 3 с.

### D. Ranked

1. Все игроки: **Play Ranked** (на старте у всех ранг D).
2. Откроется 30-секундный драфт: бан (10 с) → пик (15 с) → показ (5 с), затем интро и матч.

---

## 5. Управление

| Клавиша | Выживший | Убийца | Super-форма |
|---|---|---|---|
| Shift | спринт | — | — |
| Space | прыжок / vault / QTE | прыжок | парение в воздухе |
| E (удерж.) | алтарь / спасение из кокона | пинок алтаря | Aura Dash (3 кольца) |
| LMB | — | удар | Homing Strike |
| Q | — | — | Chaos Burst |
| G (удерж.) | колесо пингов | — | — |

---

## 6. Перед публикацией

- [ ] `IsStudioTestMode = false`.
- [ ] `LOBBY_PLACE_ID` / `MATCH_PLACE_ID` — ID двух мест одной вселенной. Оба места публикуются из этого же проекта.
- [ ] `GamePasses.ChosenBlessing` — ID геймпасса (0 = выключен).
- [ ] Game Settings → Security → **Enable Studio Access to API Services**, чтобы DataStore и MemoryStore работали и в Studio.
- [ ] Вернуть тестовые значения из раздела 3.
