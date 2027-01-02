class_name PathRide
extends Ride
## Alles, was auf einer festen Bahn fährt: Biberbahn, Strudel-Rafting, Piratenspritzer,
## Käsemaus, Bummelbahn und Himmelsräder. Neue Bahn = Stützpunkte in RidePath + Zeile hier.
## gap > 0: Wagen starten nacheinander und rollen frei, sonst fährt alles als Zug.

const KINDS := {
	"flume": {"n": 2, "mesh": ["flume_log"], "len": 2.95, "at": 3.2, "half": 0.9, "gap": 4.5, "laps": 1, "lift": 1.7, "cruise": 2.5, "pull": 9.0, "relax": 1.5,
		"seats": [[0, 0.44, 0.88], [0, 0.44, 0.34], [0, 0.44, -0.2], [0, 0.44, -0.74]]},
	"raft": {"n": 3, "mesh": ["raft_boat0", "raft_boat1"], "len": 2.3, "at": 2.6, "half": 0.5, "gap": 2.6, "laps": 1, "lift": 1.7, "cruise": 2.3, "pull": 5.0, "relax": 1.2, "ring": 6},
	"splash": {"n": 4, "mesh": ["splash_boat0", "splash_boat1"], "len": 0.0, "at": 0.0, "half": 0.6, "gap": 0.0, "laps": 2, "lift": 1.5, "cruise": 1.9, "pull": 0.0, "relax": 0.8,
		"seats": [[-0.22, 0.41, -0.12], [0.22, 0.41, -0.12]]},
	"mouse": {"n": 4, "mesh": ["mouse_car0", "mouse_car1"], "len": 1.6, "at": 2.6, "half": 0.3, "gap": 3.2, "laps": 1, "lift": 2.3, "cruise": 3.4, "pull": 7.0, "relax": 0.5,
		"seats": [[-0.22, 0.44, -0.1], [0.22, 0.44, -0.1]]},
	"train": {"n": 4, "mesh": ["train_loco", "train_wagon0", "train_wagon1", "train_wagon2"], "len": 1.82, "at": 3.4, "half": 0.6, "gap": 0.0, "laps": 2, "lift": 2.0, "cruise": 2.7, "pull": 0.0, "relax": 0.8,
		"seats": [[-0.22, 0.53, 0.5], [0.22, 0.53, 0.5], [-0.22, 0.53, -0.3], [0.22, 0.53, -0.3]]},
	"cycle": {"n": 5, "mesh": ["cycle_cart0", "cycle_cart1", "cycle_cart2"], "len": 1.75, "at": 3.6, "half": 0.4, "gap": 0.0, "laps": 1, "lift": 1.6, "cruise": 1.9, "pull": 0.6, "relax": 1.5,
		"seats": [[-0.27, 0.43, -0.18], [0.27, 0.43, -0.18]]},
	"caravan": {"n": 5, "mesh": ["caravan_camel0", "caravan_camel1", "caravan_camel2"], "len": 2.35, "at": 4.6, "half": 0.5, "gap": 0.0, "laps": 1, "lift": 1.0, "cruise": 1.15, "pull": 0.0, "relax": 1.0,
		"seats": [[0, 1.42, -0.02], [0, 1.42, -0.36]]},
	"pyramid": {"n": 4, "mesh": ["pyramid_car0", "pyramid_car1", "pyramid_car2"], "len": 1.75, "at": 2.6, "half": 0.38, "gap": 3.4, "laps": 1, "lift": 1.9, "cruise": 2.9, "pull": 6.0, "relax": 0.6,
		"seats": [[-0.2, 0.5, -0.24], [0.2, 0.5, -0.24]]},
	"oasis": {"n": 5, "mesh": ["oasis_boat0", "oasis_boat1", "oasis_boat2"], "len": 2.95, "at": 3.0, "half": 0.8, "gap": 3.6, "laps": 1, "lift": 1.4, "cruise": 1.75, "pull": 5.0, "relax": 1.1,
		"seats": [[-0.2, 0.36, 0.32], [0.2, 0.36, 0.32], [-0.2, 0.36, -0.42], [0.2, 0.36, -0.42]]},
	"bob": {"n": 3, "mesh": ["bob_car0", "bob_car1", "bob_car2"], "len": 2.3, "at": 2.6, "half": 0.6, "gap": 4.2, "laps": 1, "lift": 1.8, "cruise": 2.9, "pull": 6.0, "relax": 0.6,
		"seats": [[0, 0.4, 0.2], [0, 0.4, -0.44]]},
	"husky": {"n": 4, "mesh": ["husky_sled0", "husky_sled1", "husky_sled2"], "len": 3.25, "at": 5.2, "half": 0.7, "gap": 0.0, "laps": 2, "lift": 1.6, "cruise": 2.1, "pull": 1.6, "relax": 0.9,
		"seats": [[-0.18, 0.36, 0.0], [0.18, 0.36, 0.0], [-0.18, 0.36, -0.60], [0.18, 0.36, -0.60]]},
	"skate": {"n": 5, "mesh": ["skate_swan0", "skate_swan1", "skate_swan2"], "len": 0.0, "at": 0.0, "half": 0.42, "gap": 0.0, "laps": 2, "lift": 1.6, "cruise": 1.75, "pull": 0.0, "relax": 0.8,
		"seats": [[-0.20, 0.42, -0.04], [0.20, 0.42, -0.04]]},
	"skilift": {"n": 7, "mesh": ["skilift_car0", "skilift_car1", "skilift_car2"], "len": 0.0, "at": 0.0, "half": 0.6, "gap": 0.0, "laps": 1, "lift": 1.35, "cruise": 1.35, "pull": 0.0, "relax": 0.8,
		"seats": [[-0.25, -1.72, -0.08], [0.25, -1.72, -0.08]]},
	"ape": {"n": 4, "mesh": ["ape_car0", "ape_car1", "ape_car2"], "len": 2.45, "at": 3.0, "half": 0.42, "gap": 3.6, "laps": 1, "lift": 1.8, "cruise": 2.8, "pull": 6.0, "relax": 0.6,
		"seats": [[-0.2, 0.5, -0.20], [0.2, 0.5, -0.20]]},
	"croc": {"n": 4, "mesh": ["croc_boat0", "croc_boat1", "croc_boat2"], "len": 4.3, "at": 3.6, "half": 0.9, "gap": 0.0, "laps": 1, "lift": 1.3, "cruise": 1.45, "pull": 0.0, "relax": 0.8,
		"seats": [[-0.2, 0.42, 0.34], [0.2, 0.42, 0.34], [-0.2, 0.42, -0.40], [0.2, 0.42, -0.40]]},
	"falls": {"n": 4, "mesh": ["falls_boat0", "falls_boat1", "falls_boat2"], "len": 3.0, "at": 3.4, "half": 0.7, "gap": 4.4, "laps": 1, "lift": 1.6, "cruise": 2.2, "pull": 7.0, "relax": 1.4,
		"seats": [[-0.19, 0.44, 0.38], [0.19, 0.44, 0.38], [-0.19, 0.44, -0.38], [0.19, 0.44, -0.38]]},
	"storm": {"n": 4, "mesh": ["storm_car0", "storm_car1", "storm_car2"], "len": 2.4, "at": 3.0, "half": 0.42, "gap": 3.6, "laps": 1, "lift": 1.8, "cruise": 2.8, "pull": 6.0, "relax": 0.6,
		"seats": [[-0.2, 0.52, -0.16], [0.2, 0.52, -0.16]]},
	"drake": {"n": 6, "mesh": ["drake_head", "drake_part0", "drake_part1", "drake_part0", "drake_part1", "drake_part2"], "len": 1.72, "at": 4.4, "half": 0.6, "gap": 0.0, "laps": 1, "lift": 1.7, "cruise": 2.2, "pull": 1.2, "relax": 0.9,
		"seats": [[-0.2, 0.69, 0.04], [0.2, 0.69, 0.04]]},
	"moby": {"n": 4, "mesh": ["moby_car0", "moby_car1", "moby_car2"], "len": 2.6, "at": 3.0, "half": 0.45, "gap": 3.8, "laps": 1, "lift": 1.8, "cruise": 2.7, "pull": 6.0, "relax": 0.7,
		"seats": [[-0.22, 0.52, -0.14], [0.22, 0.52, -0.14]]},
	"turtles": {"n": 5, "mesh": ["turtles_car0", "turtles_car1", "turtles_car2"], "len": 0.0, "at": 0.0, "half": 0.7, "gap": 0.0, "laps": 1, "lift": 1.35, "cruise": 1.6, "pull": 0.8, "relax": 0.8,
		"seats": [[-0.22, 0.74, -0.10], [0.22, 0.74, -0.10]]},
	"subs": {"n": 4, "mesh": ["subs_car0", "subs_car1", "subs_car2"], "len": 3.0, "at": 3.4, "half": 0.7, "gap": 4.2, "laps": 1, "lift": 1.4, "cruise": 1.9, "pull": 4.0, "relax": 1.0,
		"seats": [[-0.21, 0.62, 0.38], [0.21, 0.62, 0.38], [-0.21, 0.62, -0.44], [0.21, 0.62, -0.44]]},
	"trex": {"n": 4, "mesh": ["trex_car0", "trex_car1", "trex_car2"], "len": 2.7, "at": 3.0, "half": 0.45, "gap": 3.8, "laps": 1, "lift": 1.8, "cruise": 2.8, "pull": 6.0, "relax": 0.7,
		"seats": [[-0.21, 0.66, -0.16], [0.21, 0.66, -0.16]]},
	"lavaboat": {"n": 3, "mesh": ["lavaboat_boat0", "lavaboat_boat1", "lavaboat_boat2"], "len": 3.4, "at": 3.6, "half": 0.8, "gap": 4.4, "laps": 1, "lift": 1.6, "cruise": 2.1, "pull": 6.0, "relax": 1.4,
		"seats": [[-0.21, 0.46, 0.36], [0.21, 0.46, 0.36], [-0.21, 0.46, -0.40], [0.21, 0.46, -0.40]]},
	"raptors": {"n": 4, "mesh": ["raptors_sled0", "raptors_sled1", "raptors_sled2"], "len": 0.0, "at": 0.0, "half": 0.6, "gap": 0.0, "laps": 2, "lift": 2.0, "cruise": 2.5, "pull": 1.6, "relax": 0.9,
		"seats": [[-0.20, 0.40, -0.02], [0.20, 0.40, -0.02], [-0.20, 0.40, -0.62], [0.20, 0.40, -0.62]]},
	"ghosttrain": {"n": 5, "mesh": ["ghosttrain_car0", "ghosttrain_car1", "ghosttrain_car2", "ghosttrain_car3", "ghosttrain_car1"], "len": 1.72, "at": 4.6, "half": 0.6, "gap": 0.0, "laps": 1, "lift": 1.7, "cruise": 2.3, "pull": 1.4, "relax": 0.9,
		"seats": [[-0.21, 0.58, -0.18], [0.21, 0.58, -0.18]]},
	"slimetub": {"n": 3, "mesh": ["slimetub_boat0", "slimetub_boat1", "slimetub_boat2"], "len": 3.4, "at": 3.6, "half": 0.8, "gap": 4.4, "laps": 1, "lift": 1.6, "cruise": 2.1, "pull": 6.0, "relax": 1.4,
		"seats": [[-0.21, 0.48, 0.36], [0.21, 0.48, 0.36], [-0.21, 0.48, -0.40], [0.21, 0.48, -0.40]]},
	"toytrain": {"n": 5, "mesh": ["toytrain_car0", "toytrain_car1", "toytrain_car2", "toytrain_car3", "toytrain_car1"], "len": 1.72, "at": 4.6, "half": 0.6, "gap": 0.0, "laps": 1, "lift": 1.7, "cruise": 2.3, "pull": 1.4, "relax": 0.9,
		"seats": [[-0.21, 0.58, -0.18], [0.21, 0.58, -0.18]]},
	"cocoaride": {"n": 3, "mesh": ["cocoaride_boat0", "cocoaride_boat1", "cocoaride_boat2"], "len": 3.4, "at": 3.6, "half": 0.8, "gap": 4.4, "laps": 1, "lift": 1.6, "cruise": 2.1, "pull": 6.0, "relax": 1.4,
		"seats": [[-0.21, 0.48, 0.36], [0.21, 0.48, 0.36], [-0.21, 0.48, -0.40], [0.21, 0.48, -0.40]]},
	"zip": {"n": 4, "mesh": ["zip_car0", "zip_car1", "zip_car2"], "len": 1.75, "at": 2.6, "half": 0.95, "gap": 3.4, "laps": 1, "lift": 1.7, "cruise": 2.3, "pull": 3.0, "relax": 0.7,
		"seats": [[-0.25, -1.62, -0.08], [0.25, -1.62, -0.08]]},
	"comet": {"n": 4, "mesh": ["comet_car0", "comet_car1", "comet_car2"], "len": 2.1, "at": 3.2, "half": 0.4, "gap": 3.4, "laps": 1, "lift": 1.8, "cruise": 2.6, "pull": 5.0, "relax": 0.6,
		"seats": [[-0.24, 0.47, -0.18], [0.24, 0.47, -0.18]]},
}
const TARGETS := [Vector3(-4.3, 1.9, -4.3), Vector3(4.3, 1.9, -4.3), Vector3(-4.3, 1.9, 2.2), Vector3(4.3, 1.9, 2.2)]

