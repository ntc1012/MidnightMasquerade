# Midnight Masquerade — Asset Manifest (Ready for Interaction Code)

## Cập nhật ngày 15/12/2026

### Paper UI System

Túi đồ, cửa hàng, Field Notes và bảng kỹ năng dùng chung `scripts/paper.gd`. Thư mục `art/paper/` chứa sáu PNG gốc từ Humble Gift - Paper UI System v1.1 cùng `License.pdf`.

| File | Nguồn trong Sprites |
|---|---|
| desk.png | Book Desk/1.png |
| page.png | Paper UI Pack/Folding & Cutout/10 Calander/1.png |
| ribbon.png | Paper UI Pack/Folding & Cutout/2 Headers/4.png |
| seal.png | Content/5 Holders/3.png |
| slip.png | Paper UI Pack/Folding & Cutout/9 Rewards/1.png |
| card.png | Paper UI Pack/Folding & Cutout/8 Shop/1.png |

Kiểm tra thao tác bằng `godot --headless --fixed-fps 60 --script res://tests/paper.gd --quit-after 100 -- fresh seed=48126`.

### Môi trường

`scripts/places.gd` lấy vùng ảnh trực tiếp từ các atlas trong `art/places/`. Ba khu roofs, canal và court dùng ô va chạm gốc để xác định vị trí sàn và bục. Quiet Arcade thay lớp trang trí khi chuyển sang khu nghỉ. Chạy `godot --headless --script res://tests/places.gd -- fresh seed=48126` để kiểm tra.

| File | Nguồn | Sử dụng |
|---|---|---|
| town.png | Legacy Collection / Gothicvania / Gothic-Horror-Files / PNG / layers / tiles.png | Hốc đèn Ghost Market, mái Bell Roofs, cửa tiệm Quiet Arcade |
| iron.png, factory.png | Legacy Collection / Warped / sci-fi-interior-platform và parallax-industrial-web | Sàn thép, thùng và bồn Ash Canal |
| columns.png, textures.png | Gothicvania Cemetery / Environment / tileset.png và Textures-16.png | Cột, đá và bục kính Mirror Court |
| fireflies, snowfall, rising-embers, magic-motes | PVFX Foundry 1.4 / ambient / lit / grid | Đom đóm, tuyết, tàn lửa và hạt sáng |

### Quái và hiệu ứng

Ghost Market dùng 16 khung rời từ Gothicvania Cemetery. Mask Foundry dùng ba bộ Warped. Các file foe0..2 và foundry_foe0..2 cũ được giữ làm bản dự phòng. Các bộ mới trong `art/cast/` dùng kích thước gốc. `scripts/cast.gd` định nghĩa từng dải animation, hướng nhìn và điểm neo. Các bộ chỉ có một dải dùng chung chuyển động cho các trạng thái.

| Nguồn | Tên file trong dự án |
|---|---|
| Gothicvania Cemetery / Characters / Enemies (cemetery-license.pdf) | skeleton-clothed (Hawker), ghost-halo (Lantern), hell-gato (Porter) |
| Legacy Collection / Warped / Characters | space-marine-lite (Apprentice), bipedal-unit (Running Mask), mech-unit (Piston) |
| Legacy Collection / Gothicvania / Characters | ogre, death, crow, ghost, demon, skull, beast, wolf, eye, knight |
| Tiny RPG Character Asset Pack 01 | orc, soldier |
| Tiny RPG Character Asset Pack 02 | blood (Blood Monster_A), imp (Demon_A) |
| PVFX Foundry 1.4 / lit / grid | 6 hiệu ứng chiêu cuối và 8 hiệu ứng vũ khí từ ULTIMATE_START và WEAPON_START trong `scripts/fxdata.gd` |

Giấy phép đi kèm nằm ở `art/cast/public-license.pdf` (Legacy Collection) và `fx/foundry-license.txt` (PVFX). Kiểm tra khung hình bằng `godot --headless --script res://tests/cast.gd --quit-after 60 -- fresh seed=48126`.

