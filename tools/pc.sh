#!/bin/bash
# Baut die Fassungen für Windows, Mac und Linux (Steam Deck) nach build/pc. Aufruf: bash tools/pc.sh [Windows Mac Linux]
cd "$(dirname "$0")/.." || exit 1
G=${GODOT:-../tools/godot}; O=build/pc; mkdir -p $O; touch build/.gdignore
# Ab jetzt jede Sprache: ohne vollständiges Englisch wird nichts gebaut (python3 tools/sprache.py)
python3 tools/sprache.py > /tmp/sprache.log 2>&1 || { cat /tmp/sprache.log; exit 1; }
timeout 250 "$G" --headless --import >/tmp/imp.log 2>&1; grep -E "SCRIPT|Parse" /tmp/imp.log
for p in ${@:-Windows Mac Linux}; do
	rm -rf "$O/$p" "$O/Kunterpark-$p.zip"; mkdir -p "$O/$p/Kunterpark"
	case $p in
		Windows) f="$O/$p/Kunterpark/Kunterpark.exe";;
		Mac) f="$O/Kunterpark-Mac.zip"; rm -rf "$O/$p";;
		Linux) f="$O/$p/Kunterpark/Kunterpark.x86_64";;
	esac
	# Mit Bildschirm (xvfb) backt Godot die Shader gleich mit ein, dann ruckelt der erste Start nicht. Für den Mac geht das nur auf einem Mac.
	R=(--headless); [ $p != Mac ] && R=(--rendering-method forward_plus --rendering-driver vulkan --audio-driver Dummy)
	xvfb-run -a "$G" "${R[@]}" --export-release $p "$f" > /tmp/pc_$p.log 2>&1; grep -E "ERROR|SCRIPT|WARN" /tmp/pc_$p.log | head
	[ $p != Mac ] && (cd "$O/$p" && zip -q -6 -r "../Kunterpark-$p.zip" Kunterpark)
	ls -la "$O/Kunterpark-$p.zip"
done
