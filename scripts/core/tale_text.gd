class_name TaleText
extends RefCounted
## Alle Szenen der Geschichte. Eine Zeile ist [wer, Text, Zusätze]. Zusätze:
##   m  Laune 0 traurig, 1 ruhig, 2 fröhlich      p  Haltung (crowd.gdshader): 3 Arme hoch, 4 jubelt, 8 tanzt, 9 winkt, 10 reicht hin, 13 verbeugt sich, 15 weint
##   cam  "lamp" Laterne auf dem Hügel, "photo" altes Foto, "map" vier Inseln, "letter" Brief, "all" alle zusammen
##   do   was dabei passiert, siehe TaleUi._do()   opts  Antworten für das Kind: [Text, Antwort darauf], pick  Name, unter dem die Wahl gemerkt wird
##   in   Figur kommt dazu     out  Figur geht      show  Ding, das vor den Figuren schwebt
## {1} und {2} im Text werden durch das ersetzt, was das Kind in den Brief geschrieben hat.

const LETTER := [["Ich vermisse dein Lachen.", "Weißt du noch, unser erstes Karussell?", "Dein Medaillon ist wieder da."],
	["Komm doch mal vorbei!", "Wollen wir uns wieder vertragen?", "Es gibt auch Kuchen."]]

const CAST := {
	"h1": ["trudel", "du"], "h2": ["gerti", "du"], "h3": ["trudel", "du", "theo"], "h4": ["trudel", "du", "theo"], "h5": ["uhu", "du", "theo"], "h6": ["uhu", "du", "trudel"],
	"h7": ["gerti", "du", "theo"], "h8": ["gerti", "du", "theo"], "h9": ["trudel", "du"], "h10": ["gerti"], "h11": ["gerti", "du", "trudel"], "h12": ["trudel", "du", "gerti", "theo", "uhu"],
	"d1": ["fennek", "du"], "d2": ["fennek", "du"], "d3": ["fennek", "du", "theo"],
	"s1": ["pinguin", "du"], "s2": ["pinguin", "du"], "s3": ["pinguin", "du", "theo"],
	"j1": ["faultier", "du"], "j2": ["faultier", "du"], "j3": ["faultier", "du", "theo"],
	"c1": ["schaf", "du"], "c2": ["schaf", "du"], "c3": ["schaf", "du", "theo"],
	"u1": ["krake", "du"], "u2": ["krake", "du"], "u3": ["krake", "du", "theo"], "r1": ["rexi", "du"], "r2": ["rexi", "du"], "r3": ["rexi", "du", "theo"],
	"g1": ["geist", "du"], "g2": ["geist", "du"], "g3": ["geist", "du", "theo"],
	"x1": ["wicht", "du"], "x2": ["wicht", "du"], "x3": ["wicht", "du", "theo"],
}

