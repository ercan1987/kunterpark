extends Node
## Musik und Geräusche. at() wird mit der Entfernung zur Kamera leiser.

const MUSIC := ["music_waltz", "music_march"]
var music_on := true
var sound_on := true
var listener := Vector3.ZERO
var reach := 40.0
var _pool: Array[AudioStreamPlayer] = []
var _i := 0
var _last := {}
var _music := AudioStreamPlayer.new()
var _crowd := AudioStreamPlayer.new()
var _rumble := AudioStreamPlayer.new()
var _rumble_v := 0.0
var _rain := AudioStreamPlayer.new()
var raining := false
var _track := 0
var _night := false
var _started := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.push_back(p)
	add_child(_music)
	add_child(_crowd)
	add_child(_rumble)
	add_child(_rain)
	_music.finished.connect(_next)


func start() -> void:
	if _started:
		return
	_started = true
	var c: AudioStreamOggVorbis = load("res://assets/audio/crowd.ogg")
	c.loop = true
	_crowd.stream = c
	_crowd.volume_db = -60
	_crowd.play()
	var r: AudioStreamWAV = load("res://assets/audio/rumble.wav")
	r.loop_mode = AudioStreamWAV.LOOP_FORWARD
	r.loop_end = int(r.get_length() * r.mix_rate)
	_rumble.stream = r
	_rumble.volume_db = -60
	_rumble.play()
	var w: AudioStreamWAV = load("res://assets/audio/rain.wav")
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = int(w.get_length() * w.mix_rate)
	_rain.stream = w
	_rain.volume_db = -60
	_rain.play()
	_next()


func _next() -> void:
	if not music_on or not _started:
		return
	_night = Game.day > 0.6 and Game.day < 0.9
	_track += 1
	var n: String = "music_night" if _night else MUSIC[_track % MUSIC.size()]
	_music.stream = load("res://assets/audio/%s.ogg" % n)
	_music.volume_db = -13.0
	_music.play()


func set_music(on: bool) -> void:
	music_on = on
	if on:
		_next()
	else:
		_music.stop()


func set_sound(on: bool) -> void:
	sound_on = on


func ui(name: String, vol := 1.0) -> void:
	_play(name, vol)


func at(name: String, pos: Vector3, vol := 1.0) -> void:
	var d := listener.distance_to(pos)
	var v := vol / (1.0 + pow(d / reach, 2.0) * 3.0)
	if v < 0.05:
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(name, -9999)) < (90 if name == "clack" else 350):
		return
	_last[name] = now
	_play(name, v * 0.7, randf_range(0.93, 1.08))


func rumble(pos: Vector3, speed: float) -> void:
	var d := listener.distance_to(pos)
	_rumble_v = maxf(_rumble_v, clampf(speed / 18.0, 0.0, 1.0) / (1.0 + pow(d / reach, 2.0) * 3.0))


func _play(name: String, vol: float, pitch := 1.0) -> void:
	if not sound_on or vol <= 0.0:
		return
	var p := _pool[_i]
	_i = (_i + 1) % _pool.size()
	p.stream = load("res://assets/audio/%s.wav" % name)
	p.volume_db = linear_to_db(vol) - 4.0
	p.pitch_scale = pitch
	p.play()


func _process(dt: float) -> void:
	if not _started:
		return
	var run := Game.speed > 0.0 and sound_on
	var c := clampf(Game.guests / 90.0, 0.0, 1.0) * clampf(38.0 / reach, 0.25, 1.0) * 0.5 if run else 0.0
	_crowd.volume_db = linear_to_db(maxf(0.001, lerpf(db_to_linear(_crowd.volume_db), c, dt)))
	_rumble.volume_db = linear_to_db(maxf(0.001, lerpf(db_to_linear(_rumble.volume_db), _rumble_v * 0.9 if run else 0.0, minf(1.0, dt * 6.0))))
	_rumble_v = 0.0
	_rain.volume_db = linear_to_db(maxf(0.001, lerpf(db_to_linear(_rain.volume_db), 0.22 if raining and run else 0.0, minf(1.0, dt * 1.5))))
