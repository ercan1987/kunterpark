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
10. Download fast halbiert (rund 24 MB), Grafik passt sich dem Gerät an; kurze Einführungen für neue Funktionen; Aufregungen mit Entscheidungen (Stromausfall, Sturm, Rohrbruch, Möwen, Streik, Werbeballon), Kosten wachsen mit dem Park. `scripts/build/` war bis hierher versehentlich von `.gitignore` ausgeschlossen und ist jetzt im Repo.
11. Eigenständiger als das Vorbild: drei eigene Welten (Riesen-Kinderzimmer, Ameisengarten, Unterwasserstadt) kommen zuerst, die vier bekannten später (ab 16 Sternen). Freunde treffen im Internet: Treffpunkt, eigener Park mit vier Bildern als Schlüssel, gemeinsame Sternensuche, Geschenke live oder als Link. Vorschlag „lebendige Bahnen und Nacht“ wollte der Auftraggeber **nicht**.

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
- Aufregungen: `Trouble.LIST` (Texte, Auswege, Preise in Einheiten), `_fits()` (wann passend), Häufigkeit in `Director` (`plan`, Art `trouble`); Fenster in `TroubleUi`
- Kostenkurve: `Director.hardness()`, Obergrenze als Anteil der Einnahmen in `EAT` (leicht 42 %, normal 60 %, schwer 72 %)
- Grafikstufen: `Look` (0 bis 3, misst die Bildrate); Schatten und Helligkeit in `World.plain`
- Kurze Einführungen: `Lessons.due()` (wann) und `steps()` (was); gemerkt je Gerät in `Look.learned`
- Download: `tools/pack.py` packt `docs/index.pck.z` und `index.wasm.z`, `web/shell.html` entpackt; braucht `pip install numpy deflate`
- Eigene Welten: Modelle in `ModelsWorlds`, Bewohner (Eisenbahn, Ameisen, Fische) in `Themes.LIFE`, Boden über die zweite Karte `zones2` in `ground.gdshader`
- Treffen: `Net` (Autoload, Realtime-Protokoll von Supabase, Projekt „games“), `Meet` (Regeln), `Buddy` (fremde Figur), `MeetUi` (Fenster). Es gehen nur Zahlen, Gesten und Park-Codes über die Leitung, alles Ankommende wird geprüft. Kein Chat, keine freien Texte
- Treffpunkt: `Platz.CODE`, gebaut mit `free platzbau`; danach `Platz.VERSION` erhöhen. Höchstens `Net.MOST` Leute je Raum, je voller, desto seltener wird gesendet (freie Stufe: 100 Nachrichten je Sekunde für alle Spiele zusammen)
- Geschenke: `Gifts` (Kiste auf dem Gerät, Prüfung, Link `#g=`). Briefkasten auf dem Server für Freunde, die gerade nicht spielen: seit 25.12.2026 im Supabase-Projekt „games“, Bereich `kunterpark` (SQL in `backend/kunterpark_online.sql`), im Spiel `Net.fetch()` und `Net.post()`. Die Adresse des Kastens steht als `m` im Park-Code, aber nur mit Erlaubnis der Eltern; das Geheimnis bleibt auf dem Gerät. Höchstens 20 Geschenke je Kasten, 3 je Besuch, nach 90 Tagen gelöscht
- Töne: Tabellen `WAIT`, `FAR` und `TAKES` in `sfx.gd`

## Messwerte (Testläufe ohne Bild, Schwierigkeit Normal)
- Seit Runde 10, Roboter, Tag 8 bis 14: Kosten 7.000 bis 11.000 bei 17.000 bis 24.000 Einnahmen, Laune sinkt von 83 auf 72 %. Leicht: Kosten ein Viertel bis ein Drittel, Laune um 87 %. Schwer mit lauter schlechten Entscheidungen: Kosten gut die Hälfte, Laune 63 % an Tag 13, aber nie pleite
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
- Neu in Runde 10: `aufregung` (jeder Ausweg), `aufbild`, `aufklein` (Bilder), `lehreplatz`, `last` (Zeichenlast je Grafikstufe); `lehre <track|works|outside|crew|school|bench>` nur mit Bild (xvfb) und im Modus `free`, nicht `demo`. `story 15` mit den Umgebungswerten `DIFF=easy|normal|hard` und `WAHL=0|1|2`
- Neu in Runde 11: `eigene` (Bilder der Welten), `treffklein` (alle Fenster), `briefkasten` (mit Testserver). Treffen zu zweit ohne Internet: `node tools/treffen_server.js 8791`, dann zwei Spiele mit `demo wirt` und `menu kommt` (oder zweimal `menu platz`) und `--relay=ws://127.0.0.1:8791/`, je mit eigenem `HOME`
- Export: `tools/build.sh` baut `docs/` und `build/web` (Artefakt, 3 Datendateien)
- Online über GitHub Pages aus `main`, Ordner `docs/`

## Neuer Look, Probe-Ecke (25.12.2026, Zweig `neuer-look`, NICHT online)
Wartet auf die Freigabe des Stils. Einschalten: Umgebungsvariable `FILM=1` (`Look.film`), ohne sie bleibt alles beim alten Look.
- `scripts/gfx/models_film.gd`: neue Modelle, gebacken als `film_*`; `Catalog.mesh()` nimmt sie automatisch. `shaders/meadow.gdshaderinc`, `blade.gdshader`, `scripts/world/meadow.gd`: Gras. Farben zentral in `grade()` in `toy.gdshader`, Licht in `World._film_light()`.
- Umbauten: `UpgradeKit.garden/arch` statt Türme; fertig gewachsen sind nur Karussell und Riesenrad (`film_carousel_spin2/3`, `film_ferris_wheel2/3`).
- Leute: Mimik im `crowd.gdshader` (Stimmung steckt in CUSTOM.x), Ferne ab 18 m mit `film_guest_simple`.
- Bilder: `tests/shot.gd` `ecke` und `leute` (TAG, FILM, STUFE 0–3, NUR). Achtung: ohne STUFE-Setzen fallen Testbilder auf Stufe 0 ohne Schatten.
- Last in der Probe-Ecke: 12 bis 34 % mehr Dreiecke auf „Schön“, gleich viele Zeichenaufrufe. Bildrate auf echten Geräten nicht gemessen.
- Offen nach Freigabe: übrige Bahnen samt Super/Mega, alte Deko, andere Inseln, Jahreszeiten und Nacht im neuen Look prüfen, Kachelbilder neu, Ladegröße (11 MB neue Modelle ungepackt), Schalter fest einschalten.

## Nie geprüft
Echte Handys und Tablets, Bildrate auf fremden Geräten, Töne mit dem Ohr (nur gemessen: Lautstärke, Tonhöhe, Abstände).

## Bewusst weggelassen
Strafen fürs Nichtspielen, Glückskisten, Countdowns, tägliche Pflichtbelohnungen, Chat und Konten.

## Ideen, noch nicht gebaut
Aufgaben für Album, Haustier und Freunde; Gruß an den Besitzer eines besuchten Parks; zweite Sprache.