> Toàn bộ asset dưới đây đã được tạo sẵn trong `D:\MidnightMasquerade\art\` và `D:\MidnightMasquerade\fx\`, đúng chuẩn `640×360` Nearest (`default_texture_filter = 0`) cho Godot 4.8.

## 1. Nhân vật chính & Vũ khí
| File | Kích thước | Grid / Cấu trúc | Ghi chú tích hợp |
|---|---|---|---|
| `art/local_trial/male_hero.png` | `1280 × 1024` | 10 cột × 8 hàng | Male Hero của Ozzbit Games, chỉ dùng cục bộ. Dự phòng bằng Soldier. |
| `art/weapons_8.png` | `512 × 64` | `8 cột × 2 hàng` (`64 × 32 px`) | 8 vũ khí GDD (Short Sword, Greatsword, Twin Daggers, Rapier, Halberd, Whip-Chain, Scythe, Scepter) × 2 trạng thái (Idle / Swing) |

## 2. Môi trường & Parallax (Dead Cells Style)
| File | Kích thước | Grid / Cấu trúc | Ghi chú tích hợp |
|---|---|---|---|
| `art/tiles.png` | `256 × 32` | `8 cột × 1 hàng` (`32 × 32 px`) | Phố Belle Époque (0..3: mặt đường, 4..5: nền gạch, 6..7: bục ban công sắt & đèn khí) |
| `art/tiles_foundry.png` | `256 × 32` | `8 cột × 1 hàng` (`32 × 32 px`) | **The Mask Foundry (Blue)**: sàn thép xanh lam, tấm lò hơi, băng tải/bục |
| `art/props_foundry.png` | `256 × 64` | 4 cụm prop (`64 × 64 px`) | Mặt nạ treo xích, khuôn đúc đồng nóng, cụm bánh răng, tinh thể hồi máu |
| `art/foundry0..3.png` | `820 / 1140 / 1472 / 1920 × 360` | 4 lớp Parallax | Nền sương xanh lam, bánh răng khổng lồ, lò đúc đồng, cột sắt & mặt nạ treo |
| `fx/env_foundry_fx.png` | `192 × 32` | `6 cột × 1 hàng` (`32 × 32 px`) | Hạt bụi sáng lam-vàng & hơi nước cho The Mask Foundry |

## 3. Kẻ địch & Boss
| File | Kích thước | Grid / Cấu trúc | Ghi chú tích hợp |
|---|---|---|---|
| `art/foe0..2.png` | `768 × 384` | `8 cột × 4 hàng` (`96 × 96 px`) | Top-Hat Duelist, Floating Chandelier, Clockwork Carriage |
| `art/foundry_foe0.png` | `768 × 384` | `8 × 4` (`96 × 96 px`) | **Apprentice** (Row 0: Patrol, 1: Telegraph, 2: Attack, 3: Hurt) |
| `art/foundry_foe1.png` | `768 × 384` | `8 × 4` (`96 × 96 px`) | **Running Mask** |
| `art/foundry_foe2.png` | `768 × 384` | `8 × 4` (`96 × 96 px`) | **Piston Hammer** |
| `art/boss_maskmaker.png` | `1024 × 512` | `8 cột × 4 hàng` (`128 × 128 px`) | **The Maskmaker** (Row 0: Phase 1 Porcelain, Row 1: Phase 2 Clockwork Brass, Row 2: Phase 3 Cracked Finale, Row 3: Slam/Hurt) |

## 4. Persona UI, Icons, Portraits & Cut-in
| File | Kích thước | Grid / Cấu trúc | Ghi chú tích hợp |
|---|---|---|---|
| `art/icons_gdd.png` | `192 × 72` | `8 cột × 3 hàng` (`24 × 24 px`) | Row 0: 6 Mặt nạ; Row 1: 8 Vũ khí; Row 2: 3 Độ hiếm + 3 Trait + `ONE MORE!` |
| `art/ui_persona_hud.png` | `256 × 128` | Atlas UI | Khung HP chéo, thanh Identity, ô Mặt nạ hình thoi, banner `ONE MORE!` |
| `art/onemore_cutin.png` | `640 × 120` | Dải Cut-in | Hiệu ứng cắt ngang màn hình khi kích hoạt `ONE MORE!` / `Masquerade` |
| `art/portraits_sheet.png` | `512 × 160` | `4 cột × 1 hàng` (`128 × 160 px`) | Bust-up Duelist, Maskmaker, Stagehand, Seamstress |

## Nightfall v0.14.1

| Source | Integration |
|---|---|
| PVFX Foundry, lit/grid | 18 additional sprite sheets in `fx/`. Frame counts, durations, pivots and sizes in `scripts/fxdata.gd` come from the corresponding manifests. See `fx/LICENSE.txt`. |
| Quintino Pixels, Skill Icons | Optional local 24 × 24 PNGs. Attack, passive, skill and ultimate each use three icons in Ember, Frost, Storm order. IDs are in `scripts/cards.gd`. |
| Fantasy RPG Magic Starter Kit | Nine optional local WAV files. See `tools/import_skills.py` for exact filenames. |

## Nightfall v0.15.0

| Source | Integration |
|---|---|
| Adventurer 1.5 by rvros | Optional local 385 × 592 sheet. The active region is 350 × 592 with seven 50 × 37 cells per row. |
| PVFX Foundry, lit/grid | Nine combat and movement strips, including charge glint, landing dust, guard shatter and perfect dodge. See `fx/LICENSE.txt`. |
| Fantasy RPG Magic Starter Kit | Four optional layers for charge, perfect dodge, guard break and ground slam. See `tools/import_combat.py`. |

## Elemental Evolution v0.16.0

- Added 29 PVFX Foundry strips for Wind, Shadow, Holy, Venom and Tide. See `fx/LICENSE.txt` and `scripts/fxdata.gd`.
- Optional local set now totals 32 Quintino Pixels icons and 24 Fantasy RPG Magic clips. Re-run `tools/import_skills.py` to refresh `art/local_trial/skills/`. Each element has four icons and three sounds. The portable build uses PVFX frames and built-in sounds.

## Weapon Overhaul v0.17.0

- Optional Adventurer Bow and Hand Combat by rvros. The local importer copies the original sheets to `art/local_trial/combat/`. The hand-combat sheet drives Iron Fists. Since v0.17.1 the game composes custom blades into Adventurer sword poses at runtime, keeping the original glove and slash frames.
- User-supplied `File.png`, `File (1).png` and `File 2022.png` provide three local 6 by 5 sheets of 32 px weapon sprites. The base and eight elemental variants per blade family are mapped in `scripts/performance.gd`. Source sheets remain local.
- The game draws fallback weapons, arrows, bow and fist emblems in code.

## Relics & Treasure v0.19.0

- Shikashi's Fantasy Icons Pack v2, transparent atlas, supplied by the project owner. The relic UI, passage symbols and animated chest reference 32 × 32 cells. Shikashi credits [Game-icons.net](https://game-icons.net/) for designs based on icons licensed under [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).
- User-supplied tracks `full-ensemble.webm`, `thin-ocarina.webm` and `deep-drums.webm` were normalized, trimmed at the silent tails and converted to Ogg Vorbis at 44.1 kHz. Original WebM files remain outside the project. Source artist and distribution terms were not supplied with these tracks.

## Eteru Combat VFX v0.19.0.1

[SunneV / Eteru-ThreeJS-VFX](https://github.com/SunneV/Eteru-ThreeJS-VFX), supplied offline build 2026.12.14. See [Apache 2.0](fx/eteru-license.txt) and [upstream notices](fx/eteru-notice.txt). The game ships a transparent rendered atlas with fixed framing, custom timing windows, adjusted density and quantized alpha. No Eteru editor, JavaScript runtime or audio is bundled.

Rows in `fx/eteru_combat.png` use preset IDs 251, 252, 256, 4033, 145, 286, 287, 317, 821, 320, 30 and 259 in that order. Each row has ten 96 × 96 frames. To regenerate, unpack the offline build's `dist/source.zip`, install its Three.js dependency (0.187.0), and run `node tools/bake_eteru.mjs "<source root>"` from the game root with Node 22+ and Chrome or Edge installed. The source root contains `src/api/index.js` and `mcp/render/browser.mjs`. Reimport with Godot after baking.

## Eteru Element VFX v0.19.0.2

Same SunneV offline source, license and prerequisites as [Eteru Combat VFX](#eteru-combat-vfx-v01901). Run `node tools/bake_magic.mjs "<source root>"` and reimport in Godot. [The exporter](tools/bake_magic.mjs) lists the preset IDs, framing, timing and palette adjustments. Each row contains ten 96 × 96 frames with quantized alpha.

- `fx/eteru_cards.png` has eight rows per slot in attack, passive, skill and ultimate order.
- `fx/eteru_casts.png` has eight cast flashes followed by eight pulses. Both sheets follow `cards.gd` element order.
- `fx/eteru_pairs.png` follows the 28 reaction IDs in `reactions.gd`.

## Encounter VFX v0.19.0.3

Same Eteru build and license as above. Run `node tools/bake_magic.mjs "<source root>" foes` for `fx/eteru_foes.png`. The 40 rows match the enum in `scripts/encounter_vfx.gd`, including two reward rows for chest and shard pickups.

## Weather v0.19.0.4

Same Eteru build and license. `node tools/bake_magic.mjs "<source root>" weather` renders `fx/eteru_weather.png` in zone order, first five foreground accents then five ambient layers.

## v0.25 local art

The local pack installer reads original ZIPs and the Minotaur sheet from MidnightMasquerade_FreeAssets. Run `python tools/import_night.py "C:\path\to\MidnightMasquerade_FreeAssets"` and then `godot --headless --import`. No archive or optional extracted artwork belongs in Git. Keep the source packs and their license files for attribution and distribution review.

- Art: NightCat Works (Night Market). Industrial Tileset, Mossback Village v1.1, Gipsy, Pixel Art Lantern Pack, Pixel Weather Overlays and PixelWeatherFX.
- Breakable Crates & Blocks and Breakable Pots.
- FreeKnight by aamatniekss, Elementals (Fire Knight, Wind Hashashin, Leaf Ranger and Ground Monk), Minotaur.
- Soulslike UI Kit. Píxel Políglota by Facilo. XoanVnmexel by Kamerua.

To verify the optional art, run `godot --headless --fixed-fps 60 --script tests/night_art.gd -- test local`. Omit `--headless` and append `capture` to save selection, five room previews and the shop under `user://`.

