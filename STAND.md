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
8. Langzeit-Spielspaß: drei Spielstände mit Sicherung und App-Symbol, vier neue Inseln mit acht Bahnen, Medaillen-Ziele, Besucherwünsche, Parkliga, Stammgäste mit Postkarten, Album mit 20 seltenen Besuchern, eigene Namen, eigene Parade, Haustier, Park per Link zeigen
9. Viel mehr Geräusche, Möbel auf Wegen, Müdigkeit; Helfer mit Namen, Werten, Kursen und Pausenhaus; Umbauten dauern und sperren; Sparschwein-Bank; Gelände vor dem Tor (Straße bis Autobahn, Parkhaus, Bus, Hafen, Hangar, Bahnhof); Bahn-Baukasten mit drei Bahnarten; Oberfläche neu geordnet

## Vorgaben des Auftraggebers
- Für Kinder: bunt, einfach, wenig Text. Vorlage ist Theme Park World.
- Töne natürlich, nie in Dauerschleife, nur in der unmittelbaren Umgebung, aber viele und abwechslungsreiche.
- Oberfläche übersichtlich: unten höchstens fünf große Knöpfe, Seltenes hinter „Mehr“ oder im Menü.
- Umbauten und Inselstufen sollen extrem teuer bleiben.

## Wo man dreht
- Eintritt: `Desk._count_worth()` (was der Park wert ist) und `Desk.tip()` (Bommels Vorschlag)
- Fahrpreise: `Guest.price_for()`; Wahl der Bahn: `Guest._choose()`
- Unterhalt und Schwierigkeit: `Director.bills()`, `STEP`
- Themenwelten: `Themes.GOALS`, `R` und `bonus()`
- Erfindungen: `Research.IDEAS` (Kosten, Text); die Wirkung steht jeweils dort, wo `research.has("…")` abgefragt wird
- Familien: Anteil in `Crowd.spawn_any()`, Größe in `Family.plan()`, Abstand zwischen zwei verlorenen Kindern `_lose_t`
- Jahreszeiten: `Season.LEN` und `Season.T`; Farben in `ground.gdshader` und `toy.gdshader` (`snow`, `autumn`, `spring`)
- Neue Aufgaben mitten in der Liste: Versionsnummer beim Speichern erhöhen und in `Game.apply()` verschieben (jetzt Version 7)
- Inseln: `Isles.T` (Sterne, Preis, Regeln), Aufgaben je Insel in `Isles.MISSIONS`; Post von der alten Insel in `Director._mail()`
- Tagesziele: `Director` (`steps` für Bronze, Silber, Gold); Wünsche: `Wishes.LIST`; Gegner: `League`
- Stammgäste: Häufigkeit in `Regulars.returning()`, Herzen und Texte in `goodbye()`, höchstens 12 je Insel
- Seltene Besucher: `Rares.LIST` und `fits()`, Abstand in `Crowd._rare()`; ein neuer Hut braucht `Crowd.HATS` + 1 und ein Modell `hatN`
- Haustier: `Pet.LEVEL` (Wachsen) und `morning()` (Münzen)
- Park-Codes: `Share`. Der Code enthält nur Wege, Gebäude und Namen; beim Lesen wird alles geprüft. Beginnt mit `K1-`, bei neuem Aufbau die Zahl erhöhen
- Helfer: `Staff` (Tempo, Energie, Kurse `SCHOOL`, Bewerber `applicants()`, Lohn `Helper.wage()`); Pausenhaus: Plätze in `CrewHouse.places()`
- Umbauzeit: `Building.WORKS`; mithelfen: `Building.hurry()`
- Kredit: `Bank.OFFERS` und `DAYS`; Tante Trudel hilft weiterhin, wenn das Konto unter null rutscht (`Director.bail_out()`)
- Vor dem Tor: Tabelle `Outside.T` (Preise, Sterne, Leute je Fahrt), Bauplätze `PLOTS`, Fahrplan `_drive()`, Autos `_new_car()`
- Baukasten: Bahnarten in `Coaster.SKIN`, Tempo und Spaß in `CoasterTrack._speeds()`, Teile in `BuildTools.track_piece()`; neue Bahnart = Eintrag im Katalog mit `style`, Modelle `<style>_station`, Wagen, `<style>_pillar`
- Töne: Tabellen `WAIT`, `FAR` und `TAKES` in `sfx.gd`

## Messwerte (Testläufe ohne Bild, Schwierigkeit Normal)
- Sparsamer Spiel-Roboter: Einnahmen 10.000 am ersten Tag, 15.000 bis 25.000 ab Tag 4. Unterhalt und Löhne 500 bis 10.000. Übrig bleiben rund 10.000 am Tag zum Bauen.
- Herkunft ungefähr: Eintritt ein Drittel, Bahnen ein Drittel, Rest Buden, Hotels, Belohnungen
- Eintritt beim 1- bis 1,3-Fachen des Vorschlags bringt am meisten, beim 2,5-Fachen kommt niemand mehr
- Ein Ton ist höchstens 25 m weit zu hören (Insel: 80 m), nur Horn und Feuerwerk tragen weiter

- Neue Insel, erste Tage: 12.000 bis 17.000 Einnahmen am Tag
- Parkliga: der Roboter steigt in 9 Tagen von Platz 8 auf 5
- Stammgäste: rund 8 Familien nach drei Parktagen in einem großen Park
- Park-Code: 1.500 Zeichen für einen Park mit 99 Gebäuden

## Prüfen und veröffentlichen
- Tests: `godot --headless --path . res://tests/shot.tscn -- demo <name>`, zum Beispiel `story 20`, `tarif 1`, `preis 1.3`, `toene`, `kasse`, `buch`, `till`, `pruef`, `alt`, `fuehrung`, `welten`, `shows`, `star`, `forschung`, `familien`, `verlaufen`, `jahr`, `suchen`, `klein` und `handy2` (Handygrößen), `plaetze`, `karte`, `inselspiel desert 7`, `tagui`, `freunde`, `teilen`, `team`, `vortor`, `nahtor`, `flaeche <vorsilbe>` (alle neuen Tafeln), `baukasten coaster|mono|river`, `ziehen` (Baukasten mit der Maus), `moebel`
- Export: `tools/build.sh` baut `docs/` und `build/web` (Artefakt, 3 Datendateien)
- Online über GitHub Pages aus `main`, Ordner `docs/`

## Nie geprüft
Echte Handys und Tablets, Bildrate auf fremden Geräten, Töne mit dem Ohr (nur gemessen: Lautstärke, Tonhöhe, Abstände).

## Bewusst weggelassen
Strafen fürs Nichtspielen, Glückskisten, Countdowns, tägliche Pflichtbelohnungen, Chat und Konten.

## Ideen, noch nicht gebaut
Aufgaben für Album, Haustier und Freunde; Gruß an den Besitzer eines besuchten Parks; zweite Sprache.
