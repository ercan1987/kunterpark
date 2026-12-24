# Stand von Kunterpark

Zum Weiterarbeiten zuerst hier lesen, dann `README.md` (Aufbau, Dateien). Zuletzt geändert: 24.12.2026.

## Runden bisher
1. Aufbauspiel mit 5 Fahrgeschäften, Achterbahn-Baukasten, Besuchern, Personal
2. Viel mehr Buden, Besuchermodus, Parktage mit steigender Schwierigkeit
3. Auf 30 Fahrgeschäfte erweitert
4. Super- und Mega-Umbauten, sehr teuer und auffällig
5. Ruhige Fahrten (dem Auftraggeber wurde sonst übel: **keine Speedlines, Horizont immer gerade, je Stufe nur wenig flotter**), sichtbarer Schmutz und Reparaturen, Rucksack, Hotels, Anreise, größere Insel
6. Kasse mit Karten und Preisen, Parkbuch mit Statistik, neue Töne aus echten Aufnahmen, neue Preise
7. Geführter Einstieg, Themenwelten, Paraden und Shows, Erfinderwerkstatt, Familien mit verlorenem Kind, Jahreszeiten mit Festen, sechs neue Aufgaben

## Vorgaben des Auftraggebers
- Für Kinder: bunt, einfach, wenig Text. Vorlage ist Theme Park World.
- Töne natürlich, nie in Dauerschleife, nur am Ort des Geschehens.
- Umbauten und Inselstufen sollen extrem teuer bleiben.

## Wo man dreht
- Eintritt: `Desk._count_worth()` (was der Park wert ist) und `Desk.tip()` (Bommels Vorschlag)
- Fahrpreise: `Guest.price_for()`; Wahl der Bahn: `Guest._choose()`
- Unterhalt und Schwierigkeit: `Director.bills()`, `STEP`
- Themenwelten: `Themes.GOALS`, `R` und `bonus()`
- Erfindungen: `Research.IDEAS` (Kosten, Text); die Wirkung steht jeweils dort, wo `research.has("…")` abgefragt wird
- Familien: Anteil in `Crowd.spawn_any()`, Größe in `Family.plan()`, Abstand zwischen zwei verlorenen Kindern `_lose_t`
- Jahreszeiten: `Season.LEN` und `Season.T`; Farben in `ground.gdshader` und `toy.gdshader` (`snow`, `autumn`, `spring`)
- Neue Aufgaben mitten in der Liste: Versionsnummer beim Speichern erhöhen und in `Game.apply()` verschieben (jetzt Version 5)
- Töne: Tabellen `WAIT`, `FAR` und `TAKES` in `sfx.gd`

## Messwerte (Testläufe ohne Bild, Schwierigkeit Normal)
- Sparsamer Spiel-Roboter: Einnahmen 10.000 am ersten Tag, 15.000 bis 25.000 ab Tag 4. Unterhalt und Löhne 500 bis 10.000. Übrig bleiben rund 10.000 am Tag zum Bauen.
- Herkunft ungefähr: Eintritt ein Drittel, Bahnen ein Drittel, Rest Buden, Hotels, Belohnungen
- Eintritt beim 1- bis 1,3-Fachen des Vorschlags bringt am meisten, beim 2,5-Fachen kommt niemand mehr
- Ein Ton ist höchstens 25 m weit zu hören (Insel: 80 m), nur Horn und Feuerwerk tragen weiter

## Prüfen und veröffentlichen
- Tests: `godot --headless --path . res://tests/shot.tscn -- demo <name>`, zum Beispiel `story 20`, `tarif 1`, `preis 1.3`, `toene`, `kasse`, `buch`, `till`, `pruef`, `alt`, `fuehrung`, `welten`, `shows`, `star`, `forschung`, `familien`, `verlaufen`, `jahr`, `suchen`, `klein` (Handygrößen)
- Export: `godot --headless --export-release Web docs/index.html`, danach `python3 tools/artifact.py build/web`
- Online über GitHub Pages aus `main`, Ordner `docs/`

## Nie geprüft
Echte Handys und Tablets, Bildrate auf fremden Geräten, Töne mit dem Ohr (nur gemessen: Lautstärke, Tonhöhe, Abstände).

## Ideen, noch nicht gebaut
Parkwettbewerb gegen andere Parks, eigene Parade zusammenstellen, Haustier als Begleiter, mehrere Spielstände.
