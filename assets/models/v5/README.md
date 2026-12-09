# CHOSEN.EXE — v5 Skinned R15 Models (`assets/models/v5/`)

All **20 playable models** in this folder are built in local Blender 5.3 as **Roblox-ready Skinned Mesh R15** rigs (Super forms only for Survivors + all 5 Killers + Piko Hammer prop):
- **Format:** `.glb` (embedded 1024×1024 PBR Albedo & Roughness) + `.fbx` (embedded textures) + `.blend` source.
- **Coordinate alignment:** Standing flat on `Y = 0`, facing **`-Z` forward** (`+Y` up) for direct Roblox Studio `Import 3D`.
- **Skeleton (R15 Bones):** `HumanoidRootPart` → `LowerTorso` → `UpperTorso` → `Head`, `Left/RightUpperArm` → `Left/RightLowerArm` → `Left/RightHand`, `Left/RightUpperLeg` → `Left/RightLowerLeg` → `Left/RightFoot`, plus character-specific secondary bones (`Jaw`, `Tail`, `TailL`/`TailR`, `Antenna`, `EarL`/`EarR`).
- **Comic/Manga Style (Variant A — ALL 20 Models):** Every character and prop uses 2-band directional IDW/Manga cel-shading + 45° Ben-Day halftone + Sobel color-border ink + a skinned 3D Inverted-Hull Black Ink Silhouette (`*_ComicInk`, `doubleSided = false`). `CHOSEN_v5_Project50_Super` & `CHOSEN_v5_Psychic_Super` additionally use tall Modern Sonic 06 / IDW proportions (`5.15–5.25` studs).

## Batch 0 (Pilot Reference Standard — Restyled)
| Model | Role | Tris | Height | Extra Bones |
| :--- | :--- | ---: | ---: | :--- |
| `CHOSEN_v5_RetroSuper` | Classic Super Sonic (`Speedster_Default`) | 13,619 | 4.40 | `Tail` |
| `CHOSEN_v5_OriginalX` | 2011X Killer (`OriginalX`, v5.6 Restyled) | 17,447 | 4.92 | `Jaw` |

## Batch 1 (Complete Killer Roster — 5 Killers, 6 Models total)
| Model | Role | Tris | Height | Extra Bones |
| :--- | :--- | ---: | ---: | :--- |
| `CHOSEN_v5_ClassicX` | Classic.EXE Killer (`ClassicX`) | 14,320 | 4.48 | — |
| `CHOSEN_v5_CursedPlush` | Tails Doll Killer (`CursedPlush`, v5.5) | 9,072 | 4.55 | `Antenna`, `TailL`, `TailR` |
| `CHOSEN_v5_Mimic_Disguise` | Mimic Form 1 — Faker (`Mimic`) | 13,600 | 4.42 | `Tail` |
| `CHOSEN_v5_Mimic_TrueForm` | Mimic Form 2 — Beast (`Mimic`) | 16,119 | 6.35 | `Jaw` |
| `CHOSEN_v5_AncientX` | Enlarged Weathered ClassicX w/ Chest X-Scar & Fur Tufts (`AncientX`) | 16,572 | 5.50 | — |

## Batch 2 (Speedster GamePass Skins + ModernSpeedster + Trio Super Morphs)
| Model | Role | Tris | Height | Extra Bones |
| :--- | :--- | ---: | ---: | :--- |
| `CHOSEN_v5_Speedster_Hyper` | Classic Hyper Sonic GamePass (`Speedster_Hyper`) | 13,856 | 4.42 | `Tail` |
| `CHOSEN_v5_Speedster_Dark` | Classic Dark Super Sonic GamePass (`Speedster_Dark`) | 14,192 | 4.46 | `Tail` |
| `CHOSEN_v5_ModernSpeedster_Super` | Modern Super Sonic (`ModernSpeedster`, 11th Hero) | 14,480 | 5.20 | `Tail` |
| `CHOSEN_v5_Project50_Super` | Tall Modern Comic Super Shadow (`Project50`, Variant A) | 17,596 | 5.15 | `Tail` |
| `CHOSEN_v5_Overdrive_Super` | Golden Super Neo Metal (`Overdrive`) | 14,505 | 5.10 | — |
| `CHOSEN_v5_Psychic_Super` | Tall Modern Comic Super Silver (`Psychic`, Variant A) | 17,599 | 5.25 | — |

