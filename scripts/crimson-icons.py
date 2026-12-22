#!/usr/bin/env python3
"""Make "Papirus-Crimson": a crimson copy of the Papirus app icons.

Papirus itself is not changed. Run again after Papirus updates.
To undo: delete ~/.local/share/icons/Papirus-Crimson
"""
import os
import re
from pathlib import Path

SRC = Path("/usr/share/icons/Papirus/64x64/apps")
OUT = Path.home() / ".local/share/icons/Papirus-Crimson"

# brightness of the original colour -> new colour
RAMP = [
    (0.00, (0x2A, 0x0A, 0x12)),
    (0.30, (0x8F, 0x10, 0x29)),
    (0.52, (0xDC, 0x14, 0x3C)),
    (0.75, (0xF0, 0x7A, 0x8C)),
    (1.00, (0xF5, 0xEC, 0xEE)),
]
# Apps whose icon name Papirus does not know -> a Papirus icon to use instead
ALIASES = {
    "spotify-launcher": "spotify-client",
}
HEX = re.compile(r"#([0-9a-fA-F]{6}|[0-9a-fA-F]{3})(?![0-9a-zA-Z_-])")


def recolour(match):
    h = match[1]
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    r, g, b = (int(h[i:i + 2], 16) for i in (0, 2, 4))
    light = (0.299 * r + 0.587 * g + 0.114 * b) / 255
    for (x0, c0), (x1, c1) in zip(RAMP, RAMP[1:]):
        if light <= x1:
            t = (light - x0) / (x1 - x0)
            return "#%02x%02x%02x" % tuple(round(a + (z - a) * t) for a, z in zip(c0, c1))
    return "#f5ecee"


def main():
    if not SRC.is_dir():
        raise SystemExit(f"Papirus not found at {SRC}. Install papirus-icon-theme first.")
    apps = OUT / "64x64/apps"
    apps.mkdir(parents=True, exist_ok=True)
    count = 0
    for icon in SRC.glob("*.svg"):
        new = apps / icon.name
        if new.is_symlink() or new.exists():
            new.unlink()
        target = os.readlink(icon) if icon.is_symlink() else None
        if target and "/" not in target:
            new.symlink_to(target)  # keep Papirus's aliases as aliases
        elif icon.exists():
            new.write_text(HEX.sub(recolour, icon.read_text(encoding="utf-8")), encoding="utf-8")
        else:
            continue
        count += 1
    for name, target in ALIASES.items():
        link = apps / f"{name}.svg"
        if (apps / f"{target}.svg").exists() and not link.exists():
            link.unlink(missing_ok=True)
            link.symlink_to(f"{target}.svg")
    (OUT / "index.theme").write_text(
        "[Icon Theme]\nName=Papirus-Crimson\nComment=Crimson Papirus app icons\n"
        "Inherits=Papirus-Dark,Papirus,hicolor\nDirectories=64x64/apps\n\n"
        "[64x64/apps]\nContext=Applications\nSize=64\nMinSize=16\nMaxSize=512\nType=Scalable\n"
    )
    print(f"Done: {count} icons in {OUT}")


main()
