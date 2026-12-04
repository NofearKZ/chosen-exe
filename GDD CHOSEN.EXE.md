\# GDD: CHOSEN.EXE (Working Title)

\*\*Engine / Workflow:\*\* Roblox Studio + Rojo + Claude Code (Luau `--!strict`)

\*\*Genre:\*\* Asymmetric Tactical Horror / Social Deduction / Action-Showdown (1 Killer vs 4–6 Survivors)

\*\*Visual Identity:\*\* Glitch-Retro / Broken Cartridge aesthetic on standard Roblox R6/R15 player avatars + custom Roblox-style class accessories \& Super Morphs.

\*\*IP \& Brand Safety Rule:\*\* Do NOT use direct SEGA/Sonic trademarked names in code identifiers, UI strings, or asset names. Use stylized codenames (`Speedster`, `TwinTail`, `Guardian`, `Project50`, `Hammer`, `Overdrive`, `Rabbit`, `Sol`, `Psychic`, `Crocodile`, `OriginalX`, `AncientX`, `CursedPlush`, `Mimic`).



\---



\## 1. Server Architecture (Hub \& Reserved Servers)

1\. \*\*Start Place (`LOBBY\_PLACE\_ID`):\*\* Public hub (20–40 players) containing Gacha Spinners, Style Wardrobe, Class Mastery Leaderboards, Role Selector (`Survivor` / `Killer`), and Matchmaking Queues (`Casual` / `Ranked`).

2\. \*\*Match Sub-place (`MATCH\_PLACE\_ID`):\*\* Private arena place accessible ONLY via `TeleportService:ReserveServer()`.

&#x20;  - Lobby Matchmaker reserves an isolated server, writes match validation metadata (`MatchId`, `IsRanked`, `KillerUserId`, `SurvivorUserIds`) into `MemoryStoreService` (TTL 120s), and teleports players via `TeleportAsync`.

&#x20;  - Match Server loads player profiles directly from shared `DataStoreService` by `UserId` (never trusting `TeleportData` for ranks, spins, or currency).

&#x20;  - \*\*Studio Testing Flag:\*\* `GameConfigs.IsStudioTestMode = true` bypasses cross-place teleportation so matches run locally inside Roblox Studio Playtest.



\---



\## 2. Core Gameplay Loop

1\. \*\*Infiltration \& Ritual:\*\* Survivors spawn with their own Roblox avatars equipped with class/style accessories. 9–10 Emerald Altars spawn across the map; Survivors must restore \*\*7 Chaos Emeralds\*\* via holding interaction + QTE skill-checks.

2\. \*\*Hidden Chosen Mechanic:\*\* At match start, the server assigns ONE hidden `Chosen` survivor via weighted random.

&#x20;  - \*\*Strict Visibility Rule:\*\* ONLY alive Survivors see the `Chosen` marker (`BillboardGui` + HUD icon). The Killer NEVER receives the `Chosen` attribute or network payload.

&#x20;  - Creates social deduction: Survivors can protect the Chosen, or sabotage/bait them (failing QTEs, slamming gates) so the role reassigns to another alive survivor 3 seconds after death/disconnect.

3\. \*\*Health \& Void Cocoons (Replaces DBD Hooks):\*\*

&#x20;  - \*\*Healthy (With Rings):\*\* Survives 1 hit, scatters rings, receives a 2s speed boost, and enters Injured state.

&#x20;  - \*\*Injured (No Rings):\*\* Leaves dark glitch trails; next hit puts the survivor into Downed state.

&#x20;  - \*\*Void Cocoon:\*\* Killer seals a downed survivor into a Void Crystal on the spot (2 stages × 35s). Any teammate can break it open in 3 seconds.

4\. \*\*Dual Final Phase (Triggered at 7 Restored Emeralds):\*\*

&#x20;  - The `Chosen` transforms into a full custom 3D \*\*Super Morph\*\* (`player.Character` swap) with hover/flight, `LMB` Homing Strike, `Q` Chaos Burst, and `E` Aura Dash (costs 3 rings).

&#x20;  - \*\*Super Ring Timer:\*\* Starts at 50–60 rings, drains \*\*1 ring/sec\*\* passively, and loses \*\*8 rings\*\* per Killer hit. Alive teammates can collect map rings to extend Super duration.

&#x20;  - \*\*Scenario A (Team Alive — Evacuation):\*\* Killer is \*\*invulnerable to death\*\*; Super attacks stun (1.2s) and knock back the Killer. Two Giant Ring Portals open. Super player defends teammates during escape and must exit last.

&#x20;  - \*\*Scenario B (1v1 Left — Last Man Standing Duel):\*\* Escape portals lock. Killer gains a visible \*\*HP bar (280–360 HP)\*\* and becomes killable. Super form must deplete Killer HP to 0 before Super Rings hit 0.



\---



\## 3. Game Modes \& Monetization Balance

\### A. Casual Mode

\- Players equip Gacha \*\*Styles\*\* (`Common` 60%, `Rare` 25%, `Epic` 11%, `Legendary` 3.5%, `Mythic` 0.5%; Mythic Pity guaranteed at 150 spins; `LuckySpins` remove Common tier).

