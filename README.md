# Kunterpark

**Im Browser spielen: https://ercan1987.github.io/kunterpark/**

Ein 3D-Freizeitpark-Aufbauspiel für Kinder, gebaut mit Godot 4.8 (Compatibility-Renderer, läuft im Browser).

Öffnen: `project.godot` in Godot 4.8 laden, F5. Die fertige Browser-Version liegt in `docs/`.

## Was drin ist
- **5 Fahrgeschäfte:** Tierkarussell, Schaukelwal, Törtchenrad (Riesenrad), Hüpffrosch (Fallturm) und die Rasende Raupe, eine Achterbahn mit frei gebauter Strecke, Loopings und Zauberstab.
- **5 Buden**, 10 Deko-Teile, Wege zum Ziehen, 3 Helfer (Putzi, Schraubi, Flausch).
- Besucher mit Hunger, Durst, Klo, Laune und Taschengeld. Antippen zeigt, was sie denken.
- Überall selbst mitfahren oder zu Fuß durch den Park laufen.
- Abenteuer mit 10 Aufgaben und Sternen, Freies Bauen oder fertiger Musterpark.
- Tag und Nacht, eigene Musik, Vorlesen lassen, automatisches Speichern im Browser.

## Steuerung
| Aktion | Maus / Tastatur | Finger |
|---|---|---|
| Karte schieben | linke Taste ziehen, WASD, Pfeile | ein Finger |
| Drehen und kippen | rechte Taste ziehen, Q / E | zwei Finger drehen |
| Zoom | Mausrad | zwei Finger |
| Gebäude drehen | Rechtsklick oder R | Knopf „Drehen“ |
| Achterbahn-Höhe | Bild auf / ab | Pfeilknöpfe |
| Werkzeug beenden | Esc | Knopf „Fertig“ |

## Aufbau
| Ort | Inhalt |
|---|---|
| `scripts/core/catalog.gd` | Alle Preise und Werte. **Hier wird die Balance eingestellt.** |
| `scripts/core/game.gd` | Spielstand, Aufgaben, Speichern, Vorlesen |
| `scripts/world/park.gd` | Bauraster, Wegfindung, Müll, Schönheit |
| `scripts/world/world.gd` | Insel, Himmel, Tageszeit, Fähre |
| `scripts/rides/ride.gd` | Grundlage aller Fahrgeschäfte (Schlange, Einsteigen, Pannen) |
| `scripts/rides/coaster_track.gd` | Streckenberechnung, Tempo, Schräglage, Looping, Zauberstab |
| `scripts/people/` | Besucher und Helfer |
| `scripts/build/build_tools.gd` | Bauen mit Maus und Finger |
| `scripts/ui/` | Oberfläche |
| `scripts/gfx/models.gd` | Alle 3D-Modelle als Code |
| `tools/` | Modelle backen, Menübilder, Musik und Geräusche erzeugen |
| `tests/` | Automatische Testläufe |

### Neues Fahrgeschäft hinzufügen
1. Modell in `models.gd` ergänzen, dann `godot --headless -s tools/bake.gd`.
2. Neue Klasse von `Ride` ableiten: Sitze anlegen, `_run()` für die Bewegung.
3. Eintrag in `catalog.gd`, Klasse in `park.gd` (`place`) und `build_tools.gd` (`_make_ghost`) eintragen.
4. `res://tools/thumbs.tscn` starten, das macht das Menübild.

## Fremde Bestandteile
- Schrift: Fredoka (SIL Open Font License, siehe `assets/fonts/OFL-Fredoka.txt`)
- Symbole der Oberfläche: Fluent Emoji von Microsoft (MIT-Lizenz)
- Modelle, Musik und Geräusche sind eigens für das Spiel erstellt.
