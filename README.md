# Kunterpark

**Im Browser spielen: https://ercan1987.github.io/kunterpark/**

Ein 3D-Freizeitpark-Aufbauspiel für Kinder, gebaut mit Godot 4.8 (Compatibility-Renderer, läuft im Browser).

Öffnen: `project.godot` in Godot 4.8 laden, F5. Die fertige Browser-Version liegt in `docs/`.

## Was drin ist
- **30 Fahrgeschäfte** in fünf Gruppen:
  - *Rundherum:* Tierkarussell, Ballonreise, Schlittenfahrt, Drehtassen, Bienenflug (Höhe selbst steuern), Quallenflieger, Krakenarme, Pinguin-Disco
  - *Hoch hinaus:* Schaukelwal, Törtchenrad, Hüpffrosch, Giraffenturm, Weltraumrad, Schaukelpanda, Riesenpropeller, Vulkan-Wippe
  - *Schienen:* Rasende Raupe (Achterbahn mit freiem Streckenbau, Loopings und Zauberstab), Käsemaus, Bummelbahn, Himmelsräder, Spukvilla
  - *Wasser:* Biberbahn, Strudel-Rafting, Piratenspritzer (selbst spritzen)
  - *Quatsch:* Riesenrutsche, Krabbenscooter (selbst lenken), Rollpizza, Waschtrommel, Verrückter Bus, Lachhaus
- **22 Buden** (Essen, Trinken, Andenken, Service) und **4 Spielbuden**, dazu 20 Deko-Teile. Alles lässt sich zu **Super** (Chrom, Lauflichter) und **Mega** (Gold, Lichttürme) umbauen.
- **Ruhige Fahrten:** Alle Bahnen fahren gemütlich, jede Stufe ist nur ein wenig flotter. Die Mitfahr-Kamera hält den Horizont immer gerade. Der Umbau kostet das 2,5-Fache und dann das 6-Fache des Kaufpreises.
- **Man sieht, was passiert:** Gäste stehen an der Theke an, zahlen, beißen ab, gehen durch die Klotür, werfen Müll ins Müllmonster, sitzen auf Bänken und fotografieren. Müll, Kotzflecken und Pfützen liegen sichtbar auf den Wegen, Putzi schrubbt sie weg. Kaputte und geschlossene Gebäude bekommen Absperrband, Schranke und Schild, Schraubi repariert mit Leiter und Funken.
- **Kasse am Tor:** Besucher stehen bei Kessy Känguru an, bezahlen und gehen durchs Drehkreuz. Vier Karten (Eintritt, Abendkarte, Familienkarte, Alles-drin-Band) mit eigenen Preisen. Ist es zu teuer, drehen die Leute um, und das spricht sich herum. Ausbau zur zweiten Kasse und Schnellkasse. **Selbst kassieren** mit Kassentasten, Schublade und Wechselgeld.
- **Parkbuch** (Knopf mit der Kurve oder Taste B): Heute, Kasse, Geld, Hitliste und Stimmung, dazu ein Rat von Bommel.
- **Töne am Ort:** Lachen, Jubel, Husten oder Hämmern hört man nur in der Nähe, links oder rechts, in wechselnden Fassungen und mit Pausen. Musik spielt ab und zu ein Lied, dazwischen ist Ruhe.
- **Hotels:** Zeltplatz, Pilzpension und Schlosshotel. Wer müde ist, übernachtet und bleibt länger.
- **Anreise:** Fähre, Traumschiff, Inselbus über eine Brücke, Schwebebahn und Luftschiff.
- **Insel vergrößern:** drei Stufen von 40 x 40 auf 72 x 72 Felder, für 60.000, 200.000 und 600.000 Münzen.
- **Rucksack:** Gekauftes und Gewonnenes einpacken, essen, aufsetzen, verschenken oder mit nach Hause nehmen. Dort steht es in „Mein Zimmer“.
- **Besuchermodus:** selbst durch den Park laufen, anstellen, mitfahren, einkaufen, essen, aufs Klo, auf Bänke setzen, tanzen, winken, mit Gästen reden, Müll aufheben, reparieren, Fotos machen, an Spielbuden spielen und Stempel sammeln.
- **Parktage:** Tagesziel, Trend des Tages, Regen und Hitze, Schulklassen, Prüfung durch Frau Penibel, Tagesbericht. Ab Tag 3 steigt die Schwierigkeit jeden Tag (Unterhalt, Ansprüche, Pannen, Geduld, Preise).
- Abenteuer mit 43 Aufgaben in drei Schwierigkeitsstufen, Freies Bauen oder fertiger Musterpark.
- Vorlesen lassen, Lautstärke für Musik und Geräusche getrennt in vier Stufen, automatisches Speichern im Browser.

