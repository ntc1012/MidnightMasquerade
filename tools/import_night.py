"""Install optional local v0.25 artwork from the original packs, without publishing it."""
from pathlib import Path
from zipfile import ZipFile
import sys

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
            src = next(n for n in z.namelist() if n.endswith(suffix) and '__MACOSX' not in n)
            (out/name).write_bytes(z.read(src))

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
