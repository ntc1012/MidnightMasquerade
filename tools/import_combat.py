"""Install local Adventurer and optional Fantasy RPG Magic combat layers."""
from pathlib import Path
import sys
from zipfile import ZipFile

source = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.home() / "Downloads"
out = Path(__file__).resolve().parents[1] / "art/local_trial/combat"
out.mkdir(parents=True, exist_ok=True)
with ZipFile(source / "Adventurer-1.5.zip") as archive:
    (out / "adventurer.png").write_bytes(archive.read("adventurer-v1.5-Sheet.png"))

for pack, sheet in [("Bow", "bow"), ("Hand-Combat", "hand-combat")]:
    path = source / f"Adventurer-{pack}.zip"
    if path.exists():
        with ZipFile(path) as archive:
            (out / f"{sheet}.png").write_bytes(archive.read(f"adventurer-{sheet}-Sheet.png"))
for i, name in enumerate(["File.png", "File (1).png", "File 2022.png"]):
    if (source / name).exists():
        (out / f"steel{i}.png").write_bytes((source / name).read_bytes())

audio = source / "FREE_01_Fantasy_RPG_Magic_Starter_Kit_200_WAV.zip"
if audio.exists():
    with ZipFile(audio) as archive:
        for name, suffix in {
            "parry": "Angelic_Sword_Parry_Blinding_Sparks_02.wav",
            "slam": "Dawn_Hammer_Two_Handed_Ground_Pound_01.wav",
            "break": "Heavy_Tome_Of_Scripture_Slam_Shut_01.wav",
            "charge": "Holy_Avenger_Sword_Unsheathe_Chime_01.wav",
        }.items():
            entry, = [n for n in archive.namelist() if n.endswith(suffix)]
            (out / (name + ".wav")).write_bytes(archive.read(entry))
print("Installed combat assets in", out)