## Steuerung
| Aktion | Maus / Tastatur | Finger |
|---|---|---|
| Karte schieben | linke Taste ziehen, WASD, Pfeile | ein Finger |
| Drehen und kippen | rechte Taste ziehen, Q / E | zwei Finger drehen |
| Zoom | Mausrad | zwei Finger |
| Gebäude drehen | Rechtsklick oder R | Knopf „Drehen“ |
| Achterbahn-Höhe | Bild auf / ab | Pfeilknöpfe |
| Werkzeug beenden | Esc | Knopf „Fertig“ |
| Parkbuch | B | Knopf oben rechts |
| Besucher: laufen, umschauen | WASD oder Pfeile, Maus ziehen | Steuerkreis, wischen |
| Besucher: Aktionen | E, 2, 3, 4 | Knöpfe rechts |
| Besucher: Rucksack | R | Knopf oben |
| Besucher: hüpfen, winken, tanzen, Foto, Blickwinkel | Leertaste, G, T, F, V | Knöpfe unten |

Was zuletzt gebaut wurde, was geprüft ist und was noch fehlt, steht in [STAND.md](STAND.md).

## Aufbau
| Ort | Inhalt |
|---|---|
| `scripts/core/catalog.gd` | Alle Preise und Werte. **Hier wird die Balance eingestellt.** |
| `scripts/core/game.gd` | Spielstand, Aufgaben, Speichern, Vorlesen |
| `scripts/core/director.gd` | Parktage, Wetter, Ereignisse, Tagesziele und **Schwierigkeitskurve** (`STEP`, `EASY_DAYS`) |
| `scripts/core/sfx.gd` | Töne: Hörweite, Pausen, Fassungen, Lautstärken |
| `scripts/world/desk.gd` | Kasse: Karten, Preise, fairer Eintritt, Schlange |
| `scripts/people/player_guest.gd` | Eigene Figur im Besuchermodus |
| `scripts/gfx/upgrade_kit.gd` | Türme, Lichter und Schilder der Umbauten |
| `scripts/ui/minigame.gd` | Die vier Spielbuden-Spiele |
| `scripts/ui/till_game.gd` | Selbst kassieren |
| `scripts/ui/park_book.gd`, `chart.gd` | Parkbuch und Schaubilder |
| `scripts/world/park.gd` | Bauraster, Wegfindung, Müll, Schönheit |
| `scripts/world/world.gd` | Insel, Himmel, Tageszeit, Fähre, Bus und Schwebebahn |
| `scripts/world/shop.gd`, `hotel.gd`, `airpad.gd` | Buden mit Warteschlange und Klokabinen, Hotels, Luftschiff-Platz |
| `scripts/rides/ride.gd` | Grundlage aller Fahrgeschäfte (Schlange, Einsteigen, Pannen) |
| `scripts/rides/coaster_track.gd` | Streckenberechnung, Tempo, Schräglage, Looping, Zauberstab |
| `scripts/people/` | Besucher und Helfer |
| `scripts/build/build_tools.gd` | Bauen mit Maus und Finger |
| `scripts/ui/` | Oberfläche |
| `scripts/gfx/models.gd`, `models_more.gd`, `models_rides.gd`, `models_life.gd`, `models_desk.gd` | Alle 3D-Modelle als Code |
| `tools/` | Modelle backen, Menübilder, `sounds.py` baut Geräusche und Musik aus den Aufnahmen |
| `tests/` | Automatische Testläufe |

### Neues Fahrgeschäft hinzufügen
1. Modell in `models_rides.gd` ergänzen, dann `godot --headless -s tools/bake.gd`.
2. Neue Klasse von `Ride` ableiten: Sitze anlegen, `_run()` für die Bewegung. Fährt es auf Schienen oder Wasser, reichen Stützpunkte in `ride_path.gd` und eine Zeile in `path_ride.gd`.
3. Eintrag in `catalog.gd`, Klasse in `park.gd` (`make`) eintragen.
4. `res://tools/thumbs.tscn` starten, das macht das Menübild.

## Fremde Bestandteile
- Schrift: Fredoka (SIL Open Font License, siehe `assets/fonts/OFL-Fredoka.txt`)
- Symbole der Oberfläche: Fluent Emoji von Microsoft (MIT-Lizenz)
- Geräusche: gemeinfreie Aufnahmen (CC0) aus FSD50K, ESC-50 und von Kenney. Jede einzelne steht in [assets/audio/QUELLEN.md](assets/audio/QUELLEN.md).
- Musik: eigene Melodien, gespielt mit Instrumenten aus FluidR3 GM von Frank Wen über midi-js-soundfonts (CC BY 3.0).
- Modelle sind eigens für das Spiel erstellt.