var _c: Dictionary
var _path: RidePath
var _cars: Array[Node3D] = []
var _spin: Array[Node3D] = []      ## nur Rafting: der drehende Teil
var _s := PackedFloat32Array()     ## gefahrene Strecke je Wagen
var _v := PackedFloat32Array()
var _down: Array[bool] = []
var _jets: Array[CPUParticles3D] = []
var _bolts: Array[Node3D] = []     ## Blitze unter den Gewitterwolken
var _next := 3.0
var _lid: Node3D                   ## Truhe an der Tauchboot-Strecke
var _angler: Node3D
var _flow: Array[Node3D] = []      ## strömendes Wasser am Wasserfall
var _pals: Array[Node3D] = []      ## Huskys vor dem Schlitten, Pinguine hinter dem Schwan
var _legs: Array[Node3D] = []      ## Beine der Flitzer
var _goal := 0.0
var _hit := 0.0
var hits := 0
var _roll := 0.0
var _open := false            # die Rückseite ist für die eigene Strecke aufgetrennt
var _tail: MeshInstance3D           ## das hintere Gleisstück, macht einer eigenen Strecke Platz
var extra: TrackExtra               ## eigene Zusatzstrecke, siehe TrackExtra
var _go := 0.0                     ## 0..1, blendet Flüge und Wellen ein


