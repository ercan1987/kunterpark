class_name PalList
extends RefCounted
## Tabelle der Sammelfiguren. Eigene Datei ohne Spielzustand, damit auch tools/bake.gd sie lesen kann.

const CAPS := [["Graue Kapsel", "aab4c8"], ["Blaue Kapsel", "4aa8f0"], ["Goldene Kapsel", "ffc832"]]
## Name, Körper, Bauch, Form (0 rund, 1 lang, 2 breit, 3 Tropfen), oben, Augen, dazu
const L := [
	["Quaki", "ffd84a", "fff3c0", 0, "tuft", 2, "beak"], ["Blubb", "5cc8ee", "d6f4ff", 3, "fin", 2, "tail"], ["Tümpelchen", "7ccf6a", "dcf5c8", 2, "eyes", 2, ""], ["Perlina", "ff9fc4", "ffe6f0", 0, "bow", 2, "shell"], ["Käpt'n Flosse", "3a7bd5", "ffe1a8", 1, "cap", 1, "tail"], ["Goldschnabel", "ffb300", "fff0a0", 0, "crown", 2, "beak"],
	["Dosi", "ff6b6b", "ffd6d0", 1, "lid", 2, ""], ["Scheppi", "9fb0c8", "e8eef8", 1, "antenna", 1, ""], ["Beulchen", "ffb04a", "ffe6bf", 2, "ears", 2, "patch"], ["Klimper", "58c6b0", "d2f4ec", 0, "antenna", 3, "arms"], ["Turmfred", "8a6bd8", "e4d8ff", 1, "horns", 2, "star"], ["Silberblech", "dfe8f8", "ffffff", 1, "crown", 2, "wings"],
	["Kleeblatt", "6fce5a", "e0f8d0", 0, "leaf", 2, ""], ["Würfelix", "ffffff", "ffe0e0", 2, "tuft", 2, "dots"], ["Glücksferkel", "ff9db0", "ffdbe2", 2, "pig", 2, "snout"], ["Marienchen", "e8404a", "ffe0c8", 0, "antenna", 2, "dots"], ["Hufeisel", "8d97b8", "dfe5f4", 1, "ears", 2, "star"], ["Regenbogi", "ff8ad0", "fff6c8", 0, "rainbow", 2, "wings"],
	["Muckis", "ff8a4c", "ffe0c8", 2, "tuft", 2, "arms"], ["Bizepsi", "e05a5a", "ffd4c8", 2, "band", 2, "arms"], ["Hammerhans", "6a8bd8", "dbe5ff", 1, "helmet", 2, "arms"], ["Donnerbert", "5a5f78", "ffe46a", 2, "horns", 2, "star"], ["Felsine", "a59a8c", "e8e0d2", 2, "mohawk", 1, "arms"], ["Superbommel", "ff5d3c", "ffe08a", 0, "crown", 2, "cape"],
	["Trabbel", "c98a55", "ffe8c8", 1, "ears", 2, "tail"], ["Höckerle", "e0b070", "fff0d0", 2, "humps", 2, ""], ["Zischel", "58c06a", "e0f5c0", 2, "tuft", 2, "shell"], ["Watschel", "3c4258", "ffffff", 1, "tuft", 2, "beak"], ["Galoppina", "f4f0ff", "ffd8f0", 1, "mohawk", 2, "star"], ["Einhornella", "ffffff", "ffd0f0", 1, "unicorn", 2, "wings"],
	["Ringo", "ff7f50", "ffe4d0", 0, "ring", 2, ""], ["Kringel", "d89a5a", "ffe8c0", 2, "sprinkles", 2, ""], ["Schlaufi", "78c8a0", "e0f8ea", 3, "bow", 2, "tail"], ["Saturnia", "b090f0", "ece0ff", 0, "orbit", 2, "star"], ["Wirbelwind", "6ad0f0", "e8fbff", 3, "mohawk", 1, "wings"], ["Mondhalo", "2f3a78", "ffe9a0", 0, "halo", 2, "star"],
	["Krakelchen", "8a5ad0", "e8d8ff", 0, "hair", 2, ""], ["Klauber", "5a8a5a", "d8ecc8", 2, "ears", 1, "patch"], ["Grinsel", "ff9a3c", "fff0c0", 2, "horns", 2, "teeth"], ["Schleimi", "9ade3a", "e8ffc0", 3, "eyes", 3, ""], ["Nachtschreck", "3a3458", "b8a0ff", 0, "horns", 3, "teeth"], ["Krakelkönig", "7a2fd0", "ffd86a", 2, "crown", 3, "cape"],
	["Fünkchen", "ffe04a", "fffad0", 0, "star", 2, ""], ["Kometi", "ff8a5c", "ffe8c0", 3, "flame", 2, "tail"], ["Mondkrater", "c8ccdc", "eef0f8", 0, "tuft", 1, "dots"], ["Ufolino", "6ae0b0", "d8fff0", 2, "antenna", 3, "orbit"], ["Galaxia", "4a3ab8", "ff9af0", 0, "halo", 2, "dots"], ["Sonnenkönig", "ffb000", "fff6b0", 0, "sun", 2, "wings"],
	["Regenbogen-Bommel", "ff6ab0", "fff6c8", 0, "rainbow", 2, "cape"], ["Ur-Bommel", "f0a020", "fff0c8", 0, "sun", 2, "arms"],
]


## Häufig, häufig, selten, selten, super selten, ultra selten. Die letzten zwei sind geheim.
static func rarity(i: int) -> int:
	return 4 if i >= 48 else [0, 0, 1, 1, 2, 3][i % 6]
