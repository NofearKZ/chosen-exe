--!strict
--[[
	Locale (shared: EN / RU)
	Lightweight, zero-dependency localization for CHOSEN.EXE.
	Strictly preserves proper nouns (CHOSEN.EXE, Green Hill, Angel Island, OriginalX,
	ClassicX, AncientX, CursedPlush, Mimic, Super, Hero/Style names, MMR, VHS, CH 01..07).

	Usage:
		local Locale = require(ReplicatedStorage.Shared.Util.Locale)
		local text = Locale.T("Lobby.Ready")
		local formatted = Locale.F("Lobby.Countdown", { sec = 5 })
		Locale.OnChanged(function(lang) ... end)
]]

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

export type Lang = "en" | "ru"

local Locale = {}

local STRINGS: { [string]: { en: string, ru: string } } = {
	-- General / Common
	["Lang.Label"] = { en = "Language", ru = "Язык" },
	["Lang.Name"] = { en = "ENGLISH", ru = "РУССКИЙ" },
	["Lang.Short"] = { en = "EN", ru = "RU" },
	["Common.On"] = { en = "ON", ru = "ВКЛ" },
	["Common.Off"] = { en = "OFF", ru = "ВЫКЛ" },
	["Common.Close"] = { en = "CLOSE", ru = "ЗАКРЫТЬ" },
	["Common.Back"] = { en = "BACK", ru = "НАЗАД" },
	["Common.Empty"] = { en = "(Empty)", ru = "(Пусто)" },
	["Common.Loading"] = { en = "LOADING...", ru = "ЗАГРУЗКА..." },
	["Common.Done"] = { en = "DONE", ru = "ГОТОВО" },
	["Common.Claim"] = { en = "CLAIM", ru = "ЗАБРАТЬ" },
	["Common.Claimed"] = { en = "CLAIMED", ru = "ПОЛУЧЕНО" },
	["Common.Equipped"] = { en = "EQUIPPED", ru = "НАДЕТО" },
	["Common.Equip"] = { en = "EQUIP", ru = "НАДЕТЬ" },
	["Common.Locked"] = { en = "LOCKED", ru = "ЗАКРЫТО" },
	["Common.Random"] = { en = "RANDOM", ru = "СЛУЧАЙНЫЙ" },
	["Common.Survivor"] = { en = "SURVIVOR", ru = "ВЫЖИВШИЙ" },
	["Common.Killer"] = { en = "KILLER", ru = "УБИЙЦА" },
	["Common.Survivors"] = { en = "SURVIVORS", ru = "ВЫЖИВШИЕ" },
	["Common.Killers"] = { en = "KILLERS", ru = "УБИЙЦЫ" },
	["Common.Casual"] = { en = "CASUAL", ru = "ОБЫЧНЫЙ" },
	["Common.Ranked"] = { en = "RANKED", ru = "РЕЙТИНГ" },
	["Common.You"] = { en = "YOU", ru = "ВЫ" },

	-- Main Menu (TV Room)
	["Menu.Play"] = { en = "PLAY", ru = "ИГРАТЬ" },
	["Menu.Guide"] = { en = "HOW TO PLAY", ru = "КАК ИГРАТЬ" },
	["Menu.Settings"] = { en = "SETTINGS", ru = "НАСТРОЙКИ" },
	["Menu.Language"] = { en = "LANGUAGE: EN", ru = "ЯЗЫК: RU" },
	["Menu.PressPlay"] = { en = "INSERT CARTRIDGE OR PRESS PLAY", ru = "ВСТАВЬ КАРТРИДЖ ИЛИ НАЖМИ ИГРАТЬ" },
	["Menu.LoadingTape"] = { en = "LOADING CHOSEN.EXE...", ru = "ЗАГРУЗКА CHOSEN.EXE..." },
	["Menu.GuideTitle1"] = { en = "01 ALTARS & SKILL-CHECKS", ru = "01 АЛТАРИ И СКИЛЛ-ЧЕКИ" },
	["Menu.GuideBody1"] = {
		en = "Hold [T] at all 7 Altars to power the Finale. Hit [Space] inside the zone on Skill-Checks: Great gives +4%, a Fail drops progress and makes a loud noise pulse.",
		ru = "Удерживай [T] у всех 7 алтарей, чтобы запустить финал. Нажимай [Space] в зоне скилл-чека: Идеально даёт +4%, промах сбрасывает прогресс и создаёт шум для убийцы.",
	},
	["Menu.GuideTouch1"] = {
		en = "Tap CHARGE at all 7 Altars to power the Finale. On Skill-Checks tap TAP! inside the zone: Great gives +4%, a Fail drops progress and alerts the Killer.",
		ru = "Нажми ЗАРЯДИТЬ у всех 7 алтарей для запуска финала. Во время скилл-чека жми в зоне: Идеально даёт +4%, промах снижает прогресс и привлекает убийцу.",
	},
	["Menu.GuideTitle2"] = { en = "02 THE HIDDEN CHOSEN", ru = "02 СКРЫТЫЙ ИЗБРАННЫЙ" },
	["Menu.GuideBody2"] = {
		en = "One Survivor is secretly the CHOSEN. Only living Survivors see the gold mark on the sidebar. The Killer never knows who it is. Protect them.",
		ru = "Один из выживших тайно является ИЗБРАННЫМ. Золотую метку видят только живые выжившие — убийца не знает, кто это. Защищайте его.",
	},
	["Menu.GuideTitle3"] = { en = "03 RINGS, SKILLS & COCOONS", ru = "03 КОЛЬЦА, НАВЫКИ И КОКОНЫ" },
	["Menu.GuideBody3"] = {
		en = "Use [Q]/[E]/[F] Hero Skills to escape or shield hits. 10+ Rings absorb 1 hit (dropping 10). Under 10 Rings: Injured -> Downed -> Void Cocoon. Hold [T] 3 s to rescue.",
		ru = "Используй навыки [Q]/[E]/[F], чтобы уходить от погони или блокировать удары. 10+ колец спасают от 1 удара (теряя 10). Меньше 10 колец: Ранен -> Повержен -> Кокон. Удерживай [T] 3 с для спасения.",
	},
	["Menu.GuideTouch3"] = {
		en = "Tap your skill icons to escape or shield hits. 10+ Rings absorb 1 hit (dropping 10). Under 10 Rings: Injured -> Downed -> Void Cocoon. Tap RESCUE next to a cocoon.",
		ru = "Нажимай иконки навыков для побега или защиты. 10+ колец спасают от 1 удара. Меньше 10 колец: Ранен -> Повержен -> Кокон. Нажми СПАСТИ рядом с коконом.",
	},
	["Menu.GuideTitle4"] = { en = "04 SUPER AWAKEN SHOWDOWN", ru = "04 ФИНАЛ И SUPER-ПРОБУЖДЕНИЕ" },
	["Menu.GuideBody4"] = {
		en = "At 7 Altars the Chosen presses [C] to Awaken ([LMB] Homing, [Q] Burst, [E] Dash, [C] Overdrive, [Space] Fly). Team alive: hold Portals. Alone: 1v1 Duel vs Killer.",
		ru = "После 7 алтарей Избранный жмёт [C] для Super-формы ([ЛКМ] Атака, [Q] Взрыв, [E] Рывок, [C] Ульта, [Space] Полёт). Команда жива: держите порталы. Один: дуэль 1v1.",
	},
	["Menu.GuideTouch4"] = {
		en = "At 7 Altars the Chosen taps AWAKEN. Super form: STRIKE homes in, tap Burst/Dash/Overdrive, hold FLY to fly. Team alive: hold Portals. Alone: 1v1 Duel.",
		ru = "После 7 алтарей Избранный жмёт ПРОБУЖДЕНИЕ. В Super-форме используй навыки и кнопку ПОЛЁТ. Команда жива: держите порталы. Один: дуэль 1v1.",
	},

	-- Settings (CH 07)
	["Settings.Header"] = { en = "CH 07 · SETTINGS", ru = "CH 07 · НАСТРОЙКИ" },
	["Settings.Language"] = { en = "Language", ru = "Язык" },
	["Settings.MusicVolume"] = { en = "Music Volume", ru = "Громкость музыки" },
	["Settings.SFXVolume"] = { en = "SFX Volume", ru = "Громкость эффектов" },
	["Settings.TerrorVolume"] = { en = "Terror Heartbeat", ru = "Сердцебиение ужаса" },
	["Settings.ShakeStrength"] = { en = "Camera Shake", ru = "Тряска камеры" },
	["Settings.ReduceGlitch"] = { en = "Reduce Glitch Flashes", ru = "Уменьшить глитч-вспышки" },
	["Settings.LowVFX"] = { en = "Low VFX Mode", ru = "Низкие эффекты (FPS)" },
	["Settings.ShiftLock"] = { en = "Match Shift Lock", ru = "Shift Lock в матче" },

	-- Lobby OSD Channels & Stations
	["Channel.Play"] = { en = "LOBBY", ru = "ЛОББИ" },
	["Channel.Gacha"] = { en = "GACHA", ru = "ГАЧА" },
	["Channel.Wardrobe"] = { en = "STYLES", ru = "СТИЛИ" },
	["Channel.Mastery"] = { en = "MASTERY", ru = "МАСТЕРСТВО" },
	["Channel.Quests"] = { en = "QUESTS", ru = "КВЕСТЫ" },
	["Channel.Dossier"] = { en = "DOSSIER", ru = "ДОСЬЕ" },
	["Channel.Settings"] = { en = "SETTINGS", ru = "НАСТРОЙКИ" },

	["Station.Play"] = { en = "MATCH LOBBY TV", ru = "ТВ-КОМНАТА МАТЧА" },
	["Station.Gacha"] = { en = "CAPSULE MACHINE", ru = "КАПСУЛЬНЫЙ АВТОМАТ" },
	["Station.Wardrobe"] = { en = "STYLE CLOSET", ru = "ГАРДЕРОБ СТИЛЕЙ" },
	["Station.Quests"] = { en = "QUEST BOARD", ru = "ДОСКА КВЕСТОВ" },
	["Station.Mastery"] = { en = "MASTERY SHRINE", ru = "АЛТАРЬ МАСТЕРСТВА" },
	["Station.Dossier"] = { en = "ARCHIVE TERMINAL", ru = "ТЕРМИНАЛ АРХИВА" },

	["Currency.Coins"] = { en = "COINS", ru = "МОНЕТЫ" },
	["Currency.Spins"] = { en = "SPINS", ru = "СПИНЫ" },
	["Currency.Lucky"] = { en = "LUCKY", ru = "УДАЧН." },
	["Lobby.InviteFriends"] = { en = "[+] INVITE FRIENDS", ru = "[+] ПРИГЛАСИТЬ ДРУЗЕЙ" },
	["Lobby.Menu"] = { en = "MENU", ru = "МЕНЮ" },
	["Lobby.Daily"] = { en = "DAILY", ru = "ЗАДАНИЯ" },
	["Lobby.Tuning"] = { en = "TUNING...", ru = "НАСТРОЙКА..." },
	["Lobby.MatchFoundLoading"] = { en = "MATCH FOUND · LOADING", ru = "МАТЧ НАЙДЕН · ЗАГРУЗКА" },
	["Lobby.Rookie"] = { en = "ROOKIE", ru = "НОВИЧОК" },

	-- Hybrid CRT Matchmaking Lobby Room (Concept 1)
	["Room.Title"] = { en = "CH 01 · MATCH LOBBY", ru = "CH 01 · КОМНАТА МАТЧА" },
	["Room.MiniOpen"] = { en = "OPEN LOBBY", ru = "ОТКРЫТЬ ЛОББИ" },
	["Room.Walk3D"] = { en = "WALK IN LOBBY", ru = "В ЛОББИ" },
	["Room.FullWardrobe"] = { en = "FULL WARDROBE", ru = "ВЕСЬ ГАРДЕРОБ" },
	["Room.PrivacyLabel"] = { en = "LOBBY ACCESS", ru = "ДОСТУП В ЛОББИ" },
	["Room.PrivacyOpen"] = { en = "OPEN", ru = "ОТКРЫТО" },
	["Room.PrivacyFriends"] = { en = "FRIENDS", ru = "ДРУЗЬЯ" },
	["Room.PrivacyClosed"] = { en = "CLOSED", ru = "ЗАКРЫТО" },
	["Room.HostTag"] = { en = "HOST", ru = "ХОСТ" },
	["Room.HostOnlyPrivacy"] = { en = "Only the Lobby Host can change access.", ru = "Только хост может менять доступ." },
	["Room.AccessBadgeOpen"] = { en = "ACCESS: OPEN", ru = "ДОСТУП: ОТКРЫТО" },
	["Room.AccessBadgeFriends"] = { en = "ACCESS: FRIENDS ONLY", ru = "ДОСТУП: ДЛЯ ДРУЗЕЙ" },
	["Room.AccessBadgeClosed"] = { en = "ACCESS: CLOSED", ru = "ДОСТУП: ЗАКРЫТО" },
	["Wardrobe.HintSurvivor"] = { en = "Select a style to inspect its skills and equip it to a slot.", ru = "Выбери стиль, чтобы изучить его навыки и экипировать в слот." },
	["Wardrobe.HintKiller"] = { en = "Select a Killer to inspect their abilities for Casual matches.", ru = "Выбери убийцу, чтобы изучить его навыки для обычных матчей." },
	["Wardrobe.SkillsTitle"] = { en = "SKILLS & ABILITIES", ru = "НАВЫКИ И СПОСОБНОСТИ" },
	["Wardrobe.EquipSlot"] = { en = "EQUIP TO SLOT {slot}", ru = "НАДЕТЬ В СЛОТ {slot}" },
	["Wardrobe.EquippedSlot"] = { en = "EQUIPPED IN SLOT {slot}", ru = "НАДЕТО В СЛОТ {slot}" },
	["Wardrobe.YourKiller"] = { en = "YOUR KILLER", ru = "ТВОЙ УБИЙЦА" },
	["Wardrobe.PlayAs"] = { en = "PLAY AS {name}", ru = "ИГРАТЬ ЗА {name}" },
	["Wardrobe.PlayRandom"] = { en = "PLAY RANDOM KILLER", ru = "СЛУЧАЙНЫЙ УБИЙЦА" },
	["Wardrobe.RandomTitle"] = { en = "Random Killer", ru = "Случайный убийца" },
	["Wardrobe.RandomMeta"] = { en = "A different killer every match", ru = "Разный убийца в каждом матче" },
	["Wardrobe.RandomDesc"] = { en = "Pick a Killer on the left to inspect their skills and always play as them in Casual matches. Ranked uses draft.", ru = "Выбери убийцу слева, чтобы увидеть его навыки и играть за него в обычных матчах. В рейтинге действует драфт." },
	["Common.CD"] = { en = "CD", ru = "КД" },
	["Common.Sec"] = { en = "s", ru = "с" },
	["Room.ReadyBtn"] = { en = "READY", ru = "ГОТОВ" },
	["Room.UnreadyBtn"] = { en = "NOT READY", ru = "ОТМЕНА" },
	["Room.StatusReady"] = { en = "READY", ru = "ГОТОВ" },
	["Room.StatusWaiting"] = { en = "NOT READY", ru = "НЕ ГОТОВ" },
	["Room.OpenSlot"] = { en = "OPEN SLOT — WAITING FOR PLAYER", ru = "СВОБОДНЫЙ СЛОТ — ОЖИДАНИЕ ИГРОКА" },
	["Room.RoleLabel"] = { en = "ROLE PREFERENCE", ru = "ПРЕДПОЧТЕНИЕ РОЛИ" },
	["Room.ModeLabel"] = { en = "MATCH MODE", ru = "РЕЖИМ МАТЧА" },
	["Room.LoadoutLabel"] = { en = "QUICK LOADOUT", ru = "БЫСТРЫЙ ВЫБОР" },
	["Room.SlotPrefix"] = { en = "SLOT", ru = "СЛОТ" },
	["Room.KillerPick"] = { en = "KILLER", ru = "УБИЙЦА" },
	["Room.PlayersHeader"] = { en = "LOBBY ROSTER", ru = "ИГРОКИ В ЛОББИ" },
	["Room.MiniHeader"] = { en = "LOBBY {total}/{max} · READY {ready}/{total}", ru = "ЛОББИ {total}/{max} · ГОТОВЫ {ready}/{total}" },
	["Room.MiniCountdown"] = { en = "STARTING IN {sec}s · READY {ready}/{total}", ru = "СТАРТ ЧЕРЕЗ {sec}с · ГОТОВЫ {ready}/{total}" },
	["Room.WaitMore"] = { en = "PRESS READY ({ready}/{min} READY TO START)", ru = "НАЖМИ ГОТОВ ({ready}/{min} ДЛЯ СТАРТА)" },
	["Room.AllReadyCountdown"] = { en = "ALL READY! LAUNCHING IN {sec}s...", ru = "ВСЕ ГОТОВЫ! СТАРТ ЧЕРЕЗ {sec}с..." },
	["Room.FillCountdown"] = { en = "MATCH STARTING IN {sec}s...", ru = "МАТЧ НАЧНЁТСЯ ЧЕРЕЗ {sec}с..." },
	["Room.Launching"] = { en = "LAUNCHING MATCH SERVER...", ru = "ЗАПУСК СЕРВЕРА МАТЧА..." },
	["Room.StudioPreview"] = { en = "STUDIO LOBBY PREVIEW — READY STATE ACTIVE", ru = "ПРЕВЬЮ В STUDIO — СТАТУС «ГОТОВ» АКТИВЕН" },
	["Room.UnreadyToSwitch"] = { en = "Cancel Ready first to switch role/mode.", ru = "Сначала сними статус «Готов»." },
	["Room.PlayBtn"] = { en = "▶ PLAY", ru = "▶ ИГРАТЬ" },
	["Room.StopBtn"] = { en = "■ STOP", ru = "■ СТОП" },
	["Room.FoundBtn"] = { en = "▶▶ FOUND", ru = "▶▶ НАЙДЕН" },
	["Room.FormatLine"] = { en = "1 KILLER VS {min}-{max}", ru = "1 УБИЙЦА VS {min}-{max}" },

	-- Quests short names
	["Quest.AltarCharge150"] = { en = "ALTARS", ru = "АЛТАРИ" },
	["Quest.GreatQTE3"] = { en = "GREAT CHECKS", ru = "ИДЕАЛ. ЧЕКИ" },
	["Quest.Rescue1"] = { en = "RESCUE", ru = "СПАСЕНИЕ" },
	["Quest.KillerHits5"] = { en = "KILLER HITS", ru = "УДАРЫ УБИЙЦЫ" },
	["Quest.PlayMatches2"] = { en = "MATCHES", ru = "МАТЧИ" },
	["Quest.WinMatch1"] = { en = "WINS", ru = "ПОБЕДЫ" },

	-- Gacha / Wardrobe / Mastery / Quests / Dossier headers
	["Gacha.Title"] = { en = "CH 02 · GACHA", ru = "CH 02 · ГАЧА" },
	["Gacha.Pity"] = { en = "MYTHIC PITY  {cur} / {max}   ({left} until guaranteed Mythic)", ru = "ГАРАНТ MYTHIC  {cur} / {max}   (осталось {left})" },
	["Gacha.Balance"] = { en = "Coins: {coins}   |   Normal Spins: {normal}   |   Lucky Spins: {lucky}", ru = "Монеты: {coins}   |   Обычные спины: {normal}   |   Удачные спины: {lucky}" },
	["Wardrobe.Title"] = { en = "CH 03 · STYLES", ru = "CH 03 · СТИЛИ" },
	["Mastery.Title"] = { en = "CH 04 · MASTERY", ru = "CH 04 · МАСТЕРСТВО" },
	["Quests.Title"] = { en = "CH 05 · DAILY QUESTS", ru = "CH 05 · ЕЖЕДНЕВНЫЕ КВЕСТЫ" },
	["Dossier.Title"] = { en = "CH 06 · DOSSIER", ru = "CH 06 · ДОСЬЕ" },

	-- Errors
	["Err.LeaveQueueFirst"] = { en = "Cancel Ready first.", ru = "Сначала сними статус «Готов»." },
	["Err.NotLobby"] = { en = "Queues are only available in the lobby.", ru = "Очередь доступна только в лобби." },
	["Err.NoArenaHere"] = { en = "Studio: test matches by pressing Play in the arena place.", ru = "Studio: для теста матча запусти плейс Arena." },
	["Err.AlreadyQueued"] = { en = "Already ready in the lobby.", ru = "Ты уже в статусе «Готов»." },
	["Err.DataNotLoaded"] = { en = "Profile still loading...", ru = "Профиль ещё загружается..." },
	["Err.TooFast"] = { en = "Slow down.", ru = "Не так быстро." },
	["Err.NoSpins"] = { en = "No spins left.", ru = "Спины закончились." },
	["Err.NotEnoughCoins"] = { en = "Not enough coins.", ru = "Недостаточно монет." },
	["Err.NotLoaded"] = { en = "Profile still loading...", ru = "Профиль ещё загружается..." },
	["Err.NotOwned"] = { en = "You do not own this style.", ru = "У тебя нет этого стиля." },
	["Err.InvalidSlot"] = { en = "Invalid style slot.", ru = "Неверный слот стиля." },
	["Err.UnknownKiller"] = { en = "That killer is not available.", ru = "Этот убийца недоступен." },
	["Err.RoleFilledKiller"] = { en = "Nobody picked Killer: you are the KILLER this round!", ru = "Никто не выбрал убийцу: в этом раунде ты УБИЙЦА!" },
	["Err.RoleFilledSurvivor"] = { en = "Too many Killers: you play SURVIVOR this round.", ru = "Слишком много убийц: в этом раунде ты ВЫЖИВШИЙ." },
	["Err.ReserveFailed"] = { en = "Could not open a match server. Try again.", ru = "Не удалось открыть сервер матча. Попробуй снова." },
	["Err.MatchStoreFailed"] = { en = "Could not open a match server. Try again.", ru = "Не удалось открыть сервер матча. Попробуй снова." },
	["Err.TeleportFailed"] = { en = "Teleport failed. Try again.", ru = "Ошибка телепорта. Попробуй снова." },
	["Err.PlayerLeft"] = { en = "A player left. Back in the lobby.", ru = "Игрок вышел. Возврат в лобби." },
	["Err.LobbyClosed"] = { en = "This lobby is closed by the host.", ru = "Лобби закрыто хостом." },
	["Err.LobbyFriendsOnly"] = { en = "This lobby is open to the host's friends only.", ru = "Лобби открыто только для друзей хоста." },
	["Err.NotHost"] = { en = "Only the lobby host can change lobby access.", ru = "Только хост может менять доступ в лобби." },
	["Err.Restricted"] = { en = "Spins can't be bought with Coins here. Earn them from matches, quests and daily bonuses.", ru = "Спины здесь нельзя купить за монеты — получай их за матчи, квесты и ежедневный вход." },

	-- Arena Match HUD & Prompts
	["HUD.Rings"] = { en = "RINGS", ru = "КОЛЬЦА" },
	["HUD.Altars"] = { en = "ALTARS", ru = "АЛТАРИ" },
	["HUD.PortalsOpen"] = { en = "PORTALS OPEN", ru = "ПОРТАЛЫ ОТКРЫТЫ" },
	["HUD.Duel"] = { en = "FINAL DUEL", ru = "ФИНАЛЬНАЯ ДУЭЛЬ" },
	["HUD.Chosen"] = { en = "CHOSEN", ru = "ИЗБРАННЫЙ" },
	["HUD.AwakenPrompt"] = { en = "PRESS [C] TO AWAKEN SUPER", ru = "НАЖМИ [C] ДЛЯ SUPER-ПРОБУЖДЕНИЯ" },
	["HUD.IntroSignal"] = { en = "SIGNAL LOCKED // MATCH STARTS IN", ru = "СИГНАЛ ЗАХВАЧЕН // МАТЧ ЧЕРЕЗ" },
	["HUD.IntroSurvive"] = { en = "AWAKEN THE ALTARS - SURVIVE", ru = "ПРОБУДИ АЛТАРИ — ВЫЖИВИ" },
	["HUD.IntroHunt"] = { en = "HUNT THEM DOWN - LEAVE NONE ALIVE", ru = "ОХОТЬСЯ — НЕ ОСТАВЬ НИКОГО В ЖИВЫХ" },
	["HUD.Healthy"] = { en = "HEALTHY", ru = "ЗДОРОВ" },
	["HUD.Injured"] = { en = "INJURED", ru = "РАНЕН" },
	["HUD.Downed"] = { en = "DOWNED", ru = "ПОВЕРЖЕН" },
	["HUD.Cocooned"] = { en = "COCOONED", ru = "В КОКОНЕ" },
	["HUD.Escaped"] = { en = "ESCAPED", ru = "СБЕЖАЛ" },
	["HUD.Eliminated"] = { en = "ELIMINATED", ru = "УСТРАНЁН" },
	["HUD.Restored"] = { en = "RESTORED", ru = "ВОССТАНОВЛЕН" },
	["HUD.SurvivorsWin"] = { en = "SURVIVORS ESCAPED", ru = "ВЫЖИВШИЕ СБЕЖАЛИ" },
	["HUD.KillerWins"] = { en = "KILLER VICTORY", ru = "ПОБЕДА УБИЙЦЫ" },
	["HUD.ReturnLobby"] = { en = "RETURN TO LOBBY", ru = "ВЕРНУТЬСЯ В ЛОББИ" },

	-- World Interaction Prompts
	["Prompt.ChargeAltar"] = { en = "[T] HOLD TO CHARGE ALTAR", ru = "[T] УДЕРЖИВАЙ — ЗАРЯДИТЬ АЛТАРЬ" },
	["Prompt.KickAltar"] = { en = "[T] KICK ALTAR", ru = "[T] СЛОМАТЬ АЛТАРЬ" },
	["Prompt.Rescue"] = { en = "[T] HOLD TO RESCUE", ru = "[T] УДЕРЖИВАЙ — СПАСТИ" },
	["Prompt.BreakMonitor"] = { en = "[E] / HIT TO BREAK MONITOR (+10 RINGS)", ru = "УДАРЬ / [E] — РАЗБИТЬ МОНИТОР (+10 КОЛЕЦ)" },
	["Prompt.Escape"] = { en = "ENTER RING TO ESCAPE", ru = "ВОЙДИ В КОЛЬЦО ДЛЯ ПОБЕГА" },
}