func _build() -> void:
	_c = KINDS[id]
	_path = RidePath.of(id)
	_goal = _path.length * int(_c.laps)
	whirls = id == "raft"
	if id == "splash":
		cam_off = Vector3(0, 1.04, -0.62)      # unter dem Segel hindurch
		cam_tilt = -0.16
	if id == "zip":
		cam_off = Vector3(0, 0.98, -0.34)
	if id == "skilift":
		cam_off = Vector3(0, 1.02, 0.24)       # vor den Mützen der Nachbarn und dem Bügel
	if id == "train":
		cam_off = Vector3(0, 1.5, -0.62)
	snap = {"train": Vector3(2.1, 1.7, 1.7), "raft": Vector3(0.2, 2.2, 1.7)}.get(id, snap)
	part(id + "_base")
	if TrackExtra.fits(id):
		_tail = part(id + "_tail")
	for i: int in _c.n:
		var n := Node3D.new()
		add_child(n)
		_cars.push_back(n)
		var body := Node3D.new()
		n.add_child(body)
		_spin.push_back(body)
		part(_c.mesh[i % _c.mesh.size()], body)
		_s.push_back(0.0)
		_v.push_back(0.0)
		_down.push_back(false)
		if _c.has("ring"):
			body.scale = Vector3.ONE * 0.86
			for j: int in _c.ring:
				var a := TAU * j / float(_c.ring)
				seat(body, Vector3(sin(a) * 0.5, 0.05, cos(a) * 0.5), a + PI)
		elif not (id in ["train", "drake", "ghosttrain", "toytrain"] and i == 0):
			for p: Array in _c.seats:
				seat(body, Vector3(p[0], p[1], p[2]))
	if id in ["husky", "skate"]:
		for i: int in _c.n:
			for x: float in ([-0.24, 0.24] if id == "husky" else [0.0]):
				var a := Node3D.new()
				a.position = Vector3(x, 0.0, 1.62 if id == "husky" else -0.92)
				_spin[i].add_child(a)
				part("husky_dog%d" % ((i * 2 + int(x > 0.0)) % 3) if id == "husky" else "skate_pin%d" % (i % 3), a)
				_pals.push_back(a)
	if id == "raptors":
		for i: int in _c.n:
			var a := Node3D.new()
			a.position = Vector3(0, 0.0, 1.98)
			_spin[i].add_child(a)
			part("raptors_runner%d" % (i % 3), a)
			for g: float in [1.0, -1.0]:
				var l := Node3D.new()
				l.position = Vector3(g * 0.17, 0.66, -0.16)
				a.add_child(l)
				part("raptors_leg%d" % (i % 3), l)
				_legs.push_back(l)
			_pals.push_back(a)
	if id == "turtles":
		for i: int in _c.n:
			for q in 4:                            # vorn rechts, vorn links, hinten rechts, hinten links
				var g := 1.0 if q % 2 == 0 else -1.0
				var a := Node3D.new()
				a.position = Vector3(g * [0.52, 0.42][q / 2], 0.22, [0.56, -0.62][q / 2])
				a.scale = Vector3(g, 1.0, 1.0) * [1.0, 0.62][q / 2]
				_spin[i].add_child(a)
				part("turtles_fin", a)
				_pals.push_back(a)
	if id == "subs":
		for i: int in _c.n:
			var a := Node3D.new()
			a.position = Vector3(0, 0.42, -1.42)
			_spin[i].add_child(a)
			part("subs_prop", a)
			_pals.push_back(a)
		_lid = Node3D.new()
		_lid.position = ModelsDeep.CHEST + Vector3(0, 0.88, -0.60)
		add_child(_lid)
		part("subs_lid", _lid)
		_angler = Node3D.new()
		add_child(_angler)
		part("subs_angler", _angler)
	if id == "drake":
		for g: float in [1.0, -1.0]:
			var a := Node3D.new()
			a.position = Vector3(g * 0.40, 0.55, -0.10)
			a.scale.x = g
			_spin[0].add_child(a)
			part("drake_wing", a)
			_pals.push_back(a)
	if id == "storm":
		for p: Vector3 in ModelsCloud.FLASH:
			var f := Node3D.new()
			f.position = p
			f.visible = false
			add_child(f)
			part("storm_flash", f)
			_bolts.push_back(f)
	if id == "falls":
		for i in 2:
			var f := Node3D.new()
			f.position = Vector3(-1.6, -0.7, [-2.05, -2.65][i])
			add_child(f)
			part("falls_flow", f)
			_flow.push_back(f)
	match id:
		"cycle": steer = "Vorwärts drücken: schneller treten!"
		"splash":
			steer = "Vorwärts drücken: spritzen! Triff die Zielscheiben."
			for i: int in _c.n:
				var j := Fx.jet()
				j.position = Vector3(0, 1.0, 1.2)
				_spin[i].add_child(j)
				_jets.push_back(j)
	_place()