## v0.26 optional combat assets

The installer also reads the following packs from MidnightMasquerade_FreeAssets. Use FFmpeg on PATH for the extended steel WAVs. Godot reads the remaining WAV and Ogg files directly.

- Combat Impacts SFX Lite, Steel and Impact, Hitstop Vol. 2 and Vol. 3 (Yuanqian Ye / yetiancai).
- Mira Forge pixel sparks, thrust and barrier sheets.
- Crystal Crab, Dark Hand and SPECTROX sprite sheets.
- AlkaKrab music loops (Abyssal Tyrant, Soulrend Sovereign, Veil of Eternal Nightfall) and Torone Dark Fantasy Combat. Retain the original pack license documents with the local source files.

Without these files the game uses its bundled sound cues, music and enemy artwork. The optional content and its archives are excluded from Git.

## v0.27 — Chợ đêm và đối thủ

Chạy `python tools/import_night.py` rồi mở Godot để nhập lại. Có thể truyền thư mục chứa các gói làm đối số đầu tiên. Script tìm các tệp trong `~/Downloads/MidnightMasquerade_FreeAssets` theo mặc định, ghi bản dùng thử vào `art/local_trial/night` và giữ các bản gốc ngoài Git. Rương Mimic cần 7-Zip để đọc RAR.

