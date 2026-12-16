"""Import the optional Quintino Pixels icons and Fantasy RPG Magic sounds."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
from zipfile import ZipFile

downloads = Path.home() / "Downloads"
icons = Path(sys.argv[1]) if len(sys.argv) > 1 else downloads / "skill_icons_by_quintino_pixels.rar"
sounds = Path(sys.argv[2]) if len(sys.argv) > 2 else downloads / "FREE_01_Fantasy_RPG_Magic_Starter_Kit_200_WAV.zip"
out = Path(__file__).resolve().parents[1] / "art/local_trial/skills"
out.mkdir(exist_ok=True, parents=True)
seven = shutil.which("7z") or Path(os.getenv("ProgramFiles", "C:/Program Files")) / "7-Zip/7z.exe"
for number in [18, 19, 27, 16, 22, 30, 3, 23, 34, 5, 47, 28]:
    member = f"24x24/skill_icons{number}.png"
    data = subprocess.check_output([seven, "x", "-so", icons, member.replace("/", os.sep)])
    if not data.startswith(b"\x89PNG"):
        raise ValueError(member)
    (out / f"{number}.png").write_bytes(data)

with ZipFile(sounds) as archive:
    for action, files in {
        "attack": ["Pyro_Dash", "Icicle_Dart_Shoot", "Tesla_Spark"],
        "skill": ["Fireball_Impact", "DeepFreeze_Glacial", "ShortCircuit_Burst"],
        "ultimate": ["Meteor_Fall_Whistle", "FrostNova_Blast", "Electric_Shield_Hit"],
    }.items():
        for element, suffix in zip(["ember", "frost", "storm"], files):
            entry, = [n for n in archive.namelist() if n.endswith(f"_{suffix}_01.wav")]
            (out / f"{action}-{element}.wav").write_bytes(archive.read(entry))
print("Installed 12 skill icons and 9 elemental sounds")