func _upgrade_parts() -> void:
	_place()


func _place() -> void:
	var step: float = _c.len if _c.len > 0.0 else _path.length / float(_c.n)
	var half: float = _c.half
	for i in _cars.size():
		var s: float = _c.at - i * step + (_s[i] if _c.gap > 0.0 else _s[0])
		var a := _path.pos(s - half) + Vector3.UP * _lift(s - half, i)
		var b := _path.pos(s + half) + Vector3.UP * _lift(s + half, i)
		var f := (b - a).normalized()
		var r := Vector3.UP.cross(f).normalized()
		var bs := Basis(r, f.cross(r), f)
		_cars[i].transform = Transform3D(bs, (a + b) * 0.5)
		if id == "caravan":
			_cars[i].position.y += absf(sin((_s[0] + i * 0.7) * 2.6)) * 0.06
			_cars[i].basis = _cars[i].basis * Basis(Vector3.BACK, sin((_s[0] + i * 0.7) * 2.6) * 0.03)
		elif id == "skate":
			_cars[i].basis = _cars[i].basis * Basis(Vector3.BACK, clampf(_path.turn(s) * 0.35, -0.10, 0.10) * _roll)
		elif id in ["zip", "skilift"]:
			# der Sitz hängt immer senkrecht unter dem Seil und schwingt leicht
			_cars[i].basis = Basis(Vector3.UP, atan2(f.x, f.z)) * Basis(Vector3.RIGHT, sin(_s[i] * 0.8) * 0.03)
		if id in ["splash", "croc", "turtles"]:
			_cars[i].position.y += sin(Game.gtime * 2.0 + i * 1.6) * 0.04
		if id == "croc":                       # Krokodile schlängeln beim Schwimmen
			_cars[i].basis = _cars[i].basis * Basis(Vector3.UP, sin(_s[0] * 2.2 + i * 1.3) * 0.05 * _roll)
	if _lid:
		_cave()
	for i in _flow.size():
		_flow[i].position.y = -0.7 - fmod(Game.gtime * (1.9 + 0.5 * i), 0.8)


	_roll = clampf(_v[0] / 1.2, 0.0, 1.0)
	for i in _pals.size():
		if id == "turtles":                    # Flossenschlag: vorn kräftig, hinten steuern
			var car := i / 4
			var u := Game.gtime * lerpf(1.2, 2.6, _roll) + car * 1.7
			var g := 1.0 if i % 2 == 0 else -1.0
			_pals[i].rotation = Vector3(0, g * (sin(u) * 0.42 if i % 4 < 2 else cos(u) * 0.25), g * (cos(u) * 0.38 if i % 4 < 2 else 0.0))
		elif id == "subs":
			_pals[i].rotation.z = _s[i] * 5.0
		elif id == "drake":                      # Flügelschlag, bergauf kräftiger
			var up := clampf(_path.slope(_c.at + _s[0]) + 0.3, 0.1, 1.0)
			_pals[i].rotation.z = (0.18 + sin(Game.gtime * lerpf(1.6, 4.2, up * _roll)) * lerpf(0.12, 0.48, _roll)) * (1.0 if i == 0 else -1.0)
		elif id == "raptors":                    # rennt: Beine im Wechsel, Kopf nickt mit
			var u := (_s[0] + i * 0.4) * 3.6
			_pals[i].position.y = absf(cos(u)) * 0.09 * _roll
			_pals[i].rotation.x = 0.10 * _roll + sin(u * 2.0) * 0.03 * _roll
			_legs[i * 2].rotation.x = sin(u) * 0.75 * _roll
			_legs[i * 2 + 1].rotation.x = -sin(u) * 0.75 * _roll
		elif id == "husky":                      # Galopp: vorn und hinten im Wechsel hoch
			var u := _s[0] * 3.4 + i * 1.9
			_pals[i].position.y = absf(sin(u)) * 0.11 * _roll
			_pals[i].rotation.x = cos(u) * 0.16 * _roll
		else:                                  # Schlittschuhschritt: links, rechts
			var u := _s[0] * 1.5 + i * 2.2
			_pals[i].position.x = sin(u) * 0.10 * _roll
			_pals[i].rotation = Vector3(0.10 * _roll, sin(u) * 0.22 * _roll, -cos(u) * 0.14 * _roll)


