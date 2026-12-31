class_name CoasterTypes
extends RefCounted
## Je Land drei Achterbahnen aus dem Baukasten, jede nach einem anderen echten Vorbild:
## Holzbahn, Drehwagen, Hängebahn mit Pendeln, Grubenbahn, Reitbahn auf einer Schiene, Flügelbahn, Rodelbahn, Stehbahn, Katapultstart …
## kind: Fahrgefühl. y: Höhe der Schiene im Bahnhof. drop: so weit hängt der Wagen darunter. floor: so tief darf die Strecke höchstens.
## swing: pendelt seitlich, spin: Wagen drehen sich, hop: galoppiert, bob: wiegt sich, launch: Katapultstart, stand: Fahrgäste stehen, flap: Flügel [Ort, Ausschlag].
## roof: [Dach 1, Dach 2, Säulen, Bahnsteig, Kante]

const M := preload("res://scripts/gfx/models.gd")
const PAIR := [[-0.25, 0.42, 0.0], [0.25, 0.42, 0.0]]
const HANG := [[-0.27, -2.32, -0.02], [0.27, -2.32, -0.02]]

static var T := {
	"holzwurm": {"land": "home", "kind": "coaster", "loops": false, "cars": 6, "gap": 1.62, "meter": 8.0, "top": 15.0, "word": "Holzachterbahn", "seats": PAIR, "cam": Vector3(0, 1.9, -0.9),
		"roof": [Color("c8553d"), Color("f2d8a8"), M.WOOD, Color("d9a066"), M.WOOD2],
		"look": {"rib": [[Color("c98f55"), 0.1, 0.0, [[-0.62, -0.10], [-0.30, -0.10]]], [Color("c98f55"), 0.1, 0.0, [[0.30, -0.10], [0.62, -0.10]]]], "rail": [0.38, Color("b5b9c9"), Color("a9703f"), 0.55], "post": [Color("c98f55"), Color("b57a44"), 0.13], "timber": Color("c08650")}},
	"kirsch": {"land": "home", "kind": "coaster", "loops": false, "cars": 4, "gap": 2.7, "meter": 9.0, "top": 12.0, "word": "Drehachterbahn", "seats": [[0, 0.40, 0.46, 0.0], [0.42, 0.40, -0.2, 2.1], [-0.42, 0.40, -0.2, -2.1]], "cam": Vector3(0, 1.5, 0.1), "spin": 1.0,
		"roof": [Color("e23b4e"), Color("fff3e0"), Color("5fae4e"), M.CREAM, Color("e23b4e")], "look": {"rail": [0.34, Color("e23b4e"), Color("7cc24a"), 0.85], "tube": [Color("5fae4e"), 0.14, -0.32], "post": [Color("5fae4e"), Color("7cc24a"), 0.15]}},
	"schwalbe": {"land": "home", "kind": "coaster", "loops": false, "cars": 5, "gap": 2.35, "meter": 11.0, "top": 15.0, "word": "Schwebebahn", "seats": HANG, "cam": Vector3(0, 0.80, 0.42), "y": 3.45, "drop": 2.6, "floor": 4.2, "swing": 1.0, "flap": [Vector3(0.32, -0.58, 0.0), 0.34],
		"roof": [Color("3f6fc0"), Color("dff1ff"), M.WHITE, M.WHITE, Color("3f6fc0")], "look": {"tube": [Color("3f6fc0"), 0.16, 0.0], "rail": [0.2, Color("dfe8f7"), Color("9fc0ea"), 1.1], "post": [M.WHITE, Color("9fc0ea"), 0.17], "arm": true}},
	"lore": {"land": "desert", "kind": "coaster", "loops": false, "cars": 6, "gap": 1.7, "meter": 9.0, "top": 13.0, "word": "Grubenbahn", "seats": PAIR, "cam": Vector3(0, 1.9, -0.9), "smoke": true,
		"roof": [Color("a9703f"), Color("c98f55"), M.WOOD2, Color("d3a061"), M.WOOD2], "look": {"rail": [0.36, Color("a4694a"), Color("7a5234"), 0.5], "post": [Color("9a6a40"), Color("7a5234"), 0.15], "timber": Color("8a5c38")}},
	"renner": {"land": "desert", "kind": "coaster", "loops": false, "cars": 5, "gap": 2.1, "meter": 10.0, "top": 11.0, "word": "Reitbahn", "seats": [[0, 0.98, -0.05]], "cam": Vector3(0, 1.75, -0.7), "hop": 0.13,
		"roof": [Color("2fa8a0"), Color("ffe3a8"), M.GOLD, Color("eec98a"), Color("2fa8a0")], "look": {"tube": [Color("2fa8a0"), 0.17, -0.02], "post": [Color("e0b878"), Color("c99a5c"), 0.18]}},
	"skorpion": {"land": "desert", "kind": "coaster", "loops": true, "cars": 5, "gap": 1.9, "meter": 12.0, "top": 15.0, "word": "Flügelbahn", "seats": [[-0.95, 0.12, 0.0], [0.95, 0.12, 0.0]], "cam": Vector3(0, 1.7, -0.7),
		"roof": [Color("5a3a55"), Color("e8703a"), Color("e8703a"), Color("d3a061"), Color("5a3a55")], "look": {"rail": [0.3, Color("e8703a"), Color("5a3a55"), 0.8], "tube": [Color("5a3a55"), 0.17, -0.34], "post": [Color("5a3a55"), Color("e8703a"), 0.16]}},
	"rodel": {"land": "snow", "kind": "coaster", "loops": false, "cars": 6, "gap": 2.3, "meter": 9.0, "top": 10.0, "word": "Rodelbahn", "seats": [[0, 0.12, 0.26], [0, 0.12, -0.36]], "cam": Vector3(0, 1.35, -0.7), "easy": true,
		"roof": [Color("c8413f"), M.WHITE, M.WOOD, M.WHITE, M.WOOD], "look": {"rail": [0.24, Color("dfe5f0"), Color("a9703f"), 1.3], "post": [M.WOOD, M.WOOD2, 0.12]}},
	"springer": {"land": "snow", "kind": "coaster", "loops": false, "cars": 5, "gap": 2.2, "meter": 11.0, "top": 15.0, "word": "Stehachterbahn", "seats": [[-0.3, 0.16, 0.0], [0.3, 0.16, 0.0]], "cam": Vector3(0, 2.0, -0.8), "stand": true,
		"roof": [Color("4b8fd0"), M.WHITE, Color("c8413f"), M.WHITE, Color("4b8fd0")], "look": {"rib": [[M.WHITE, 0.2, 0.0, [[-0.62, 0.0], [0.62, 0.0]]], [Color("bfe0f5"), 0.7, 0.0, [[-0.40, 0.02], [-0.22, 0.02]]], [Color("bfe0f5"), 0.7, 0.0, [[0.22, 0.02], [0.40, 0.02]]], [Color("4b8fd0"), 0.4, 0.0, [[0.62, 0.0], [0.56, -0.26], [-0.56, -0.26], [-0.62, 0.0]]]], "post": [Color("c8413f"), M.WHITE, 0.15]}},
	"eisdrache": {"land": "snow", "kind": "coaster", "loops": true, "cars": 6, "gap": 1.7, "meter": 13.0, "top": 15.0, "word": "Katapultbahn", "seats": PAIR, "cam": Vector3(0, 1.95, -0.9), "launch": true,
		"roof": [Color("8fd4f0"), Color("e9f7ff"), Color("bfe6f7"), M.WHITE, Color("7a8fe0")], "look": {"rail": [0.34, Color("a7e0f7"), Color("e9f7ff"), 0.9], "tube": [Color("7a8fe0"), 0.17, -0.34], "post": [Color("bfe6f7"), Color("e9f7ff"), 0.17]}},
	"affen": {"land": "jungle", "kind": "coaster", "loops": false, "cars": 5, "gap": 2.3, "meter": 11.0, "top": 14.0, "word": "Schwingbahn", "seats": HANG, "cam": Vector3(0, 0.80, 0.42), "y": 3.45, "drop": 2.7, "floor": 4.2, "swing": 1.7,
		"roof": [Color("5fae4e"), Color("9cc24a"), Color("8a5a34"), Color("b98a54"), Color("e8b83c")], "look": {"tube": [Color("6b8f3a"), 0.15, 0.0], "vine": Color("4f8f3a"), "post": [Color("8a5a34"), Color("7a4c2a"), 0.2], "arm": true}},
	"leopard": {"land": "jungle", "kind": "coaster", "loops": false, "cars": 5, "gap": 2.15, "meter": 13.0, "top": 13.0, "word": "Katapult-Reitbahn", "seats": [[0, 0.86, -0.12]], "cam": Vector3(0, 1.62, -0.75), "launch": true, "hop": 0.08,
		"roof": [Color("e8a83c"), Color("5a3a24"), Color("8a5a34"), Color("d9b06a"), Color("5a3a24")], "look": {"rail": [0.26, Color("e8a83c"), Color("5a3a24"), 0.7], "tube": [Color("8a5a34"), 0.15, -0.28], "post": [Color("9cc24a"), Color("7da63a"), 0.14]}},
	"anakonda": {"land": "jungle", "kind": "coaster", "loops": true, "cars": 9, "gap": 1.42, "meter": 12.0, "top": 15.0, "word": "Schlangenbahn", "seats": [[-0.22, 0.46, 0.0], [0.22, 0.46, 0.0]], "cam": Vector3(0, 1.95, -0.9),
		"roof": [Color("2f8f5a"), Color("e8d23c"), Color("8a7a62"), Color("9a8f78"), Color("e8d23c")], "look": {"rail": [0.36, Color("e8d23c"), Color("2f8f5a"), 0.7], "tube": [Color("2f8f5a"), 0.18, -0.36], "post": [Color("8d8373"), Color("7a7061"), 0.2]}},
	"sternflug": {"land": "cloud", "kind": "coaster", "loops": true, "cars": 5, "gap": 2.0, "meter": 13.0, "top": 15.0, "word": "Sternenflug", "seats": [[-1.0, 0.1, -0.05], [1.0, 0.1, -0.05]], "cam": Vector3(0, 1.7, -0.7),
		"roof": [Color("5a6fd0"), Color("ffe9a0"), Color("fbfaff"), Color("efe9ff"), Color("ffd23c")], "look": {"rail": [0.28, Color("ffe9a0"), Color("b48cf0"), 0.9], "tube": [Color("5a6fd0"), 0.16, -0.32], "post": [Color("fbfaff"), Color("d8c8f5"), 0.17], "stars": Color("ffe9a0")}},
	"zeppelin": {"land": "cloud", "kind": "mono", "loops": false, "cars": 4, "gap": 3.3, "meter": 9.0, "top": 11.0, "word": "Zeppelinbahn", "seats": [[-0.27, -2.3, 0.42], [0.27, -2.3, 0.42], [-0.27, -2.3, -0.4], [0.27, -2.3, -0.4]], "cam": Vector3(0, 0.95, 0.45), "y": 3.4, "drop": 2.6, "floor": 4.2, "swing": 0.5,
		"roof": [Color("ffb3c7"), Color("fff3e0"), Color("fbfaff"), Color("fbfaff"), Color("f08aa8")], "look": {"rib": [[Color("fbfaff"), 0.4, 0.0, [[-0.2, 0.12], [0.2, 0.12], [0.2, -0.12], [-0.2, -0.12], [-0.2, 0.12]]]], "puff2": Color("ffffff"), "post": [Color("fbfaff"), Color("ffd9e6"), 0.18], "arm": true}},
	"pegasus": {"land": "cloud", "kind": "coaster", "loops": true, "cars": 5, "gap": 2.4, "meter": 13.0, "top": 15.0, "word": "Himmelsreitbahn", "seats": [[0, 1.0, -0.08]], "cam": Vector3(0, 1.8, -0.75), "hop": 0.1, "flap": [Vector3(0.2, 1.12, 0.1), 0.5],
		"roof": [Color("fbfaff"), Color("ffd23c"), Color("ffd9e6"), Color("fbfaff"), Color("ffd23c")], "look": {"tube": [Color("ffd23c"), 0.15, -0.02], "post": [Color("fbfaff"), Color("ffe9a0"), 0.17]}},
	"welle": {"land": "deep", "kind": "coaster", "loops": false, "cars": 5, "gap": 2.3, "meter": 12.0, "top": 14.0, "word": "Surfbahn", "seats": [[0, 0.24, 0.34, 1.35], [0, 0.24, -0.38, 1.35]], "cam": Vector3(0, 1.95, -0.8), "stand": true, "bob": 0.16,
		"roof": [Color("2fa8c8"), Color("e9fbff"), Color("ff8f7a"), Color("eec98a"), Color("2fa8c8")], "look": {"rib": [[Color("4fc4e0"), 0.9, 0.12, [[-0.7, 0.16], [-0.4, -0.02], [0.4, -0.02], [0.7, 0.16]]], [Color("2b8fb0"), 0.5, 0.0, [[0.7, 0.16], [0.5, -0.28], [-0.5, -0.28], [-0.7, 0.16]]]], "post": [Color("ff8f7a"), Color("ffb09c"), 0.17]}},
	"hai": {"land": "deep", "kind": "coaster", "loops": true, "cars": 5, "gap": 1.75, "meter": 14.0, "top": 15.0, "word": "Haibahn", "seats": [[-0.3, 0.34, 0.0], [0.3, 0.34, 0.0]], "cam": Vector3(0, 1.85, -0.9),
		"roof": [Color("6f86a0"), Color("dfe9f2"), Color("4a5f78"), Color("a8b8c8"), Color("e0564a")], "look": {"rail": [0.34, Color("4a5f78"), Color("dfe9f2"), 0.8], "tube": [Color("6f86a0"), 0.18, -0.36], "post": [Color("7d93a6"), Color("6b8194"), 0.19]}},
	"qualle": {"land": "deep", "kind": "coaster", "loops": false, "cars": 4, "gap": 3.0, "meter": 13.0, "top": 14.0, "word": "Quallenbahn", "seats": [[0, -2.06, 0.52, 0.0], [0.46, -2.06, -0.26, 2.1], [-0.46, -2.06, -0.26, -2.1]], "cam": Vector3(0, 0.85, 0.5), "y": 3.3, "drop": 2.5, "floor": 4.0, "swing": 0.7, "spin": 0.8,
		"roof": [Color("f08ad0"), Color("b48cf0"), Color("ffd9f0"), Color("e9f0ff"), Color("b48cf0")], "look": {"tube": [Color("b48cf0"), 0.15, 0.0], "rail": [0.18, Color("f0a8dc"), Color("dcc8ff"), 1.0], "post": [Color("7d93a6"), Color("6b8194"), 0.2], "arm": true}},
	"libelle": {"land": "dino", "kind": "coaster", "loops": true, "cars": 5, "gap": 2.5, "meter": 15.0, "top": 15.0, "word": "Libellenbahn", "seats": HANG, "cam": Vector3(0, 0.80, 0.42), "y": 3.45, "drop": 2.6, "floor": 4.2, "flap": [Vector3(0.16, -0.42, 0.12), 0.28], "fast": true,
		"roof": [Color("3fae9a"), Color("b8f0d8"), Color("8a6a4a"), Color("c79a62"), Color("3fae9a")], "look": {"tube": [Color("2f8f7a"), 0.16, 0.0], "rail": [0.2, Color("8fe0c0"), Color("c7f5e0"), 0.9], "post": [Color("8a6a4a"), Color("74583c"), 0.2], "arm": true}},
	"steinzeit": {"land": "dino", "kind": "coaster", "loops": false, "cars": 4, "gap": 2.25, "meter": 11.0, "top": 11.0, "word": "Steinzeitbahn", "seats": [[-0.26, 0.56, 0.3], [0.26, 0.56, 0.3], [-0.26, 0.56, -0.38], [0.26, 0.56, -0.38]], "cam": Vector3(0.26, 0.82, 0.72), "easy": true,
		"roof": [Color("d9b06a"), Color("c79a62"), Color("e9dcc0"), Color("a8957c"), Color("8a6a4a")], "look": {"rail": [0.42, Color("9a6a40"), Color("8a5c38"), 0.42], "fat": 0.11, "post": [Color("a8957c"), Color("948168"), 0.26], "timber": Color("9a6a40")}},
	"donnerechse": {"land": "dino", "kind": "coaster", "loops": true, "cars": 8, "gap": 1.6, "meter": 16.0, "top": 15.0, "word": "Donnerbahn", "seats": [[-0.24, 0.56, 0.0], [0.24, 0.56, 0.0]], "cam": Vector3(0, 2.05, -0.9), "launch": true, "roar": true,
		"roof": [Color("c8553d"), Color("ffb04a"), Color("5c4a46"), Color("a8957c"), Color("ff7a2b")], "look": {"rail": [0.36, Color("ff7a2b"), Color("5c4a46"), 0.75], "tube": [Color("5c4a46"), 0.2, -0.38], "post": [Color("5c4a46"), Color("4a3a38"), 0.22]}},
	"kuerbis": {"land": "spuk", "kind": "coaster", "loops": true, "cars": 6, "gap": 1.75, "meter": 15.0, "top": 15.0, "word": "Kürbisbahn", "seats": [[-0.25, 0.46, 0.0], [0.25, 0.46, 0.0]], "cam": Vector3(0, 1.95, -0.9), "launch": true,
		"roof": [Color("f5872e"), Color("9d7dc0"), Color("8467ac"), Color("bba0d8"), Color("7cb33a")], "look": {"rail": [0.34, Color("f5872e"), Color("8467ac"), 0.8], "tube": [Color("7cb33a"), 0.17, -0.34], "post": [Color("8467ac"), Color("9d7dc0"), 0.18]}},
	"fleder": {"land": "spuk", "kind": "coaster", "loops": false, "cars": 5, "gap": 2.4, "meter": 13.0, "top": 15.0, "word": "Fledermausbahn", "seats": HANG, "cam": Vector3(0, 0.80, 0.42), "y": 3.45, "drop": 2.6, "floor": 4.2, "swing": 1.3, "flap": [Vector3(0.22, -0.46, 0.05), 0.55],
		"roof": [Color("7c55b8"), Color("ffc93c"), Color("8467ac"), Color("bba0d8"), Color("4fc7b4")], "look": {"tube": [Color("7c55b8"), 0.16, 0.0], "rail": [0.2, Color("ffc93c"), Color("b795e8"), 1.0], "post": [Color("8467ac"), Color("9d7dc0"), 0.19], "arm": true}},
	"hexe": {"land": "spuk", "kind": "coaster", "loops": true, "cars": 5, "gap": 2.6, "meter": 15.0, "top": 15.0, "word": "Besenbahn", "seats": [[0, 0.92, 0.16], [0, 0.92, -0.46]], "cam": Vector3(0, 1.78, -0.8), "bob": 0.10,
		"roof": [Color("6d58b4"), Color("9be04a"), Color("8467ac"), Color("bba0d8"), Color("f5872e")], "look": {"tube": [Color("9be04a"), 0.16, -0.02], "post": [Color("8467ac"), Color("6d58b4"), 0.18]}},
	"xsled": {"land": "xmas", "kind": "coaster", "loops": true, "cars": 6, "gap": 1.75, "meter": 16.0, "top": 15.0, "word": "Schlittenbahn", "seats": [[-0.25, 0.46, 0.0], [0.25, 0.46, 0.0]], "cam": Vector3(0, 1.95, -0.9), "launch": true,
		"roof": [Color("e8434a"), Color("3aa866"), Color("d9975a"), Color("ecc08a"), Color("ffc93c")], "look": {"rail": [0.34, Color("e8434a"), Color("d9975a"), 0.8], "tube": [Color("ffc93c"), 0.15, -0.34], "post": [Color("fffaf4"), Color("e8434a"), 0.18]}},
	"xtop": {"land": "xmas", "kind": "coaster", "loops": false, "cars": 5, "gap": 2.4, "meter": 14.0, "top": 13.0, "word": "Kreiselbahn", "seats": [[0, 0.44, 0.46, 0.0], [0.42, 0.44, -0.2, 2.1], [-0.42, 0.44, -0.2, -2.1]], "cam": Vector3(0, 1.5, 0.1), "spin": 1.0,
		"roof": [Color("6ab4ea"), Color("ffc93c"), Color("d9975a"), Color("ecc08a"), Color("e8434a")], "look": {"rail": [0.36, Color("ffc93c"), Color("6ab4ea"), 0.7], "tube": [Color("6ab4ea"), 0.15, -0.30], "post": [Color("6ab4ea"), Color("fffaf4"), 0.17]}},
	"xcane": {"land": "xmas", "kind": "coaster", "loops": true, "cars": 5, "gap": 2.4, "meter": 17.0, "top": 15.0, "word": "Zuckerstangenbahn", "seats": HANG, "cam": Vector3(0, 0.80, 0.42), "y": 3.45, "drop": 2.6, "floor": 4.2, "swing": 0.8,
		"roof": [Color("e8434a"), Color("fffaf4"), Color("d9975a"), Color("ecc08a"), Color("3aa866")], "look": {"tube": [Color("e8434a"), 0.16, 0.0], "rail": [0.2, Color("fffaf4"), Color("ffa8c6"), 1.0], "post": [Color("fffaf4"), Color("e8434a"), 0.19], "arm": true}},
}


static func has(id: String) -> bool:
	return T.has(id)