local SKILL_DESC_RU: { [string]: string } = {
	-- Survivor Q / E skills
	SpinCharge = "Свернись в клубок и рвани вперёд со скоростью 150% на 2.1 с. Пассив: Spin Jump.",
	AdrenalineRush = "Восстанавливает 60 стамины и ускоряет союзников в радиусе 20 стадов на 2.0 с.",
	QuickStep = "Мгновенный сверхзвуковой рывок на 22 стада вперёд с кратковременной защитой и сохранением скорости.",
	RingMagnet = "Притягивает все кольца на карте в радиусе 48 стадов (+3 экстренных кольца, если меньше 10) для Ring Boost.",
	PhaseWarp = "Телепорт-рывок на 32 стада вперёд с кратковременной неуязвимостью и багровым следом.",
	ChaosSpear = "Метает пробивающее золотое копьё Chaos Spear (38 стадов), сильно замедляя и отталкивая убийцу.",
	Overclock = "Запускает турбину: полностью восстанавливает стамину и даёт 148% скорости на 2.6 с.",
	KineticBarrier = "Плазменный щит на 3.4 с: полностью блокирует следующий удар убийцы и отбрасывает его назад.",
	CounterGuard = "Стойка парирования на 2.8 с: при ударе убийцы поглощает урон и оглушает его на 2.2 с!",
	EarthquakeSlam = "Удар кулаками по земле (18 стадов), отбрасывающий и оглушающий ближайших убийц.",
	PikoHammerSmash = "Призывает Piko Hammer и наносит удар по дуге 15 стадов, оглушая и отбрасывая убийцу!",
	HammerVault = "Высокий прыжок вперёд с помощью Piko Hammer и защитный барьер на 3.2 с ближайшему союзнику.",
	BassDrop = "Звуковая волна (36 стадов), отталкивающая, замедляющая (66% на 2.4 с) и подсвечивающая убийцу.",
	ScaleGuard = "Броня на 3.8 с: блокирует 1 удар убийцы и отвечает рывком с восстановлением стамины.",
	PropellerLift = "Раскручивает хвосты и взлетает на 3.5 с: удерживай прыжок, чтобы перелетать обрывы и погони.",
	RingDrop = "Сбрасывает 4 золотых кольца союзникам и подсвечивает ауру убийцы по всей карте на 4.5 с.",
	HealPulse = "Исцеляющая волна (22 стада): возвращает раненых союзников в здоровое состояние и даёт ускорение со стаминой.",
	EarGlide = "Полёт на ушах на 3 с (удерживай прыжок для набора высоты) и защитный оберег ближайшему союзнику на 3.6 с.",
	FireTornado = "Выпускает огненный вихрь (26 стадов), который отбрасывает, замедляет и раскрывает убийцу.",
	FlameDash = "Огненный рывок на 2.2 с со скоростью 146%, оставляющий пылающий след.",
	Levitate = "Поднимается в телекинетическом поле и плавно парит над препятствиями.",
	PsychicHold = "Телекинетический захват (26 стадов): резко замедляет убийцу (35% скорости на 2.6 с) и швыряет его назад!",
	-- Survivor F & C skills
	BreakawayBurst = "Снимает замедления, восстанавливает стамину и даёт мощный рывок вперёд на 140% скорости.",
	GuardBash = "Ближняя ударная волна, оглушающая и отбрасывающая убийцу.",
	EmeraldLink = "Резонанс алтарей: показывает все алтари, раскрывает ближайшего убийцу команде и даёт ускорение.",
	TelekineticPush = "Направленная психокинетическая волна, отталкивающая и замедляющая убийцу.",
	Awaken = "Финал Избранного: нажми [C] при 7/7 Изумрудов для Super-формы (автозапуск через 5 с). В Super-форме активирует Chaos Overdrive.",
	-- Killer skills
	CrimsonPursuit = "Требует 100% Bloodlust и прямую видимость (15–65 стадов). Задержка 0.65 с, затем неудержимый полёт к цели с когтями!",
	GodsTrickery = "Уходит в стелс на 6 с (скрывает радиус ужаса), оставляет ложного двойника и помечает ближайшего выжившего.",
	CrimsonSpin = "Сворачивается в багровый спин-шар (152% скорости на 2.2 с), нанося удар при таране. Пассив: Spin Jump.",
	StaticMirage = "Оставляет глитч-двойника и уходит в стелс на 4.5 с для внезапного захода с фланга.",
	VoidShockwave = "Тёмный взрыв (26 стадов), откатывающий прогресс ближайших алтарей и замедляющий выживших (65% на 3.2 с).",
	UnstoppableShell = "Броня джаггернаута на 5.5 с: игнорирует оглушения и отбрасывание, позволяя проламывать защиту.",
	CrimsonLunge = "Бесшумный скользящий рывок в стелсе (134% скорости, 4.5 с) для засады. Пассив: удерживай прыжок для полёта.",
	StitchSnare = "Устанавливает до 3 ловушек, которые замедляют (52%) и раскрывают наступившего выжившего.",
	FalseLunge = "Маскировка: бесшумный рывок (136% скорости на 2.2 с) без радиуса ужаса.",
	BlackSunPounce = "Истинная форма: чудовищный прыжок с ударной волной Black Sun (15 стадов) при приземлении!",
	BlackSunAwakening = "Переключение между маскировкой (скрытная, 55% радиуса ужаса) и Истинной формой (до 18 с, быстрее и длиннее удар).",
}

