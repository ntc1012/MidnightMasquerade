"""Install optional local v0.25 artwork from the original packs, without publishing it."""
from pathlib import Path
from zipfile import ZipFile
import sys
import subprocess, shutil

root = Path(sys.argv[1]) if len(sys.argv)>1 else Path.home()/'Downloads/MidnightMasquerade_FreeAssets'
out = Path(__file__).resolve().parents[1]/'art/local_trial/night'
out.mkdir(parents=True, exist_ok=True)
sources = list(root.rglob('*.zip'))
def pack(key, items):
    path = next((p for p in sources if key.lower() in p.name.lower()), None)
    if not path:
        print('Optional pack absent:', key)
        return
    with ZipFile(path) as z:
        for name, suffix in items.items():
            src = next((n for n in z.namelist() if n.endswith(suffix) and '__MACOSX' not in n), None)
            if not src:
                print('Optional sprite absent:', suffix)
                continue
            data = z.read(src)
            if name.endswith('.wav') and data[20:22] == b'\xfe\xff':
                if not shutil.which('ffmpeg'):
                    print('Skipping extended WAV without ffmpeg:', name)
                    continue
                subprocess.run(['ffmpeg','-loglevel','error','-y','-i','pipe:0','-c:a','pcm_s16le',str(out/name)],input=data,check=True)
            elif not (out/name).exists() or (out/name).read_bytes()!=data:
                (out/name).write_bytes(data)

pack('lantern_pack', {'lantern.png':'/Bronze/Lantern 1 - Beonze and Orange.png'})
pack('weather-overlays', {
    'market.png':'weather_fireflies_bg_64x64_24f.png',
    'foundry.png':'weather_ash_volcanic_fg_128x128_32f.png',
    'court.png':'weather_sakura_fg_128x128_32f.png',
    'canal.png':'weather_fog_dithered_back_128x128_16f.png'})
pack('pixelweatherfx', {'roofs.png':'/01_Rain_Storm/rain_loop_tile_128_128x128_8f.png',
                        'splash.png':'/rain_ground_splashes_loop_tile_128x16_128x16_8f.png'})

pack('night-market', {'paving.png':'ground_mid.png','boards.png':'plank_mid.png','skyline.png':'bg_far.png'})
pack('industrial_tileset', {'steel.png':'/1_Industrial_Tileset_1.png','forge.png':'/2_Industrial_Tileset_1_Background.png'})
pack('mossbackvillage_v1.1', {'keeper.png':'/npc_lamplighter_idle_strip4_32x32.png','water.png':'/water_surface_loop_strip4_64x16.png'})
pack('Gipsy', {'trader.png':'Gipsy spritesheet.png'})

pack('breakablecrates', {'wood.png':'wooden_crate_01_classic_break_strip.png',
                         'ice.png':'stone_block_10_ice_break_strip.png',
                         'venom.png':'wooden_crate_16_hazard_break_strip.png'})
pack('breakable_pots', {'pot.png':'breakable pots.png'})

for key, name, sheet in [
    ('fire_knight','fire','fire_FREE_SpriteSheet_288x128.png'),
    ('wind_hashashin','wind','wind_SpriteSheet_288x128.png'),
    ('leaf_ranger','leaf','Elementals_leaf_ranger_288x128_SpriteSheet.png'),
    ('ground_monk','earth','ground_monk_FREE_v1.3-SpriteSheet_288x128.png')]:
    pack(key,{name+'.png':sheet})
pack('FreeKnight', {'knight_'+clip+'.png':'Colour1/Outline/120x80_PNGSheets/_'+clip+'.png'
     for clip in ['Idle','Run','Jump','Fall','Roll','Hit','DeathNoMovement','AttackNoMovement',
                  'Attack2NoMovement','AttackComboNoMovement','Crouch']})
for source in root.rglob('Minotaur_-_Sprite_Sheet.png'):
    (out/'minotaur.png').write_bytes(source.read_bytes())

pack('poliglota', {'title.ttf':'PixelPoliglota-Free.ttf'})
pack('xoanvnmexel', {'body.ttf':'XoanVnmexelStandard.ttf'})
pack('soulslike', {'hp.png':'/HP Decrease.png','heal.png':'/Fast HP Recovery.png'})

# v0.26 combat cues and impact strips
pack('Hitstop-Vol3', {'parry.wav':'parry_perfect_01.wav','break.wav':'guard_break_01.wav'})
pack('Hitstop-Slash', {'crit.wav':'crit_slash_01.wav','light.wav':'slash_light_02.wav'})
pack('steel-and-impact', {'heavy.wav':'melee_combat_02_sword_heavy.wav','blade.wav':'melee_combat_03_blade_hit.wav'})
pack('Combat_Impacts', {'punch.wav':'punch_02.wav'})
pack('free-pixel-hit-and', {'spark.png':'steel_hit_spark_64x64_sheet.png','ring.png':'steel_impact_ring_64x64_sheet.png'})
pack('free-pixel-slashes', {'thrust.png':'steel_thrust_64x64_sheet.png'})
pack('free-pixel-barriers', {'bubble.png':'arcane_bubble_64x64_sheet.png'})

for file, dest in [('crystal_crab_.png','crab'), ('Dark_hand.png','hand')]:
    for source in root.rglob(file):
        (out/(dest+'.png')).write_bytes(source.read_bytes())

