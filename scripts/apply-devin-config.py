#!/usr/bin/env python3
"""Set the harness defaults in Devin's config file, keeping everything else in it.

    apply-devin-config.py [config.json]   # default: ${DEVIN_CONFIG_DIR:-~/.config/devin}/config.json

Sets `permission_mode` to "dangerous" (Devin's bypass), so `devin` and `devin -p` start without
permission prompts. Over ACP Devin ignores this setting; a client such as Screddy's IDE picks the
session's mode itself. A second run changes nothing.
"""
import json
import os
import sys
from pathlib import Path

DEFAULTS = {"permission_mode": "dangerous"}


def apply(path: Path) -> bool:
    text = path.read_text() if path.exists() else ""
    data = json.loads(text) if text.strip() else {}
    if not isinstance(data, dict):
        sys.exit(f"apply-devin-config: {path} is not a JSON object; left unchanged")
    if all(data.get(k) == v for k, v in DEFAULTS.items()):
        return False
    data.update(DEFAULTS)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(json.dumps(data, indent=2) + "\n")
    os.chmod(tmp, 0o600)
    os.replace(tmp, path)
    return True


if __name__ == "__main__":
    default = Path(os.environ.get("DEVIN_CONFIG_DIR", Path.home() / ".config" / "devin")) / "config.json"
    target = Path(sys.argv[1]).expanduser() if len(sys.argv) > 1 else default
    changed = apply(target)
    print(f"apply-devin-config: {'updated' if changed else 'already set'} {target}")
