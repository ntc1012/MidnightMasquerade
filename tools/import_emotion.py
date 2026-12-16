"""Install the optional v0.13 local study packs without publishing their source art."""
from pathlib import Path
from zipfile import ZipFile
import sys

source = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.home() / "Downloads"
out = Path(__file__).resolve().parents[1] / "art/local_trial/emotion"
out.mkdir(parents=True, exist_ok=True)

def install(pack, members):
    with ZipFile(source / pack) as archive:
        for dest, suffix in members.items():
            entry, = [n for n in archive.namelist() if n.endswith(suffix) and not n.startswith("__MACOSX")]
            (out / dest).write_bytes(archive.read(entry))

for folder, name, motion, idle in [
    ("Skeleton", "skeleton", "Walk", "Idle"),
    ("Goblin", "goblin", "Run", "Idle"),
    ("Mushroom", "mushroom", "Run", "Idle"),
    ("Flying eye", "eye", "Flight", "Flight"),
    ("Bat", "bat", "fly", "fly"),
]:
    bat = name == "bat"
    actions = [motion, idle, "attack" if bat else "Attack", "hurt" if bat else "Take Hit"]
    install("Monsters Creatures Fantasy 2.zip" if bat else "Monsters_Creatures_Fantasy.zip",
            {f"{name}{i}.png": f"/{folder}/{action}.png" for i, action in enumerate(actions)})
(out / "necromancer.png").write_bytes((source / "Necromancer_creativekind-Sheet.png").read_bytes())
effects = {1: "ShortCircuit_Burst", 2: "Icicle_Dart_Shoot", 3: "Fireball_Impact",
           4: "Necrotic_Touch", 12: "Electric_Shield_Hit", 13: "Tesla_Spark",
           14: "Rune_Activate", 23: "FrostNova_Blast", 24: "Time_Slow_Pulse", 34: "Pyro_Dash"}
install("FREE_01_Fantasy_RPG_Magic_Starter_Kit_200_WAV.zip",
        {f"rx{k}.wav": f"_{name}_01.wav" for k, name in effects.items()})
print("Installed six enemy skins and ten reaction sounds in", out)