## Batch 3 (Remaining 6 Super Hero Morphs + 3D Piko Hammer Prop)
| Model | Role | Tris | Height | Extra Bones |
| :--- | :--- | ---: | ---: | :--- |
| `CHOSEN_v5_Guardian_Super` | Super Knuckles (`Guardian`) | 14,536 | 4.72 | `Tail` |
| `CHOSEN_v5_Hammer_Super` | Super Amy (`Hammer`) | 14,199 | 4.42 | — |
| `CHOSEN_v5_Prop_PikoHammer` | 3D Piko Hammer Weapon Prop (Static) | 7,800 | 3.60 | *(Static Prop)* |
| `CHOSEN_v5_Crocodile_Super` | Super Vector (`Crocodile`, Vector-Ref Sculpt + Knuckles Eyes) | 14,800 | 5.30 | `Jaw`, `Tail` |
| `CHOSEN_v5_TwinTail_Super` | Super Tails (`TwinTail`) | 14,200 | 4.15 | `TailL`, `TailR` |
| `CHOSEN_v5_Rabbit_Super` | Super Cream (`Rabbit`) | 14,399 | 4.05 | `EarL`, `EarR` |
| `CHOSEN_v5_Sol_Super` | Burning Blaze (`Sol`) | 14,399 | 4.88 | `Tail` |

## Roblox Studio `Import 3D` Target Folders
Import each `.glb` via **Avatar / Home → Import 3D** (keep default scale, `Rig = R15` or `Skinned Mesh`), rename the imported `Model` to match the file stem (without `.glb`), and place into:
- **`ServerStorage.KillerMorphs`**: `CHOSEN_v5_OriginalX`, `CHOSEN_v5_ClassicX`, `CHOSEN_v5_CursedPlush`, `CHOSEN_v5_Mimic_Disguise`, `CHOSEN_v5_Mimic_TrueForm`, `CHOSEN_v5_AncientX`
- **`ServerStorage.SuperMorphs`**: `CHOSEN_v5_RetroSuper`, `CHOSEN_v5_Speedster_Hyper`, `CHOSEN_v5_Speedster_Dark`, `CHOSEN_v5_ModernSpeedster_Super`, `CHOSEN_v5_Project50_Super`, `CHOSEN_v5_Overdrive_Super`, `CHOSEN_v5_Psychic_Super`, `CHOSEN_v5_Guardian_Super`, `CHOSEN_v5_Hammer_Super`, `CHOSEN_v5_Crocodile_Super`, `CHOSEN_v5_TwinTail_Super`, `CHOSEN_v5_Rabbit_Super`, `CHOSEN_v5_Sol_Super`
- **`ReplicatedStorage.WorldProps`** (and/or `ServerStorage.WorldProps`): `CHOSEN_v5_Prop_PikoHammer`

> `StyleApplier.luau` automatically detects Skinned Mesh R15 models (with `Bone` hierarchies) and attaches them directly onto the player's rig without respawning, while `AnimationController.luau` drives both R15 `Bone`s and secondary bones (`Jaw`, `Tail`, `TailL`, `TailR`, `Antenna`, `EarL`, `EarR`).
> For all 20 Comic Variant A models, verify after `Import 3D` that the `*_ComicInk` MeshPart/SurfaceAppearance keeps `DoubleSided = false` (default in Roblox Studio) so the 3D ink outline renders cleanly.