## Truhe klappt auf und zu, der Anglerfisch dreht in der Höhle seine Runden.
func _cave() -> void:
	var t := Game.gtime
	_lid.rotation.x = -lerpf(0.10, 0.85, smoothstep(-0.2, 0.7, sin(t * 0.8)))
	var a := t * 0.45
	_angler.position = Vector3(sin(a) * 1.9, 2.55 + sin(t * 1.3) * 0.12, -4.95 + cos(a) * 0.28)
	_angler.rotation = Vector3(0, atan2(cos(a) * 1.9, -sin(a) * 0.28), 0)


## Zusatzstrecke bauen oder weiterbauen.
func own_track() -> TrackExtra:
	if extra == null:
		extra = TrackExtra.make(self)
	return extra


## Hinten auftrennen oder wieder schließen.
func open_back(on: bool) -> void:
	if on != _open:
		_open = on
		if level > 1:
			set_level(level)
	if _tail:
		_tail.visible = not on
	if extra:
		extra.show_rail(on)


## Wo die verlängerte Bahn dicht über dem Boden durch das Beet fährt.
func _gates() -> Array:
	return RidePath.leads(id).slice(1, 3).map(func(l: Array) -> Vector3: return l[0]).filter(func(p: Vector3) -> bool: return p.y < 1.3).map(func(p: Vector3) -> float: return snappedf(p.x, 0.1)) if _open else []


