class_name HouseRide
extends Ride
## Haus mit Innenwelt: Wer selbst mitfährt, kommt durch alle Zimmer, die man gebaut hat (HouseTour).
## Für die übrigen Gäste fährt das Haus wie von außen zu sehen.

const IN := 2.6                    ## bis zur Tür
const OUT := 2.4                   ## von der Tür zurück zum Ausgang

var rooms: Array = []
var tour: HouseTour
var _planned := 0.0                ## Länge der Runde durch die Zimmer, 0: keiner schaut zu


func pace() -> float:
	return CALM[level - 1]


func kind() -> String:
	return "ghost"


func gap() -> float:
	return 2.6


func _init() -> void:
	rooms = HouseRooms.START[kind()].duplicate()
	cam_off = Vector3(0, 1.3, -0.74)
	cam_tilt = -0.17


## Sitz des Spielers oder -1
func guest_of_honour() -> int:
	if player_seat >= 0:
		return player_seat
	return riders.find(park.crowd.player) if park and park.crowd.player else -1


func _start() -> void:
	_planned = 0.0
	if guest_of_honour() >= 0:
		var t := HouseTour.new()
		t.setup(kind(), rooms)
		_planned = t.time
		t.free()
		duration = IN + _planned + OUT
	else:
		duration = _plain_time()


func _plain_time() -> float:
	return def.run + (rooms.size() - 4) * 2.0


func _run(dt: float) -> void:
	if _planned <= 0.0:
		_outside(run_t / duration, dt)
		return
	if guest_of_honour() < 0:          # unterwegs ausgestiegen
		_shut_tour()
		_planned = 0.0
		run_t = duration
		return
	if run_t < IN:
		_way_in(run_t / IN)
	elif run_t < IN + _planned:
		if tour == null:
			tour = HouseTour.new()
			tour.setup(kind(), rooms)
			add_child(tour)
			jumped += 1
			mat.set_shader_parameter("swept", 1.0)      # kein Schnee auf den Wagen
		tour.go(run_t - IN, dt)
		_inside()
	else:
		if tour:
			_shut_tour()
			jumped += 1
		_way_out((run_t - IN - _planned) / OUT)


func tick(dt: float) -> void:
	super(dt)
	if tour and state != RUN:
		_shut_tour()


func _shut_tour() -> void:
	if tour:
		tour.queue_free()
		tour = null
		park.world.inside = {}
		mat.set_shader_parameter("swept", 0.0)


# Bewegungen, die jedes Haus selbst kennt
func _outside(_part: float, _dt: float) -> void:
	pass


func _way_in(_part: float) -> void:
	pass


func _way_out(_part: float) -> void:
	pass


func _inside() -> void:
	pass


# --- Zimmer bauen -----------------------------------------------------------------------------------

func room_price() -> int:
	return HouseRooms.ADD[clampi(rooms.size() - 4, 0, HouseRooms.ADD.size() - 1)]


func set_rooms(l: Array) -> void:
	rooms = HouseRooms.clean(kind(), l)


## Jedes Zimmer mehr macht mehr Spaß
func joy() -> float:
	return super() * (1.0 + (rooms.size() - 4) * 0.07)


func to_dict() -> Dictionary:
	var d := super()
	d["rooms"] = rooms.map(func(k: String) -> int: return HouseRooms.of(kind()).find(k))
	return d


func from_dict(d: Dictionary) -> void:
	super(d)
	set_rooms(HouseRooms.clean(kind(), d.get("rooms")))