pack('Boss_Battle', {'tyrant.ogg':'Loops/Ogg/1. Abyssal Tyrant (Loop).ogg',
                     'sovereign.ogg':'Loops/Ogg/2. Soulrend Sovereign (Loop).ogg'})
pack('Loops_ogg', {'veil.ogg':'6. Veil of Eternal Nightfall (Loop).ogg'})
pack('torone-music', {'duel.ogg':'dark-fantasy-combat.ogg'})
for source in root.rglob('SPECTROX_spritesheet.png'):
    (out/'spectrox.png').write_bytes(source.read_bytes())

pack('SpireOfAsh', {f'node_{k}.png':f'map_node_{k}.png' for k in ('battle','boss','elite','shop','rest','event','treasure')})
rar = next(root.rglob('*Mimic*.rar'), None)
seven = shutil.which('7z') or r'C:\Program Files\7-Zip\7z.exe'
if rar and Path(seven).exists():
    for target,src in [('idle','Idle_Hidden'),('attack','Attack'),('crawl','Crawl')]:
        data=subprocess.check_output([seven,'e','-so',str(rar),'*Mimic_'+src+'.png','-r'])
        if data.startswith(b'\x89PNG'):
            (out/f'chest_{target}.png').write_bytes(data)

pack('FREE_Character_Blacksmith',{'smith.png':'03_[Work_Loop].png'})
pack('Training_Dummy_2D',{'dummy.png':'IDLE.png','dummy_hit.png':'HIT.png'})
pack('free-pixel-portals',{'portal.png':'arcane_portal_128x128_idle_strip.png'})
pack('Pixel_Dialogue_Portraits',{k+'.png':k+'_neutral.png' for k in ['rogue','old_sage','dwarf','elf_archer']})

pack("Black_scarf",{"scarf.png":"Mercenary_Idle_sheet.png"})
pack("NightBorne",{"nightborne.png":"NightBorne.png"})
pack("DarkFantasy_Pixel",{"hunter.png":"Aislynn_Bow_32x32-Sheet.png",
    "stone.png":"Golem-Sheet_Idle.png","stone_attack.png":"Golem_Attack-Sheet.png","stone_run.png":"Golem_Run-Sheet.png"})
pack("Bringer-Of-Death",{"bringer.png":"Bringer-of-Death-SpritSheet.png"})
pack("Undead_executioner",{"puppet.png":"png/idle.png","puppet_cast.png":"png/summon.png","puppet_hit.png":"png/attacking.png"})

# 0.28: retain the original frames in the ignored local installation.
sven = next((p for p in sources if p.name == 'Hero_Knight.zip'), None)
if sven:
    with ZipFile(sven) as z:
        for n in z.namelist():
            if '/Sprites/HeroKnight/' in n and n.endswith('.png'):
                (out/Path(n).name.replace(' ', '_')).write_bytes(z.read(n))
pack('darkfairy_full', {f'fairy_{clip}.png':f'/spritesheets/darkfairy_{clip}.png'
    for clip in ['phase1_idle','phase2_idle','phase1_castspell','phase2_castspell',
                 'phase1_hurt','phase2_hurt','transformation_into_phase2','phase2_death','phase2_summonspirits']})
pack('infernal-ui-lite', {f'health_{k}.png':f'1x/controls/bar_{k}.png' for k in ['track','fill_red']})
pack('Dark_Gothic_Cathedral', {f'abbey{i}.png':n for i,n in enumerate(['01_far_bg_sky.png','02_mid_bg_castle.png','03_ground_walkway.png','04_fg_debris.png','dg_tileset_grimdark_32x32.png'])})
pack('LanternStreetShops',{'shops28.png':'lantern_street_shops_800x200.png'})
pack('GaslitStreets',{'street28.png':'gaslit_streets_ground_800x200.png'})

pack('pixel-parallax-backgrounds', {f'forest{i}.png':'haunted_gothic_forest_'+name+'.png'
     for i,name in enumerate(['L0_sky_moon','L1_far_cathedral','L2_mid_dead_trees','L3_near_fog_graves','L4_foreground_branches'])})

pack("PixelUIPickupFX",{"gold.png":"coin_gold_spin_loop_16_16x16_8f.png","orb.png":"xp_orb_loop_16_16x16_8f.png","moon.png":"gem_ruby_sparkle_loop_16_16x16_8f.png","reward.png":"reward_chest_burst_128_128x128_14f.png"})
pack("pixel-pickups-sfx",{"treasure.ogg":"chest_open_01.ogg","pickup.ogg":"coin_01.ogg","legend.ogg":"loot_beam_rare_01.ogg"})
pack("SuperPixelEffects",{"temper.png":"block_parry_flash_128_128x128_7f.png"})
pack("free-pixel-magic-circle.",{"evolve.png":"hexagram-loop-blue-32.png"})
pack("Pixel_Art_Rock_Pile",{"rubble.png":"Rock Pile 1 - AZURE - BIG.PNG"})
pack("Emberforge_Relics",{f"stone{i}.png":src+".png" for i,src in enumerate("gem_soulstone crystal_ember crystal_void crystal_soul gem_firestone coins_gold gem_sapphire ore_iron ore_gold crystal_azure gem_topaz gem_emerald crystal_verdant crystal_crimson gem_amethyst ore_frostite".split())})
