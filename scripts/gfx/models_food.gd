class_name ModelsFood
extends RefCounted
## Essen und Trinken in drei Größen: klein (ein Biss), mittel (zwei), groß (drei).
## CUT sagt, wo abgebissen wird: Richtung im Essen, oberes und unteres Ende je Größe, Farbe innen.

const UP := Vector3(0, 1, 0)
const CUT := {
	"ice": [UP, [0.20, 0.31, 0.46], [0.07, 0.10, 0.14], "fff3e2"],
	"fries": [UP, [0.17, 0.22, 0.33], [0.075, 0.10, 0.16], "ffd96a"],
	"pizza": [Vector3(0, -0.5, 0.866), [0.13, 0.18, 0.26], [-0.10, -0.12, -0.17], "f6dfa8"],
	"burger": [UP, [0.10, 0.15, 0.23], [0.0, 0.0, -0.01], "c98a55"],
	"donut": [UP, [0.13, 0.20, 0.27], [0.01, -0.01, 0.0], "f0c98c"],
	"floss": [UP, [0.27, 0.40, 0.60], [0.10, 0.12, 0.15], "ffe3f3"],
	"popcorn": [UP, [0.15, 0.20, 0.32], [0.075, 0.11, 0.18], "fff3c4"],
	"pretzel": [UP, [0.13, 0.20, 0.29], [0.02, 0.02, 0.02], "f3d9a4"],
	"fruit": [UP, [0.12, 0.27, 0.27], [-0.01, 0.0, 0.08], "fff1c9"],
	"lolly": [UP, [0.26, 0.35, 0.45], [0.14, 0.16, 0.18], "ffffff"],
	"cup": [UP, [9.0, 9.0, 9.0], [8.0, 8.0, 8.0], "ffffff"],
}


static func all() -> Dictionary:
	var o := {}
	for id: String in CUT:
		for n in 3:
			var k := MeshKit.new()
			ModelsMore._hand(k)
			build(k, id, n + 1)
			o["held_%s%d" % [id, n + 1]] = k
			if n != 1:
				var f := MeshKit.new()
				build(f, id, n + 1)
				o["toss_%s%d" % [id, n + 1]] = f
	return o