const S := {
	"h1": [
		["trudel", "Da bist du ja! Willkommen auf der Kunterinsel!", {"p": 9, "m": 2}],
		["trudel", "Als ich so klein war wie du, stand hier der lustigste Park der Welt.", {"m": 2}],
		["trudel", "Und dort oben auf dem Hügel brannte die Lachlaterne. Wer sie sah, musste einfach lachen!", {"cam": "lamp"}],
		["trudel", "Aber eines Nachts ging sie aus. Danach kam niemand mehr. Und ich bin auch gegangen.", {"cam": "lamp", "m": 0}],
		["trudel", "Heute schenke ich dir die ganze Insel. Baust du den Park wieder auf?", {"m": 1, "p": 10, "opts": [["Na klar!", "Ich wusste es! Du hast das Lachen im Bauch."], ["Ganz alleine?", "Aber nein. Du bekommst Hilfe!"]]}],
		["theo", "Huhu! Ich bin Theo! Ich wohne hier schon gaaanz lange. Ich helfe dir!", {"in": "theo", "p": 4, "m": 2}],
		["trudel", "Nanu? Du kommst mir bekannt vor, kleiner Kerl.", {"m": 1}],
		["theo", "Ich? Äh, nö! Los, wir bauen eine Bahn!", {"p": 4, "m": 2}],
	],
	"h1_old": [
		["trudel", "Huhu! Ich bin deine Tante Trudel. Dein Park ist ja wunderschön geworden!", {"p": 9, "m": 2}],
		["trudel", "Als ich so klein war wie du, stand hier schon einmal ein Park. Der lustigste der Welt!", {"m": 2}],
		["trudel", "Und dort oben auf dem Hügel brannte die Lachlaterne. Wer sie sah, musste einfach lachen!", {"cam": "lamp"}],
		["trudel", "Aber eines Nachts ging sie aus. Danach kam niemand mehr. Und ich bin auch gegangen.", {"cam": "lamp", "m": 0}],
		["trudel", "Hilfst du mir, sie wieder anzuzünden?", {"m": 1, "p": 10, "opts": [["Na klar!", "Ich wusste es! Du hast das Lachen im Bauch."], ["Wie geht das?", "Das weiß ich nicht. Aber zusammen finden wir es heraus!"]]}],
		["theo", "Ich helfe auch! Ich wohne hier ja schon gaaanz lange.", {"in": "theo", "p": 4, "m": 2}],
		["trudel", "Nanu? Du kommst mir bekannt vor, kleiner Kerl.", {"m": 1}],
		["theo", "Ich? Äh, nö! Schnell, weiterbauen!", {"p": 4, "m": 2}],
	],
	"h2": [
		["gerti", "Ach, wie niedlich. Hier baut jemand einen Park.", {"m": 1}],
		["gerti", "Ich bin Gräfin Glitzer. Mir gehört Glitzerland, der beste Park von allen!", {"p": 4, "m": 2}],
		["gerti", "Bei mir ist alles aus Gold. Sogar die Klobürsten.", {"m": 2, "opts": [["Lachen deine Gäste auch?", "Lachen? Pah! Bei mir wird gestaunt, nicht gelacht."], ["Willst du mitbauen?", "Ich? Mit den Händen? Ich habe Handschuhe an!"]]}],
		["gerti", "Und die alte Laterne da oben? Die geht nie wieder an. Glaub mir.", {"cam": "lamp", "m": 0}],
		["theo", "Komisch. Woher kennt sie denn die Laterne?", {"in": "theo", "out": "gerti", "m": 1}],
	],
	"h3": [
		["theo", "Guck mal, was im Gebüsch lag! Ein Stück von einem alten Foto!", {"show": "find_photo", "p": 4, "m": 2}],
		["trudel", "Oh! Das kenne ich doch. Das habe ich vor langer, langer Zeit verloren.", {"m": 1}],
		["trudel", "Der Wind hat die anderen Schnipsel bestimmt im Park verteilt.", {"m": 0}],
		["trudel", "Hilfst du mir suchen? Es fehlen noch vier Stück.", {"m": 1, "p": 10, "opts": [["Ich finde sie alle!", "Du bist ein Schatz!"], ["Wo soll ich suchen?", "Am Wegrand. Lauf herum oder tippe sie einfach an."]]}],
	],
	"h4": [
		["theo", "Alle Schnipsel sind da! Schnell, kleben wir es zusammen!", {"p": 4, "m": 2}],
		["trudel", "Das bin ich! Und das ist Gerti, meine allerbeste Freundin.", {"cam": "photo", "m": 2}],
		["trudel", "Wir haben den alten Park zusammen gebaut. Jeden Tag haben wir gelacht.", {"cam": "photo", "m": 2}],
		["trudel", "Dann ging die Laterne aus. Ich dachte, Gerti war es. Und Gerti dachte, ich war es.", {"m": 0}],
		["trudel", "Wir haben furchtbar gestritten. Und dann ist sie einfach gegangen.", {"p": 15, "m": 0, "opts": [["Vermisst du sie?", "Jeden einzelnen Tag."], ["Tröstend umarmen", "Danke. Das tut gut."]]}],
		["theo", "Das war bestimmt nicht … ich meine … ach, nichts.", {"m": 0}],
	],
	"h5": [
		["uhu", "Uhu, uhu! Ich habe die Laterne untersucht. Mit der Lupe und mit dem Schnabel.", {"m": 2}],
		["uhu", "Sie ist gar nicht kaputt! Nur ihr Licht ist weg. Da oben fehlen vier Splitter.", {"cam": "lamp"}],
		["uhu", "Und überall im Park liegt glitzernder Sternenstaub. Das ist eine Spur!", {"show": "find_dust", "p": 10, "m": 2}],
		["theo", "Was, eine Spur? Ach, die ist sicher ganz unwichtig!", {"m": 0}],
		["uhu", "Bring mir fünf Häufchen davon, dann rechne ich alles aus.", {"m": 1, "opts": [["Bin schon unterwegs!", "Vorzüglich! Ich spitze solange den Bleistift."], ["Beißt der Staub?", "Uhuhu! Nein. Er kitzelt höchstens."]]}],
	],
	"h6": [
		["uhu", "Hochinteressant! Der Staub zeigt aufs Meer hinaus.", {"m": 2}],
		["uhu", "Das Licht ist in vier Splitter zersprungen. Sie sind auf vier Inseln gelandet!", {"cam": "map"}],
		["uhu", "Gelb auf der Sandkorn-Insel, Blau auf der Frostnasen-Insel, Grün auf der Lianen-Insel und Rosa ganz oben in den Wolken.", {"cam": "map"}],
		["trudel", "So weit weg! Schaffst du das denn?", {"m": 1, "opts": [["Ich hole alle vier!", "Dann packe ich dir ein Butterbrot ein."], ["Erst baue ich hier weiter", "Klug! Ein starker Park bezahlt die Reise."]]}],
		["uhu", "Mit genug Sternen bringt dich die Fähre hin. Schau auf die Weltkarte im Menü!", {"m": 2}],
	],
	"h7": [
		["gerti", "Man erzählt sich, du suchst die Lichtsplitter. Wie albern!", {"m": 1}],
		["gerti", "Hier lacht doch sowieso keiner mehr. Das weiß ich genau.", {"m": 0, "opts": [["Doch, ganz viele!", "So? Das will ich sehen!"], ["Warum bist du traurig?", "Traurig? Ich? Mir ist nur etwas Glitzer ins Auge geflogen."]]}],
		["gerti", "Wetten? 90 Gäste auf einmal, und drei von vieren sollen gute Laune haben. Das schaffst du nie!", {"p": 4, "m": 2}],
		["theo", "Die Wette gilt! Oder?", {"p": 4, "m": 2}],
	],
	"h8": [
		["gerti", "Neunzig Gäste. Und sie … sie lachen ja wirklich.", {"m": 1}],
		["gerti", "So hat es früher auch geklungen. Damals.", {"m": 0}],
		["gerti", "Ähem! Gewonnen ist gewonnen. Hier, dein Preis. Ich muss los!", {"p": 10, "m": 1, "do": "coins"}],
		["theo", "Warte! Du hast etwas verloren!", {"out": "gerti", "show": "locket", "p": 4, "m": 1}],
		["theo", "Ein Medaillon. Und innen drin ist ein Bild. Von unserer Laterne!", {"show": "locket", "m": 1, "opts": [["Das zeigen wir Trudel!", "Gute Idee. Aber vorsichtig tragen!"], ["Ist die Gräfin vielleicht …", "Psst! Ich glaube auch."]]}],
	],
	"h9": [
		["trudel", "Dieses Medaillon! Das habe ich Gerti geschenkt. Zum Geburtstag.", {"show": "locket", "m": 1}],
		["trudel", "Dann ist Gräfin Glitzer meine Gerti! Und sie hat es all die Jahre getragen.", {"p": 15, "m": 0}],
		["trudel", "Ich schreibe ihr einen Brief. Aber mir fehlen die Worte. Hilfst du mir?", {"m": 1}],
		["trudel", "Liebe Gerti! Was soll ich als Erstes schreiben?", {"cam": "letter", "pick": "b1", "opts": [[LETTER[0][0], ""], [LETTER[0][1], ""], [LETTER[0][2], ""]]}],
		["trudel", "Und wie höre ich auf?", {"cam": "letter", "pick": "b2", "opts": [[LETTER[1][0], ""], [LETTER[1][1], ""], [LETTER[1][2], ""]]}],
		["trudel", "Wunderschön. Danke! Ich bringe ihn gleich zur Post.", {"show": "letter", "p": 4, "m": 2}],
	],
	"h10": [
		["gerti", "Ein Brief? Für mich? Das ist doch Trudels Schrift …", {"show": "letter", "m": 1}],
		["gerti", "„Liebe Gerti! {1} {2} Deine Trudel.“", {"cam": "letter", "m": 1}],
		["gerti", "Ach, Trudel …", {"p": 15, "m": 0}],
		["theo", "Sie weint ja. Und ich bin schuld. Ich muss es ihnen endlich sagen!", {"in": "theo", "m": 0}],
	],
	"h11": [
		["gerti", "Trudel.", {"m": 1}],
		["trudel", "Gerti! Du bist gekommen!", {"p": 9, "m": 2}],
		["gerti", "Dein Brief war schön. Aber du hast damals die Laterne kaputt gemacht!", {"m": 0}],
		["trudel", "Ich? Nein, du warst das doch!", {"m": 0}],
		["theo", "HALT! Hört auf zu streiten! Ich war es!", {"in": "theo", "p": 4, "m": 0}],
		["theo", "Ich bin der kleine Laternenfuchs. Ich habe da oben gewohnt und das Lachen leuchten lassen.", {"cam": "lamp", "m": 0}],
		["theo", "Aber dann habt ihr euch jeden Tag gestritten. Davon wurde ich so traurig, dass das Licht zersprungen ist.", {"p": 15, "m": 0}],
		["trudel", "Ach, Theo. Das wollten wir nicht!", {"m": 0, "p": 10}],
		["gerti", "Dann war es keine von uns. Und irgendwie wir beide.", {"m": 0, "opts": [["Vertragt ihr euch wieder?", "Ja. Wir waren zwei sture Ziegen."], ["Theo umarmen", "Seht nur, wie er strahlt!"]]}],
		["gerti", "Es tut mir leid, Trudel. Du hast mir so gefehlt.", {"m": 1}],
		["trudel", "Du mir auch, Gerti! Und jetzt holen wir das Licht zurück!", {"p": 4, "m": 2, "do": "hug"}],
	],
	"h12": [
		["theo", "Alle vier Splitter sind da! Gelb, Blau, Grün und Rosa!", {"p": 4, "m": 2, "do": "shards"}],
		["uhu", "Neugier, Mut, Geduld und Freundschaft. Daraus ist das Lachen gemacht. Wissenschaftlich bewiesen!", {"m": 2}],
		["gerti", "Und wer setzt sie ein?", {"m": 2}],
		["trudel", "Na, wer wohl? Du! Ohne dich stünden wir noch immer im Dunkeln.", {"m": 2, "p": 10, "opts": [["Eins, zwei, drei …", "Los geht's!"], ["Alle zusammen!", "Eins, zwei, drei!"]]}],
		["theo", "Sie wacht auf! Sie lacht! Hört ihr das?", {"cam": "lamp", "do": "light"}],
		["gerti", "So hell war sie noch nie.", {"cam": "lamp"}],
		["trudel", "Weil noch nie so viele Freunde geholfen haben.", {"p": 8, "m": 2, "do": "party"}],
		["theo", "Und ich darf wieder Laternenfuchs sein! Aber meistens bleibe ich bei dir. Versprochen!", {"p": 8, "m": 2}],
		["all", "Danke, bester Parkchef der Welt!", {"cam": "all", "p": 4, "m": 2, "do": "party"}],
	],
	"d1": [
		["fennek", "Hallo! Wer bist du? Woher kommst du? Und warum hast du keine großen Ohren?", {"p": 9, "m": 2}],
		["fennek", "Ich bin Fridolin! Ich will immer alles ganz genau wissen.", {"m": 2, "opts": [["Ich suche einen Lichtsplitter", "Einen Splitter? Warum? Wieso? Wie groß?"], ["Wie viel hörst du damit?", "Alles! Gerade hat eine Ameise geniest."]]}],
		["fennek", "Neulich hat es nachts gelb geblitzt, mitten in der Wüste! Aber wo?", {"m": 1}],
		["fennek", "Weißt du was? Bau hier erst mal deinen Park. Ich spitze solange die Ohren.", {"m": 2}],
	],
	"d2": [
		["fennek", "Ich hab's! In einem alten Krug summt etwas. Hörst du das auch?", {"show": "find_jar", "m": 2}],
		["fennek", "Der Sandsturm hat fünf Krüge in deinen Park geweht. In einem steckt der Splitter!", {"m": 2, "p": 4}],
		["fennek", "In welchem wohl? Das finden wir nur heraus, wenn wir in alle hineingucken!", {"m": 2, "opts": [["Ich gucke überall!", "Neugierig! Genau wie ich!"], ["Was ist in den anderen?", "Gute Frage! Bestimmt Sand. Oder Kekse."]]}],
	],
	"d3": [
		["fennek", "Leer, leer, Kekse, leer … und da! Es leuchtet!", {"p": 4, "m": 2}],
		["fennek", "Er ist gelb wie die Sonne! Er kitzelt, wenn man ihn etwas fragt.", {"show": "shard0", "m": 2}],
		["theo", "Das ist der Splitter der Neugier! Den habe ich so vermisst!", {"m": 2, "p": 4}],
		["fennek", "Nimm ihn mit. Aber erzählst du mir, wie die Geschichte ausgeht?", {"show": "shard0", "m": 1, "opts": [["Versprochen!", "Juhu! Und wann? Und wie lange dauert das?"], ["Komm uns besuchen!", "Darf ich? Wirklich? Wann denn?"]]}],
	],
	"s1": [
		["pinguin", "Oh. Hallo. Bist du … laut?", {"m": 0}],
		["pinguin", "Ich bin Pia. Alle Pinguine hier rutschen den großen Eisberg hinunter. Nur ich nicht.", {"m": 0, "opts": [["Hast du Angst?", "Ein bisschen. Eigentlich ziemlich viel."], ["Ich hatte auch schon mal Angst", "Echt? Du auch? Das hilft mir."]]}],
		["pinguin", "In der Eishöhle leuchtet etwas Blaues. Aber da ist es so dunkel.", {"m": 1}],
		["pinguin", "Baust du hier erst mal weiter? Dann überlege ich, ob ich mich traue.", {"m": 1}],
	],
	"s2": [
		["pinguin", "Ich habe überlegt. Ich gehe in die Höhle. Aber nicht mit kalten Flossen!", {"m": 1}],
		["pinguin", "Der Wind hat meine Glückshandschuhe weggepustet. Fünf Stück, falls einer verloren geht.", {"show": "find_mitten", "m": 0}],
		["pinguin", "Mit denen bin ich mutig. Hilfst du mir suchen?", {"m": 1, "opts": [["Ich finde sie!", "Danke! Ich übe solange tief Luft holen."], ["Du bist auch so mutig!", "Meinst du? Sicherheitshalber lieber mit Handschuhen."]]}],
	],
	"s3": [
		["pinguin", "Ich war drin! Ganz alleine! Und weißt du was? Die Handschuhe lagen noch draußen!", {"p": 4, "m": 2}],
		["pinguin", "Ich war mutig, ohne es zu merken. Schau, was ich gefunden habe!", {"show": "shard1", "m": 2}],
		["theo", "Der blaue Splitter! Der Mut!", {"m": 2, "p": 4}],
		["pinguin", "Mutig sein heißt gar nicht, keine Angst zu haben. Man geht einfach trotzdem.", {"m": 2, "opts": [["Das merke ich mir!", "Ich mir auch!"], ["Jetzt der Eisberg?", "Morgen. Vielleicht. Bestimmt!"]]}],
	],
	"j1": [
		["faultier", "Haaaaallo.", {"p": 9, "m": 1}],
		["faultier", "Ich … bin … Fiete. Warte. Ich war noch nicht fertig. Fiete … Faultier.", {"m": 1, "opts": [["Freut mich, Fiete!", "Mich … auch. Gleich."], ["Ich habe es eilig!", "Eilig? Was … ist das?"]]}],
		["faultier", "Du suchst … das grüne Leuchten? Ich weiß, wo es ist.", {"m": 2}],
		["faultier", "Ich sage es dir. Nachher. Bau … ruhig … erst mal.", {"m": 1}],
	],
	"j2": [
		["faultier", "So. Nachher … ist jetzt.", {"m": 2}],
		["faultier", "Das Leuchten steckt in einer Kokosnuss. Die ist mir … runtergefallen. Vor drei Wochen.", {"show": "find_coco", "m": 1}],
		["faultier", "Fünf Stück sind weggerollt. Ich wollte schon hinterher. Aber dann war Mittagsschlaf.", {"m": 1, "opts": [["Ruh dich aus, ich mach das!", "Das … ist … lieb."], ["Komm doch mit!", "Gern. Ich bin … nächste Woche da."]]}],
	],
	"j3": [
		["faultier", "Oh. Du hast sie … alle. Und ich bin gerade erst aufgestanden.", {"m": 2}],
		["faultier", "Jetzt nicht hauen. Nicht schütteln. Nur … warten.", {"m": 1}],
		["faultier", "Siehst du? Knack. Ganz von alleine.", {"show": "shard2", "p": 4, "m": 2}],
		["theo", "Der grüne Splitter! Die Geduld! Darauf hätte ich nie warten können!", {"m": 2, "p": 4}],
		["faultier", "Manche Sachen … gehen nur … langsam auf. Freunde auch.", {"m": 2, "opts": [["Danke, Fiete!", "Bitte … schön. In fünf Minuten winke ich."], ["Gute Nacht, Fiete!", "Endlich … versteht mich … jemand."]]}],
	],
	"c1": [
		["schaf", "Mäh! Besuch! Auf meiner Wolke! Wie schön!", {"p": 9, "m": 2}],
		["schaf", "Ich bin Wilma. Früher war hier eine ganze Herde. Jetzt ist es ein bisschen still.", {"m": 0, "opts": [["Dann mache ich es lauter!", "Mähähä! Du bist lustig!"], ["Wo sind die anderen?", "Fortgepustet. Weißt du, Wolken halten nie still."]]}],
		["schaf", "Ein rosa Licht habe ich auch gesehen. Es kommt nur, wenn hier viele Freunde sind.", {"m": 1}],
		["schaf", "Bau doch deinen Park! Musik und Karussells hört man bis hinter den Horizont.", {"m": 2}],
	],
	"c2": [
		["schaf", "Hör mal! Mäh, mäh! Meine Lämmchen haben die Musik gehört!", {"p": 4, "m": 2}],
		["schaf", "Sie sind bei dir im Park gelandet. Aber sie finden nicht zu mir!", {"show": "find_lamb", "m": 1}],
		["schaf", "Fünf kleine Lämmchen. Bringst du sie nach Hause?", {"m": 1, "p": 10, "opts": [["Ich hole sie!", "Du bist ein Goldschaf!"], ["Wie locke ich sie an?", "Einfach hingehen. Sie mögen dich schon."]]}],
	],
	"c3": [
		["schaf", "Alle wieder da! Fünf kleine Mähs! Und ein großes!", {"p": 8, "m": 2, "do": "lambs"}],
		["schaf", "Oh, schau! Das rosa Licht! Es kommt genau zu dir!", {"show": "shard3", "m": 2}],
		["theo", "Der rosa Splitter! Die Freundschaft! Das ist der wichtigste von allen.", {"m": 2, "p": 4}],
		["schaf", "Weißt du, die Freundschaft war nie weg. Sie hat nur gewartet, bis jemand sie sucht.", {"m": 2, "opts": [["Wie bei Trudel und Gerti", "Genau. Grüß die beiden von mir!"], ["Gruppenkuscheln!", "Mähähä! Alle auf einmal!"]]}],
	],
	"r1": [
		["rexi", "Achtung! Jetzt kommt ein ganz gefährliches Brüllen! Miep.", {"m": 1}],
		["rexi", "Oh. Es ist schon wieder nur ein Miep. Ich bin Rumpel. Ich bin ein echter Saurier. Glaube ich.", {"p": 9, "m": 0, "opts": [["Ich hab mich echt erschreckt!", "Wirklich? Auch wenn nicht, sag bitte ja!"], ["Ein Miep ist doch süß!", "Süß? Ich wollte schrecklich sein! Na gut. Schrecklich süß."]]}],
		["rexi", "Meine Mama brüllt so laut, dass die Kokosnüsse vom Baum fallen. Und Papa erst!", {"m": 2}],
		["rexi", "Morgen ist das große Vulkanbrüllen. Da brüllt jeder einmal, und der Vulkan antwortet. Und ich mach Miep.", {"show": "horn", "m": 0}],
		["rexi", "Bau du deinen Park! Ich übe so lange. Miep. Miep! Hm.", {"m": 1}],
	],
	"r2": [
		["rexi", "Ich hab eine Idee! Es gibt Echosteine. Die machen alles lauter, was man hineinruft.", {"show": "find_echo", "m": 2, "p": 4}],
		["rexi", "Der Vulkan hat fünf davon in deinen Park gepustet. Mit denen klappt es bestimmt!", {"m": 2}],
		["rexi", "Und wenn sie lachen? Beim letzten Mal haben alle gelacht.", {"m": 0, "opts": [["Dann lachen wir einfach mit!", "Mitlachen? Das hab ich noch nie probiert."], ["Ich stehe neben dir", "Ganz nah? So nah, dass ich dein Bein festhalten kann?"]]}],
	],
	"r3": [
		["rexi", "Fünf Echosteine! Jetzt steck ich sie alle ins Horn. Eins, zwei … ich trau mich nicht.", {"show": "horn", "p": 4, "m": 1}],
		["theo", "Weißt du was? Ich hab früher auch immer ganz leise gelacht. Bis einer mitgelacht hat!", {"p": 8, "m": 2}],
		["rexi", "Na gut. Ich hol ganz, ganz tief Luft. Und dann … MIEP!", {"do": "roar", "p": 8, "m": 2}],
		["rexi", "Hast du das gehört? Der Vulkan hat Miep gesagt! Er hat noch nie jemandem mit Miep geantwortet!", {"p": 4, "m": 2}],
		["rexi", "Mama sagt, ein Brüllen hat jeder. Aber mein Miep, das hab nur ich.", {"m": 2, "opts": [["Das ist das beste Miep der Welt!", "Miep! Das heißt: Danke!"], ["Bringst du es mir bei?", "Klar! Mund auf, Augen zu, und an Pudding denken."]]}],
	],
	"g1": [
		["geist", "Huhu? Kannst du mich etwa sehen? Sonst schauen alle durch mich hindurch.", {"m": 1}],
		["geist", "Ich bin Hui. Wenn ich mich nicht traue, werde ich ganz durchsichtig. Wie eine Fensterscheibe.", {"p": 9, "m": 0, "opts": [["Ich sehe dich ganz genau!", "Wirklich? Dann werde ich jetzt rot. Geht das bei Gespenstern?"], ["Durchsichtig ist doch praktisch!", "Beim Verstecken schon. Beim Kuchenverteilen gar nicht."]]}],
		["geist", "Heute Abend ist Laternenfest. Da bringen alle eine Laterne mit und singen.", {"m": 1}],
		["geist", "Ich war noch nie dabei. Ich schwebe immer nur hinter dem Baum und singe ganz leise mit.", {"show": "lampion", "m": 0}],
		["geist", "Bau du ruhig deinen Park! Ich schwebe nebenher. Du merkst es gar nicht.", {"m": 1}],
	],
	"g2": [
		["geist", "Ich war mutig! Ich hab eine eigene Laterne gebaut! Die größte von allen!", {"show": "lampion", "p": 4, "m": 2}],
		["geist", "Aber dann hat jemand Hallo gesagt. Da bin ich so erschrocken, dass alle fünf Kerzen davongehüpft sind.", {"m": 0}],
		["geist", "Jetzt sitzen sie irgendwo in deinem Park. Hilfst du mir suchen?", {"show": "find_glim", "m": 0, "opts": [["Klar, gemeinsam!", "Gemeinsam! Oh. Jetzt bin ich schon ein bisschen weniger durchsichtig."], ["Kerzen können hüpfen?", "Hier schon. Gestern hat sogar mein Kissen gekichert."]]}],
	],
	"g3": [
		["geist", "Fünf Kerzen! Du hast sie alle gefunden! Und jetzt … zünden wir sie an?", {"show": "lampion", "p": 4, "m": 1}],
		["theo", "Ich halte deine Hand. Äh, deinen Zipfel. Eins, zwei …", {"p": 8, "m": 2}],
		["geist", "Drei! Huhu, alle zusammen! Ich bin es, Hui!", {"do": "glow", "p": 8, "m": 2}],
		["geist", "Schau mal! Ich bin gar nicht mehr durchsichtig! Und alle winken mir!", {"p": 4, "m": 2}],
		["geist", "Ich dachte, ich muss ganz laut Buh machen, damit mich jemand sieht. Dabei reicht ein kleines Hallo.", {"m": 2, "opts": [["Hallo, Hui!", "Hallo! Hallo! Das sag ich jetzt den ganzen Abend!"], ["Schwebst du wieder neben mir?", "Jeden Tag! Und du merkst es ganz bestimmt."]]}],
	],
	"x1": [
		["wicht", "Achtung, Paket von links! Puh, geschafft. Hallo! Ich bin Knopf, der kleinste Wichtel von allen.", {"p": 9, "m": 2}],
		["wicht", "Ich packe Geschenke ein. Für alle Kinder, für alle Omas und sogar für die Rentiere.", {"p": 4, "m": 2, "opts": [["Bekommst du auch eins?", "Ich? Äh … daran hab ich noch nie gedacht."], ["Was wünschen sich Rentiere?", "Psst! Mützen mit Löchern für das Geweih."]]}],
		["wicht", "Aber schau mal. Dieses hier ist übrig geblieben. Da steht gar kein Name drauf.", {"show": "paket", "m": 0}],
		["wicht", "Bestimmt wartet jemand ganz doll darauf. Und ich weiß nicht, wer!", {"m": 0}],
		["wicht", "Bau du ruhig deinen Park! Ich frage solange alle Rentiere.", {"m": 1}],
	],
	"x2": [
		["wicht", "Ich hab alle gefragt! Die Rentiere, die Nussknacker, sogar den Schneemann. Keiner vermisst ein Geschenk.", {"p": 9, "m": 0}],
		["wicht", "Dann hab ich ganz genau hingeschaut. An dem Schild waren mal Buchstaben! Fünf goldene. Die sind abgefallen.", {"show": "paket", "p": 4, "m": 1}],
		["wicht", "Der Wind hat sie in deinen Park gepustet. Hilfst du mir suchen?", {"show": "find_letter", "m": 1, "opts": [["Na klar, sofort!", "Juhu! Dann wissen wir endlich, wem es gehört."], ["Wie sehen sie denn aus?", "Golden und glitzernd. Ein bisschen wie Plätzchen, aber nicht reinbeißen!"]]}],
	],
	"x3": [
		["wicht", "Fünf Buchstaben! Du hast sie alle gefunden! Schnell, wir legen sie auf das Schild.", {"show": "paket", "p": 4, "m": 2}],
		["theo", "Ich lese mal vor: K, N, O, P und F!", {"do": "letters", "p": 9, "m": 2}],
		["wicht", "K, N, O, P, F. Moment mal. Das … das bin ja ich!", {"p": 8, "m": 1}],
		["theo", "Das Geschenk war die ganze Zeit für dich, Knopf. Von uns allen!", {"p": 4, "m": 2}],
		["wicht", "Für mich? Ich packe immer für alle ein. Und ihr habt an mich gedacht?", {"do": "unwrap", "p": 8, "m": 2}],
		["wicht", "Ein Stern, und alle haben unterschrieben! Der kommt ganz oben auf den Baum.", {"p": 4, "m": 2, "opts": [["Du hast ihn verdient!", "Ich glaube, ich hab da was im Auge. Bestimmt ein bisschen Glitzer."], ["Drück ihn mal ganz fest!", "Mach ich! Und dich gleich mit!"]]}],
	],
	"u1": [
		["krake", "Blubb! Huch! Hast du mich erschreckt. Jetzt ist meine ganze Tinte weg.", {"m": 1}],
		["krake", "Ich bin Olli. Ich habe acht Arme. Damit kann ich acht Sachen auf einmal fallen lassen.", {"p": 9, "m": 2, "opts": [["Ich helfe dir beim Halten!", "Echt? Dann sind es ja zehn Arme!"], ["Kannst du damit jonglieren?", "Klar! Aber nur einmal. Dann muss ich aufräumen."]]}],
		["krake", "Früher hat hier unten jeder gesungen. Der Wal, die Fische, sogar die Steine ein bisschen.", {"m": 1}],
		["krake", "Aber die große Singmuschel ist stumm. Und ohne sie traut sich keiner anzufangen.", {"show": "conch", "m": 0}],
		["krake", "Bau ruhig deinen Park! Bei Musik fällt mir bestimmt wieder ein, warum.", {"m": 2}],
	],
	"u2": [
		["krake", "Mir ist es eingefallen! In der Muschel waren fünf Perlen. Für jeden Ton eine.", {"show": "conch", "m": 2, "p": 4}],
		["krake", "Ich wollte sie nur schnell putzen. Und dann musste ich niesen. Hatschi!", {"m": 0}],
		["krake", "Jetzt liegen sie irgendwo in deinem Park. Ich hab es keinem erzählt. Nur dir.", {"show": "find_pearl", "m": 0, "opts": [["Das kann jedem passieren", "Wirklich? Auch jemandem mit nur zwei Armen?"], ["Wir finden sie zusammen!", "Zusammen! Das Wort kitzelt so schön."]]}],
	],
	"u3": [
		["krake", "Eins, zwei, drei, vier, fünf! Und kein einziges Mal fallen gelassen!", {"p": 4, "m": 2}],
		["krake", "Jetzt ganz leise. Gleich … gleich …", {"show": "conch", "m": 1}],
		["krake", "Sie singt! Hörst du das? Und der Wal singt mit!", {"do": "song", "p": 8, "m": 2}],
		["theo", "La la laaa! Das Lied kenne ich! Das haben früher alle Kinder gesungen!", {"p": 8, "m": 2}],
		["krake", "Weißt du was? Ich wollte immer alles ganz alleine halten. Zu zweit fällt viel weniger herunter.", {"m": 2, "opts": [["Freunde halten zusammen!", "Und ich halte achtmal so fest!"], ["Singst du mir noch was vor?", "Blubb blubb laaa! Oh. Jetzt ist mir was runtergefallen."]]}],
	],
}


static func scene(id: String) -> Array:
	return S["h1_old"] if id == "h1" and Game.mission > 0 else S[id]


static func fill(text: String) -> String:
	var p: Dictionary = Game.tale.get("picks", {})
	return Loc.t(text).replace("{1}", Loc.t(LETTER[0][clampi(int(p.get("b1", 0)), 0, 2)])).replace("{2}", Loc.t(LETTER[1][clampi(int(p.get("b2", 0)), 0, 2)]))