## Ab jetzt mit oder ohne Umweg über die Zusatzstrecke.
func reroute() -> void:
	evacuate()
	var on := extra != null and extra.finished_track and extra.points.size() > 2
	open_back(on)
	_path = RidePath.with(id, extra.line()) if on else RidePath.of(id)
	fun = float(def.fun) + (minf(12.0, extra.meters() * 0.1) + extra.track.fun * 0.16 if on else 0.0)
	thrill = clampf(float(def.thrill) + (extra.track.max_h * 0.008 + extra.track.drops * 0.02 if on else 0.0), 0.0, 1.0)
	duration = float(def.run) * _path.length / RidePath.of(id).length
	_start()
	_place()


## Wie hoch ein Wagen auf Stufe 2 und 3 über der normalen Bahn ist.
func _lift(s: float, i: int) -> float:
	if level == 1 or _go <= 0.0:
		return 0.0
	var l := _path.length
	var u := fposmod(s, l) / l
	match id:
		"raft": return _go * (0.5 + 0.5 * sin(u * TAU * 5.0)) * _by(0.0, 0.08, 0.14) * smoothstep(0.06, 0.16, u) * smoothstep(0.98, 0.9, u)
		"splash": return _go * (0.5 + 0.5 * sin(s * 0.9 + i)) * _by(0.0, 0.08, 0.15)
	return 0.0