| Gói cục bộ | Vị trí sử dụng |
| --- | --- |
| SpireOfAsh, Mimic Chest | Biểu tượng phòng, rương và hoạt ảnh Mimic |
| MoonRoar Blacksmith, Training Dummy, Free Pixel Portals | Lò rèn, bia tập, cổng rời chợ |
| Pixel Dialogue Portraits, Gipsy, Black Scarf NPC | Hội thoại trong chợ và Linh sau khi giải cứu |
| NightBorne, DarkFantasy Pixel AssetPack | NightBorne, Aislynn và Golem trong phòng tinh nhuệ hoặc võ đài |
| Undead executioner, Bringer of Death | Nhánh thứ hai của trận cuối hồi I và II |

Khi thiếu sprite cục bộ, đối thủ dùng hình thay thế có sẵn trong game. Các gói này do người dùng cung cấp để thử nghiệm. Kiểm tra điều khoản từng gói trước khi phân phối hình gốc.

## 0.28 — Local trial art

Run python tools/import_night.py and reimport in Godot. Sven Thole Hero Knight supplies the sword and shield, chierit Elementals supplies the other four weapons. Dark Fairy replaces the procedural Madam silhouette. Infernal UI, Dark Gothic Cathedral, Lantern Street Shops and Gaslit Streets are local overrides. Original archives and derived textures stay outside Git. FreeKnight, the earlier hero sheets and procedural art are retained for fallback. Review each archive license before distribution.

### Rebuilding the 0.28 visual overrides

1. Run `python tools/import_night.py` against the local collection, including the forest layers from Pixel Parallax Backgrounds Vol 1.
2. Run `godot --headless --import` followed by `godot --headless --script tools/bake_normals.gd`.
3. Run `godot --headless --import` again. The normal maps use luminance from the sprite sheets. They share the original sheet layouts.
4. Verify the five local weapon sets with `godot --headless --script tests/night_art.gd -- test fresh seed=48126 local normals` using an isolated MM_TEST_DIR.

Dark Fairy supplies the phase transition and death strips. Missing optional files retain the procedural silhouette. LuizMelo alternatives and 3D prototype packs remain unmodified outside the repository.

### 0.29 local packs
Run tools/import_night.py on MidnightMasquerade_FreeAssets folders 26–31. PixelUIPickupFX, Pixel Pickups SFX Lite, SuperPixelEffects, Free Pixel Magic Circle, Pixel Art Rock Pile and Emberforge Relics are optional, local-only. Keep the original licenses with the packs. Public builds use the existing atlas, procedural shapes and sound cues.