local listeners: { (Lang) -> () } = {}

local function detectDefaultLang(): Lang
	if RunService:IsClient() then
		local ok, loc = pcall(function()
			return LocalizationService.RobloxLocaleId
		end)
		if ok and type(loc) == "string" and string.sub(string.lower(loc), 1, 2) == "ru" then
			return "ru"
		end
	end
	return "en"
end

function Locale.Normalize(value: unknown): Lang
	if value == "ru" or value == "RU" then
		return "ru"
	end
	if value == "en" or value == "EN" then
		return "en"
	end
	return detectDefaultLang()
end

function Locale.GetLanguage(): Lang
	if RunService:IsClient() then
		local lp = Players.LocalPlayer
		if lp ~= nil then
			local attr = lp:GetAttribute("Setting_Language")
			if attr == "ru" or attr == "en" then
				return attr
			end
		end
	end
	return detectDefaultLang()
end

-- Enum.Font.Arcade lacks crisp Cyrillic glyphs in Roblox; use RobotoMono for RU so Cyrillic is razor-sharp!
function Locale.ArcadeFont(): Enum.Font
	return if Locale.GetLanguage() == "ru" then Enum.Font.RobotoMono else Enum.Font.Arcade
end

function Locale.T(key: string, langOverride: Lang?): string
	local entry = STRINGS[key]
	if entry == nil then
		return key
	end
	local lang = langOverride or Locale.GetLanguage()
	return if lang == "ru" then entry.ru else entry.en
