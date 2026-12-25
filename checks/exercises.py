"""Run from the repository root on macOS with Swift 6."""
from pathlib import Path
import re
import subprocess
import tempfile

count = 0
for chapter in ("arrays", "strings", "traversal", "state"):
    source = Path("guides", chapter + ".md").read_text()
    blocks = re.findall(r"^```swift\n(.*?)^```$", source, re.M | re.S)
    for number, code in enumerate(blocks, 1):
        print(chapter, number, flush=True)
        with tempfile.TemporaryDirectory() as folder:
            Path(folder, "main.swift").write_text(code)
            subprocess.run(["swift", "-swift-version", "6", "-warnings-as-errors", "main.swift"],
                           cwd=folder, check=True, timeout=60)
        count += 1
assert count == 41, count
