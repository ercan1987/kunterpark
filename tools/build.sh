#!/bin/bash
# Baut docs/ (GitHub Pages) und build/web (Artefakt). Godot liegt in $GODOT oder ../tools/godot.
cd "$(dirname "$0")/.." || exit 1
G=${GODOT:-../tools/godot}
# Ab jetzt jede Sprache: ohne vollständiges Englisch wird nichts gebaut (python3 tools/sprache.py)
python3 tools/sprache.py > /tmp/sprache.log 2>&1 || { cat /tmp/sprache.log; exit 1; }
timeout 250 "$G" --headless --import >/tmp/imp.log 2>&1; grep -E "SCRIPT|Parse" /tmp/imp.log
"$G" --headless -s tools/lands.gd -- filter 2>&1 | grep -E "ERROR|SCRIPT"
rm -f docs/land_*
timeout 250 "$G" --headless --export-release Web docs/index.html >/tmp/exp.log 2>&1; grep -E "ERROR|SCRIPT" /tmp/exp.log | head
python3 tools/pack.py || exit 1
cp web/app-*.png web/app.webmanifest docs/
python3 tools/artifact.py build/web