\- Styles attach custom `Accessory` assets (`Handle` + standard Roblox `Attachment` points) and define the Super Morph used in the finale.

\- Dynamic Match Events (`BloodFog`, `ChaosOverload`, `SignalJam`) trigger randomly without advance warning.

\- Paid GamePass (`Chosen Blessing`) increases Chosen selection weight by \*\*2.5x\*\* (base weight `100` -> `250`).



\### B. Ranked Mode

\- Separate MMR \& Ranks (`D -> C -> B -> A -> S -> X`) for \*\*Survivor\*\* and \*\*Killer\*\*. Matchmaker pairs Killer and Survivors of the \*\*exact same rank\*\*.

\- Gacha styles are disabled. Fixed \*\*Tournament Pool\*\* with a \*\*30s Draft \& Ban Phase\*\*:

&#x20; - 10s Ban Phase: Killer bans 1 Survivor; Survivors vote-ban 1 Killer.

&#x20; - 15s Pick Phase: Unique hero picks per team (no duplicates), blind Killer pick.

\- Dynamic Match Event name and exact trigger timestamp (e.g., `02:30`) are announced at match start / draft screen.

\- Paid `Chosen Blessing` weight multiplier is nerfed to \*\*1.4x\*\* (base weight `100` -> `140`).



\---



\## 4. Classes, Hybrid Killers \& Sub-Ranks

\- \*\*Survivor Classes (4 Archetypes):\*\*

&#x20; - `Runner` (`Speedster`, `Project50`, `Overdrive`): Faster stamina recovery \& vaulting.

&#x20; - `Stunner` (`Guardian`, `Hammer`, `Crocodile`): Stun/knockback skills; longer speed boost + Killer aura reveal when hit near the Chosen.

&#x20; - `Scanner` (`TwinTail`, `Rabbit`, `Sol`): Altar aura detection \& faster solo charging.

&#x20; - `Controller` (`Psychic`): Telekinetic push \& permanent Aura Link to the Chosen.

\- \*\*Killer Hybrid Classes (2 Archetypes per Killer):\*\*

&#x20; - `OriginalX` (`Chaser` / `Stealth`) — 300 Duel HP

&#x20; - `AncientX` (`Controller` / `Juggernaut`) — 360 Duel HP

&#x20; - `CursedPlush` (`Stealth` / `Controller`) — 280 Duel HP

&#x20; - `Mimic` (`Stealth` / `Chaser`) — 290 Duel HP

\- \*\*Class Mastery (Sub-Ranks):\*\* Tracks points per class (`Tier I` to `Tier IV Grandmaster` at 5,000 pts) for draft badges, chat titles, and Lucky Spin rewards. Killer points split 50/50 between their two hybrid classes. Does NOT affect matchmaking MMR.



\---



\## 5. Dynamic Balance, 30-Min Limit \& Hidden Impact

1\. \*\*60/40 Dynamic Handicap System:\*\* Starts at `60% Killer / 40% Survivors`. Each survivor death shifts `5%` toward survivors (`60/40 -> 55/45 -> 50/50` at 1–2 alive). Modifies environmental rules ONLY (`AltarQTEChance`, `RingSpawnInterval`, `AmbientNoiseHints`), NEVER player movement speeds or damage.

2\. \*\*Hidden Impact Score (`ImpactTracker`):\*\*

&#x20;  - Tracks Survivor utility (altar progress, Great QTEs, chase duration while altars progress, Void Cocoon rescues, bodyblocking near Chosen, Super escapes) and Killer efficiency (ring hits, downs, cocoons, altar kicks, eliminating Chosen, anti-camp penalty).

&#x20;  - Applies performance modifier (`-10` to `+12` MMR) to post-match rank calculations and awards post-match medals (`MVP`, `Chaos Keeper`, `Elusive`, `Chosen Shield`).

3\. \*\*30-Minute Match Limit (`1800s`):\*\* At `30:00`, the match halts immediately (no automatic Killer win). `ImpactTracker` compares Killer Efficiency Score vs. normalized Team Survivor Impact Score (or `% Super Rings` vs. `% Killer HP` if 1v1 Duel is active) to declare Winner or Draw.



\---



\## 6. Rojo Directory Structure

```text

src/

├── shared/

│   ├── Configs/

│   │   └── GameConfigs.luau

│   └── Remotes.luau

├── server/

│   ├── Core/

│   │   ├── PlayerDataManager.server.luau

│   │   ├── Matchmaker.server.luau

│   │   ├── GameManager.server.luau

│   │   └── ImpactTracker.luau

│   ├── Gameplay/

│   │   ├── ChosenSelector.luau

│   │   ├── HandicapManager.luau

│   │   ├── AltarSystem.server.luau

│   │   ├── MatchEventsManager.luau

│   │   ├── ShowdownCombat.luau

│   │   ├── DraftManager.luau

│   │   └── MatchTimer.luau

│   └── Systems/

│       └── GachaManager.server.luau

└── client/

&#x20;   └── Controllers/

&#x20;       ├── MovementController.client.luau

&#x20;       ├── AltarQTEClient.client.luau

&#x20;       ├── HUDController.client.luau

&#x20;       └── DraftUIController.client.luau

