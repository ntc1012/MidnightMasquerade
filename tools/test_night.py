"""Run Godot scene tests with an isolated journal and check script assertions."""
from pathlib import Path
import os
import re
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
godot = sys.argv[1] if len(sys.argv) > 1 else "godot"
failed = []
for script in sorted((root / "tests").glob("*.gd")):
    with tempfile.TemporaryDirectory() as tmp:
        result = subprocess.run(
            [godot, "--headless", "--fixed-fps", "60", "--quit-after", "2000",
             "--script", f"res://tests/{script.name}", "--", "test", "fresh", "seed=48126"],
            cwd=root, env=dict(os.environ, MM_TEST_DIR=tmp), timeout=60,
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, encoding="utf-8", errors="replace")
        if result.returncode or re.search(r"\bERROR\b|Assertion|WARNING", result.stdout) or "PASS" not in result.stdout:
            failed.append(script.name)
            print(result.stdout)
        else:
            print("PASS", script.stem)
if failed:
    sys.exit("Failed " + ", ".join(failed))