func _start() -> void:
	_goal = _path.length * int(_c.laps)
	for i in _s.size():
		_s[i] = 0.0
		_v[i] = 0.0
	hits = 0


func _run(dt: float) -> void:
	pw = 1.0
	arms_up = false
	var cruise: float = _c.cruise * _by(1.0, 1.06, 1.12)
	var lift: float = _c.lift
	var pull: float = _c.pull * (1.3 if wild else 0.85)            # bergab zieht das Gewicht, bergauf bremst es
	var left := _goal - _s[_s.size() - 1 if _c.gap > 0.0 else 0]
	_go = 0.0 if level == 1 else (1.0 if _c.gap > 0.0 and id != "raft" else minf(smoothstep(0.5, 5.0, _s[0]), smoothstep(0.4, 6.0, left)))
	if id == "cycle" and drive.y > 0.2:
		cruise *= 1.0 + 0.35 * drive.y
	var step: float = _c.len if _c.len > 0.0 else _path.length / float(_c.n)
	for i in (_s.size() if _c.gap > 0.0 else 1):
		if run_t < i * float(_c.gap) or _s[i] >= _goal:
			continue
		var s: float = _c.at - i * step + _s[i]
		var slope := _path.slope(s)
		var v := _v[i]
		if slope > 0.06 and v <= lift + 0.05:
			v = move_toward(v, lift, dt * 2.0)
		else:
			v += (cruise - v) * minf(1.0, dt * _c.relax * (0.45 if wild else 0.7)) - slope * pull * dt
		v = clampf(v, 0.05, 13.0 if wild else 6.5)
		v = minf(v, sqrt(2.0 * 1.2 * maxf(0.0, _goal - _s[i])) + 0.12)
		_v[i] = v
		_s[i] = minf(_goal, _s[i] + v * dt)
		if slope < -0.35:
			arms_up = true
			if not _down[i]:
				_down[i] = true
				if id in ["flume", "mouse", "bob", "pyramid", "oasis", "ape", "falls", "storm", "moby", "subs", "trex", "lavaboat", "slimetub", "ghosttrain", "toytrain", "cocoaride"] and rider_count() > 0:
					Sfx.on("scream" if slope < -0.6 else "woo", _cars[i], 0.7)
		elif _down[i] and slope > -0.12:
			_down[i] = false
			if id in ["flume", "raft", "oasis", "falls"]:
				Fx.burst(park, _cars[i].global_position + Vector3.UP * 0.4, "splash", (1.6 if id in ["flume", "falls"] else 0.8))
				Sfx.at("dunk" if id in ["flume", "falls"] else "splash", _cars[i].global_position, 0.85 if id in ["flume", "falls"] else 0.4)
				if rider_count() > 2 and randf() < 0.6:
					Sfx.on("kidslaugh", _cars[i], 0.6)
	if id == "raft":
		for i in _spin.size():
			_spin[i].rotation.y += dt * _v[i] * 0.16 * (1.0 if i % 2 == 0 else -1.0) * float(_s[i] < _goal)
			_spin[i].rotation.z = sin(Game.gtime * 1.4 + i) * 0.025
	elif id == "mouse":
		for i in _spin.size():
			var t := _path.turn(_c.at - i * step + _s[i] + 0.3)
			_spin[i].rotation.y = lerp_angle(_spin[i].rotation.y, -clampf(t * 0.4, -0.25, 0.25), minf(1.0, dt * 5.0))
	elif id == "storm":
		_thunder(dt)
	elif id == "splash":
		_spray(dt)
	_place()


