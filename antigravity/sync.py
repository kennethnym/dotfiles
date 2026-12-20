"""Apply shared preferences without copying workspace trust or permissions into Git."""

import json
from pathlib import Path
from tempfile import NamedTemporaryFile

source = Path(__file__).with_name("settings.json")
target = Path.home() / ".gemini/antigravity-cli/settings.json"
shared = json.loads(source.read_text())
current = json.loads(target.read_text()) if target.exists() else {}
merged = {**current, **shared}

if merged != current:
    target.parent.mkdir(parents=True, exist_ok=True)
    with NamedTemporaryFile("w", dir=target.parent, delete=False) as tmp:
        json.dump(merged, tmp, indent=2, ensure_ascii=False)
        tmp.write("\n")
    Path(tmp.name).replace(target)
    print(f"Updated {target}")
