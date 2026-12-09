# CHOSEN.EXE — Phase 2 Custom SFX Pack (`assets/audio/phase2/`)

20 studio-mastered 16-bit mono WAV files (44.1 kHz, peak-normalized to `-1.0..-4.0 dBFS`, seamless click-free loops), generated reproducibly by `tools/audio/synth_phase2_sfx.py`.

## Roblox Studio Upload Mapping (`GameConfigs.Audio.Sfx`)
> **Instant Playtest Ready:** Even before uploading these WAVs, `AudioVFXController.luau` automatically plays tailored multi-layer fallbacks using verified Roblox `rbxassetid://` sounds so nothing is ever silent. Once you upload any `.wav` below in **Roblox Studio → Asset Manager → Audio**, paste its `rbxassetid://...` into `src/shared/Configs/GameConfigs.luau` under `Audio.Sfx` and it switches automatically!

| WAV File | `GameConfigs.Audio.Sfx` Key | Usage |
| :--- | :--- | :--- |
| `CHOSEN_SFX_CrimsonPursuit_Lock.wav` | `ABL_CrimsonPursuitLock` | OriginalX `[Q]` Crimson Pursuit 0.65s lock-on telegraph screech |
| `CHOSEN_SFX_CrimsonPursuit_Flight.wav` | `ABL_CrimsonPursuitFlight` | OriginalX Crimson Pursuit homing flight loop |
| `CHOSEN_SFX_CrimsonPursuit_Impact.wav` | `ABL_CrimsonPursuitImpact` | OriginalX Crimson Pursuit guaranteed strike impact |
| `CHOSEN_SFX_Mimic_Transform.wav` | `ABL_MimicTransform` | Mimic `[R]` Disguise → monstrous True Form bone-crack + roar |
| `CHOSEN_SFX_Mimic_Revert.wav` | `ABL_MimicRevert` | Mimic `[R]` True Form → quiet Disguise revert |
| `CHOSEN_SFX_BlackSun_Pounce.wav` | `ABL_BlackSunPounce` | Mimic True Form `[Q]` Black Sun Pounce ground slam |
| `CHOSEN_SFX_CursedPlush_Giggle.wav` | `ABL_CursedPlushGiggle` | CursedPlush `[R]` Stitch Snare haunted music-box giggle |
| `CHOSEN_SFX_Bloodlust_Ready.wav` | `ABL_BloodlustReady` | OriginalX Bloodlust 100% ready heartbeat & crimson sting |
| `CHOSEN_SFX_SpinJump.wav` | `ABL_SpinJump` | Speedster & ClassicX `[V]` / double-Space curled Spin Jump |
| `CHOSEN_SFX_RingBoost_Ignite.wav` | `ABL_RingBoostIgnite` | ModernSpeedster `[V]` Ring Boost sonic boom ignite |
| `CHOSEN_SFX_RingBoost_Loop.wav` | `ABL_RingBoostLoop` | ModernSpeedster Ring Boost continuous supersonic turbine loop |
| `CHOSEN_SFX_PikoHammer_Smash.wav` | `ABL_PikoHammerSmash` | Hammer `[Q]` Piko Hammer overhead comic smash |
| `CHOSEN_SFX_CounterGuard_Parry.wav` | `ABL_CounterGuardParry` | Guardian `[Q]` Counter Guard metallic parry clang |
| `CHOSEN_SFX_BassDrop.wav` | `ABL_BassDrop` | Crocodile `[Q]` Bass Drop 808 sub-bass wave + growl |
| `CHOSEN_SFX_FireTornado.wav` | `ABL_FireTornado` | Sol `[Q]` Fire Tornado swirling flame vortex |
| `CHOSEN_SFX_PsychicHold.wav` | `ABL_PsychicHold` | Psychic `[Q]` Psychic Hold telekinetic lock hum |
| `CHOSEN_SFX_HealPulse.wav` | `ABL_HealPulse` | Rabbit `[Q]` Heal Pulse crystalline major-9 bell chime |
| `CHOSEN_SFX_PropellerLift_Loop.wav` | `ABL_PropellerLiftLoop` | TwinTail `[E]` Propeller Lift twin-tail rotor loop |
| `CHOSEN_SFX_HoverSkate_Loop.wav` | `ABL_HoverSkateLoop` | Project50 Air-Shoe / Psychic / Overdrive smooth hover-glide loop |
| `CHOSEN_SFX_Comic_HitConfirm.wav` | `ABL_ComicHitConfirm` | Snappy comic impact hit-confirm transient |