## Ab und zu zuckt unter einer Wolke ein Blitz, kurz darauf grummelt es leise.
func _thunder(dt: float) -> void:
	_next -= dt
	for i in _bolts.size():
		_bolts[i].visible = _next < 0.0 and int(run_t * 0.31) % _bolts.size() == i and fmod(-_next, 0.22) < 0.13
	if _next < -0.42:
		_next = randf_range(3.0, 5.5)
		Sfx.at("thunder", global_position, 0.22)


## Wasserkanonen. Der Spieler spritzt selbst und kann Zielscheiben treffen.
func _spray(dt: float) -> void:
	_hit -= dt
	for i in _jets.size():
		var mine := player_seat >= 0 and player_seat / 2 == i
		for g in 2:
			if riders[i * 2 + g] != null and riders[i * 2 + g].is_player:
				mine = true
		var on := fmod(Game.gtime + i * 1.3, 4.0) < 1.6 and (riders[i * 2] != null or riders[i * 2 + 1] != null)
		if mine:
			on = drive.length() > 0.2
			if on and _hit <= 0.0:
				for t: Vector3 in TARGETS:
					var d := t - _cars[i].position
					if Vector2(d.x, d.z).length() < 4.0 and _cars[i].basis.z.dot(Vector3(d.x, 0, d.z).normalized()) > 0.55:
						_hit = 1.2
						hits += 1
						Game.count_stat("targets")
						Fx.burst(park, global_transform * t, "stars")
						Fx.burst(park, global_transform * t, "splash", 0.8)
						Sfx.at("splash", global_position, 0.6)
						Game.toast.emit(Loc.f("Treffer! Das sind %d.", hits), "target")
						break
		_jets[i].emitting = on


func _finished() -> bool:
	if run_t > 150.0:
		return true
	for i in (_s.size() if _c.gap > 0.0 else 1):
		if _s[i] < _goal - 0.001:
			return false
	return true


func _idle(dt: float) -> void:
	if not _flow.is_empty() or id in ["croc", "turtles", "subs"]:
		_place()
	if not _jets.is_empty():
		for j in _jets:
			j.emitting = false
		_place()
	_go = move_toward(_go, 0.0, dt * 2.0)
	for b in _bolts:
		b.visible = false
	if id == "drake":
		_place()
	if state == LOAD:
		for i in _s.size():
			_s[i] = 0.0
	for b in _spin:
		b.rotation.z = lerpf(b.rotation.z, 0.0, minf(1.0, dt * 4.0))
		if id == "mouse":
			b.rotation.y = lerpf(b.rotation.y, 0.0, minf(1.0, dt * 4.0))


# --- Speichern ---------------------------------------------------------------------------

func to_dict() -> Dictionary:
	var d := super()
	if extra and not extra.points.is_empty():
		d["pts"] = extra.points.map(func(q: Dictionary) -> Array: return [q.p.x, q.p.y, q.p.z, 2])      # 2: seit die Bahn hinten offen ist
		d["paid"] = extra.paid
	return d


func from_dict(d: Dictionary) -> void:
	super(d)
	if d.has("pts") and TrackExtra.fits(id):
		own_track()
		extra.points = []
		for q: Array in d.pts:
			extra.points.push_back({"p": Vector3(q[0], q[1], q[2]), "loop": false})
		TrackExtra.turned(extra.points, d.pts)
		extra.paid = int(d.get("paid", 0))