static func build(k: MeshKit, id: String, n: int) -> void:
	match id:
		"ice":
			var r: float = [0.8, 1.0, 1.3][n - 1]
			k.paint(Color("eeb565")).lathe([Vector2(0, -0.06), Vector2(0.055 * r, 0.1 * r), Vector2(0, 0.1 * r)], 10)
			for i in n:
				k.paint([Color("ffb1d5"), Color("a9ecd6"), Color("fff0b8")][i]).push(Vector3([0.0, 0.012, -0.01][i], 0.14 * r + i * 0.095 * r, 0)).ball((0.074 - i * 0.006) * r, 10).pop()
			if n == 3:
				k.paint(Color("8a5a3a")).push(Vector3(0.05, 0.43, 0.0), Vector3(0, 0, -24)).cyl(0.018, 0.15, 0.004, 6).pop()
				k.paint(Models.RED, 0.7).push(Vector3(-0.02, 0.46, 0)).ball(0.03, 7).pop()
		"fries":
			if n < 3:
				var s: float = [0.8, 1.1][n - 1]
				k.paint(Models.RED).push(Vector3(0, 0.035 * s, 0)).rbox(Vector3(0.13, 0.14, 0.08) * s, 0.02, 1).pop()
				k.paint(Models.SUN).push(Vector3(0, 0.04 * s, -0.042 * s)).cyl(0.03 * s, 0.006, 0.002, 8).pop()
				for i: int in int([4, 8][n - 1]):
					k.paint(Color("ffd35c") if i % 3 else Color("f2bd45")).push(Vector3((-0.045 + (i % 4) * 0.03) * s, 0.14 * s + (i % 3) * 0.008, (-0.018 + int(i / 4.0) * 0.034) * s), Vector3((i % 3 - 1) * 7, 0, i % 4 * 9 - 13)).rbox(Vector3(0.021, 0.13, 0.021) * s, 0.004, 1).pop()
			else:
				k.lathe([Vector2(0, -0.06), Vector2(0.085, -0.06), Vector2(0.115, 0.17), Vector2(0, 0.17)], 14, [Models.RED, Models.WHITE])
				for i in 16:
					var a := i * 2.4
					var q := 0.03 + 0.05 * float(i % 3) / 2.0
					k.paint(Color("ffd35c") if i % 3 else Color("f2bd45")).push(Vector3(cos(a) * q, 0.22 + (i % 4) * 0.012, sin(a) * q), Vector3(sin(a) * 16, 0, -cos(a) * 16)).rbox(Vector3(0.027, 0.17, 0.027), 0.005, 1).pop()
				k.paint(Models.RED, 0.7).push(Vector3(0.0, 0.29, -0.03)).sph(Vector3(0.05, 0.022, 0.045), 9, 5).pop()
		"cup":
			var s: float = [0.72, 1.05, 1.5][n - 1]
			var col: Color = [Models.SKY, Models.SKY, Models.LILAC][n - 1]
			k.lathe([Vector2(0, -0.05) * s, Vector2(0.05, -0.05) * s, Vector2(0.066, 0.13) * s, Vector2(0, 0.13) * s], 14, [col, Models.WHITE])
			if n == 1:
				k.paint(Models.SUN, 0.6).push(Vector3(0, 0.131 * s, 0)).cyl(0.056 * s, 0.006, 0.001, 12).pop()
			else:
				k.paint(Models.WHITE, 0.6).push(Vector3(0, 0.135 * s, 0)).cyl(0.071 * s, 0.014 * s, 0.004, 14).pop()
				k.paint(Models.RED).rod(Vector3(0.012, 0.12, 0) * s, Vector3(0.03, 0.235, -0.01) * s, 0.009 * s, 6)
				k.rod(Vector3(0.03, 0.235, -0.01) * s, Vector3(0.022, 0.262, -0.045) * s, 0.009 * s, 6)
			if n == 3:
				k.paint(Models.WHITE, 0.8).push(Vector3(0, 0.14 * s, 0)).sph(Vector3(0.062, 0.04, 0.062) * s, 12, 6).pop()
				k.paint(Models.SUN).push(Vector3(-0.045, 0.155, 0.0) * s, Vector3(0, 40, 0)).cyl(0.034 * s, 0.008, 0.002, 12).pop()
		"pizza":
			var s: float = [0.78, 1.1, 1.6][n - 1]
			k.push(Vector3(0, 0.06, 0.05), Vector3(-60, 0, 0), Vector3.ONE * s)
			k.paint(Color("ffd45e")).prism(PackedVector2Array([Vector2(-0.11, 0.1), Vector2(-0.072, 0.0), Vector2(0, -0.17), Vector2(0.072, 0.0), Vector2(0.11, 0.1)]), 0.026)
			k.paint(Color("d1853c")).rod(Vector3(-0.11, 0.1, 0.0), Vector3(0.11, 0.1, 0.0), 0.024, 8)
			for i: int in int([1, 3, 5][n - 1]):
				var p: Vector2 = [Vector2(0, 0.045), Vector2(-0.045, 0.05), Vector2(0.012, -0.03), Vector2(0.05, 0.06), Vector2(-0.005, -0.09)][i]
				k.paint(Models.RED, 0.5).push(Vector3(p.x, p.y, 0.016), Vector3(90, 0, 0)).cyl(0.022, 0.008, 0.002, 9).pop()
			if n == 3:
				for i in 4:
					k.paint(Models.LEAF if i % 2 else Color("4a3a40")).push(Vector3([-0.07, 0.03, -0.02, 0.028][i], [0.075, 0.03, 0.01, -0.055][i], 0.02)).sph(Vector3(0.014, 0.009, 0.008), 6, 4).pop()
			k.pop()
		"burger":
			var r: float = [0.066, 0.092, 0.115][n - 1]
			k.push(Vector3(0, [0.0, 0.0, -0.03][n - 1], 0))
			var y := 0.0
			k.paint(Color("dd9440")).push(Vector3(0, y, 0)).cyl(r, 0.035, 0.012, 14).pop()
			y += 0.03
			for i: int in int([1, 1, 3][n - 1]):
				k.paint(Color("7a4630")).push(Vector3(0, y, 0)).cyl(r * 1.05, 0.028, 0.01, 14).pop()
				y += 0.022
				if n > 1:
					k.paint(Color("ffc832")).push(Vector3(0, y, 0), Vector3(0, 45 + i * 20, 0)).rbox(Vector3(r * 1.75, 0.01, r * 1.75), 0.003, 1).pop()
					y += 0.012
				if i == 1:
					k.paint(Models.RED).push(Vector3(0, y, 0)).cyl(r * 1.02, 0.014, 0.004, 14).pop()
					y += 0.014
			k.paint(Models.LEAF).push(Vector3(0, y, 0)).cyl(r * 1.12, 0.014, 0.005, 14).pop()
			y += 0.008
			k.paint(Color("e8a24c")).push(Vector3(0, y, 0)).sph(Vector3(r, r * 0.72, r), 14, 7).pop()
			for i: int in int([3, 6, 8][n - 1]):
				var a := i * 2.4
				k.paint(Models.CREAM).push(Vector3(cos(a) * r * 0.5, y + r * 0.62, sin(a) * r * 0.5)).sph(Vector3(0.008, 0.005, 0.006), 5, 3).pop()
			if n == 3:
				k.paint(Models.WOOD).rod(Vector3(0, y, 0), Vector3(0, y + 0.19, 0), 0.006, 5)
				k.paint(Models.SKY).push(Vector3(0.035, y + 0.165, 0)).rbox(Vector3(0.07, 0.045, 0.006), 0.002, 1).pop()
			k.pop()
		"donut":
			if n < 3:
				var r: float = [0.042, 0.068][n - 1]
				k.push(Vector3(0, [0.055, 0.085][n - 1], 0), Vector3(82, 0, 0))
				k.paint(Color("dca05a")).torus(r, r * 0.56, 16, 8)
				k.push(Vector3(0, -0.012, 0)).paint(Color("ff8fc4")).torus(r, r * 0.52, 16, 8).pop()
				if n == 2:
					for i in 9:
						var a := i * TAU / 9.0
						k.paint([Models.SUN, Models.SKY, Models.WHITE][i % 3]).push(Vector3(cos(a) * r, -0.047, sin(a) * r), Vector3(0, i * 50, 0)).rbox(Vector3(0.02, 0.007, 0.007), 0.002, 1).pop()
				k.pop()
			else:
				for i in 3:
					k.push(Vector3([0.0, 0.008, -0.006][i], 0.02 + i * 0.078, 0))
					k.paint(Color("dca05a")).torus(0.078 - i * 0.006, 0.043, 16, 8)
					k.push(Vector3(0, 0.014, 0)).paint([Color("8a5a3a"), Color("ff8fc4"), Color("a9ecd6")][i]).torus(0.078 - i * 0.006, 0.040, 16, 8).pop().pop()
				k.paint(Models.RED, 0.7).push(Vector3(0, 0.235, 0)).ball(0.034, 8).pop()
		"floss":
			var s: float = [0.72, 1.05, 1.55][n - 1]
			k.paint(Models.CREAM).rod(Vector3(0, -0.09, 0), Vector3(0, 0.12 * s, 0), 0.01, 5)
			for i: int in int([3, 5, 9][n - 1]):
				var c: Color = [Color("ffc2e6"), Color("ffd6ee")][i % 2] if n < 3 else [Color("ffc2e6"), Color("bfe4ff"), Color("d9c8ff")][i % 3]
				k.paint(c).push(Vector3(cos(i * 1.9) * 0.05 * s, (0.15 + i * [0.045, 0.034, 0.02][n - 1]) * s, sin(i * 1.9) * 0.05 * s)).ball((0.086 - i * 0.003) * s, 9).pop()
		"popcorn":
			var s: float = [0.78, 1.1, 1.65][n - 1]
			k.lathe([Vector2(0, -0.045) * s, Vector2(0.052, -0.045) * s, Vector2(0.074, 0.105) * s, Vector2(0, 0.105) * s], 14, [Models.RED, Models.WHITE])
			for i: int in int([7, 11, 20][n - 1]):
				var a := i * 2.4
				var q := 0.055 * sqrt(float(i) / [7.0, 11.0, 20.0][n - 1]) * s
				k.paint(Color("fff3c4") if i % 4 else Color("ffe08a")).push(Vector3(cos(a) * q, 0.115 * s + (0.055 * s - q) * 0.8, sin(a) * q)).ball([0.026, 0.029, 0.034][n - 1], 6).pop()
		"pretzel":
			var s: float = [0.72, 1.1, 1.55][n - 1]
			k.push(Vector3(0, 0.085 * s, 0), Vector3.ZERO, Vector3.ONE * s)
			k.paint(Color("a85f2a"))
			for d: float in [-1.0, 1.0]:
				k.push(Vector3(d * 0.045, 0.012, 0), Vector3(90, 0, d * 14)).torus(0.046, 0.019, 14, 7).pop()
			k.rod(Vector3(-0.05, -0.045, 0.012), Vector3(0.035, 0.02, 0.012), 0.016, 6)
			k.rod(Vector3(0.05, -0.045, 0.02), Vector3(-0.035, 0.02, 0.02), 0.016, 6)
			for i: int in int([5, 9, 9][n - 1]):
				var a := i * 1.4
				k.paint(Models.WHITE).push(Vector3(cos(a) * 0.085, 0.012 + sin(a) * 0.045, -0.018)).rbox(Vector3(0.01, 0.01, 0.008), 0.002, 1).pop()
			if n == 3:
				for d: float in [-1.0, 1.0]:
					k.paint(Color("ffcf4a"), 0.5).push(Vector3(d * 0.045, 0.026, 0), Vector3(90, 0, d * 14)).torus(0.043, 0.0205, 14, 7).pop()
			k.pop()
		"fruit":
			match n:
				1:
					k.paint(Models.RED).push(Vector3(0, 0.05, 0)).ball(0.072, 12).pop()
					k.paint(Models.WOOD).rod(Vector3(0, 0.11, 0), Vector3(0.008, 0.15, 0), 0.007, 5)
					k.paint(Models.LEAF).push(Vector3(0.03, 0.14, 0)).sph(Vector3(0.036, 0.01, 0.022), 6, 4).pop()
				2:
					# Obstspieß
					k.paint(Models.CREAM).rod(Vector3(0, -0.09, 0), Vector3(0, 0.29, 0), 0.008, 5)
					for i in 4:
						k.paint([Models.RED, Models.SUN, Models.LEAF, Models.RED][i], 0.5).push(Vector3(0, 0.03 + i * 0.075, 0)).ball([0.044, 0.04, 0.036, 0.042][i], 9).pop()
				3:
					# Obstkorb
					k.lathe([Vector2(0, -0.05), Vector2(0.08, -0.05), Vector2(0.125, 0.07), Vector2(0, 0.07)], 14, [Color("b98658"), Color("d9ab74")])
					for i in 7:
						var a := i * 2.4
						k.paint([Models.RED, Models.SUN, Models.LEAF, Models.ORANGE, Models.LILAC, Models.RED, Models.LEAF][i], 0.5).push(Vector3(cos(a) * 0.06 * float(i > 0), 0.12 + 0.05 * float(i == 0), sin(a) * 0.06 * float(i > 0))).ball(0.047, 9).pop()
					k.push(Vector3(0, 0.07, 0), Vector3(90, 0, 0)).paint(Color("b98658")).torus(0.12, 0.012, 16, 6).pop()
		"lolly":
			var s: float = [0.72, 1.0, 1.35][n - 1]
			k.paint(Models.WHITE).rod(Vector3(0, -0.1, 0), Vector3(0, 0.14 * s, 0), 0.012, 5)
			k.push(Vector3(0, 0.23 * s, -0.02), Vector3(90, 0, 0), Vector3.ONE * s).lathe([Vector2(0, 0), Vector2(0.11, 0), Vector2(0.12, 0.02), Vector2(0.11, 0.04), Vector2(0, 0.04)], 16, [Models.PINK, Models.WHITE, Models.SKY, Models.WHITE]).pop()