end

function Locale.F(key: string, vars: { [string]: any }, langOverride: Lang?): string
	local template = Locale.T(key, langOverride)
	local result = string.gsub(template, "{([%w_]+)}", function(varName: string): string
		local v = vars[varName]
		return if v ~= nil then tostring(v) else `{varName}`
	end)
	return result
end

function Locale.SkillDesc(skillId: string, fallbackEn: string, langOverride: Lang?): string
	local lang = langOverride or Locale.GetLanguage()
	if lang == "ru" then
		local ru = SKILL_DESC_RU[skillId]
		if ru ~= nil then
			return ru
		end
	end
	return fallbackEn
end

function Locale.NotifyChanged(lang: Lang)
	for _, cb in listeners do
		task.spawn(cb, lang)
	end
end

function Locale.OnChanged(callback: (Lang) -> ()): () -> ()
	table.insert(listeners, callback)
	return function()
		local idx = table.find(listeners, callback)
		if idx ~= nil then
			table.remove(listeners, idx)
		end
	end
end

-- Auto-wire LocalPlayer attribute listener once on client so SettingsSync / SettingsController changes
-- immediately refresh every subscribed UI screen!
if RunService:IsClient() then
	task.spawn(function()
		local lp = Players.LocalPlayer
		if lp ~= nil then
			lp:GetAttributeChangedSignal("Setting_Language"):Connect(function()
				Locale.NotifyChanged(Locale.GetLanguage())
			end)
		end
	end)
end

return Locale
