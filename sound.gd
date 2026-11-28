extends RefCounted

const Settings := preload("res://settings.gd")

static var _cache := {}


static func _make(samples: PackedFloat32Array, looped := false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var v := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		var u := v & 0xFFFF
		data[i * 2] = u & 0xFF
		data[i * 2 + 1] = (u >> 8) & 0xFF
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.stereo = false
	w.data = data
	if looped:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = samples.size()
	return w


static func blip() -> AudioStreamWAV:
	if _cache.has("blip"):
		return _cache["blip"]
	var n := 1200
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := 1.0 - float(i) / n
		s[i] = sin(TAU * 640.0 * t) * env * env * 0.22
	_cache["blip"] = _make(s)
	return _cache["blip"]


static func step() -> AudioStreamWAV:
	if _cache.has("step"):
		return _cache["step"]
	var n := 2000
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := pow(1.0 - float(i) / n, 3.0)
		s[i] = (randf() * 2.0 - 1.0) * env * 0.09 + sin(TAU * 72.0 * t) * env * 0.08
	_cache["step"] = _make(s)
	return _cache["step"]


static func jump() -> AudioStreamWAV:
	if _cache.has("jump"):
		return _cache["jump"]
	var n := 3000
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var p := float(i) / n
		phase += TAU * (220.0 + 260.0 * p) / 22050.0
		s[i] = sin(phase) * (1.0 - p) * 0.14
	_cache["jump"] = _make(s)
	return _cache["jump"]


static func pickup() -> AudioStreamWAV:
	if _cache.has("pickup"):
		return _cache["pickup"]
	var n := 7717
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var p := float(i) / n
		var f := 880.0 if p < 0.5 else 1320.0
		phase += TAU * f / 22050.0
		s[i] = sin(phase) * (1.0 - p) * (1.0 - p) * 0.18
	_cache["pickup"] = _make(s)
	return _cache["pickup"]


static func bell() -> AudioStreamWAV:
	if _cache.has("bell"):
		return _cache["bell"]
	var n := 19845
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := exp(-3.0 * t)
		s[i] = (sin(TAU * 880.0 * t) * 0.18 + sin(TAU * 1320.0 * t) * 0.1 + sin(TAU * 1760.0 * t) * 0.06) * env
	_cache["bell"] = _make(s)
	return _cache["bell"]


static func sting() -> AudioStreamWAV:
	if _cache.has("sting"):
		return _cache["sting"]
	var n := 17640
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var p := float(i) / n
		phase += TAU * (150.0 * (1.0 - p) + 40.0) / 22050.0
		s[i] = (sin(phase) * 0.25 + (randf() * 2.0 - 1.0) * 0.05) * (1.0 - p)
	_cache["sting"] = _make(s)
	return _cache["sting"]


static func drone() -> AudioStreamWAV:
	if _cache.has("drone"):
		return _cache["drone"]
	var n := 88200
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		s[i] = sin(TAU * 46.0 * t) * 0.16 + sin(TAU * 69.0 * t) * 0.09
	_cache["drone"] = _make(s, true)
	return _cache["drone"]


static func thunder() -> AudioStreamWAV:
	if _cache.has("thunder"):
		return _cache["thunder"]
	var n := 40000
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / 22050.0
		phase += TAU * (34.0 + sin(TAU * 0.7 * t) * 6.0) / 22050.0
		var env := exp(-1.4 * t) * (1.0 + 0.4 * sin(TAU * 3.0 * t))
		s[i] = (sin(phase) * 0.4 + (randf() * 2.0 - 1.0) * 0.25) * env
	_cache["thunder"] = _make(s)
	return _cache["thunder"]


static func tick() -> AudioStreamWAV:
	if _cache.has("tick"):
		return _cache["tick"]
	var n := 900
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := pow(1.0 - float(i) / n, 6.0)
		s[i] = (sin(TAU * 2100.0 * t) * 0.2 + (randf() * 2.0 - 1.0) * 0.1) * env
	_cache["tick"] = _make(s)
	return _cache["tick"]


static func meow() -> AudioStreamWAV:
	if _cache.has("meow"):
		return _cache["meow"]
	var n := 9000
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var p := float(i) / n
		var f := 420.0 + 380.0 * sin(p * PI)
		phase += TAU * f / 22050.0
		var env := sin(p * PI) * (1.0 - p * 0.4)
		s[i] = sin(phase) * env * 0.16
	_cache["meow"] = _make(s)
	return _cache["meow"]


static func heart() -> AudioStreamWAV:
	if _cache.has("heart"):
		return _cache["heart"]
	var n := 5000
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var thump := sin(TAU * 54.0 * t) * exp(-10.0 * t)
		var t2 := maxf(t - 0.12, 0.0)
		var thump2 := sin(TAU * 48.0 * t2) * exp(-14.0 * t2) * 0.7
		s[i] = (thump + thump2) * 0.3
	_cache["heart"] = _make(s)
	return _cache["heart"]


static func creak() -> AudioStreamWAV:
	if _cache.has("creak"):
		return _cache["creak"]
	var n := 18000
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var p := float(i) / n
		var f := 120.0 * (1.0 - p * 0.55) + sin(p * 9.0) * 3.0
		phase += TAU * f / 22050.0
		var env := sin(p * PI)
		s[i] = (sin(phase) * 0.22 + (randf() * 2.0 - 1.0) * 0.03) * env * 0.7
	_cache["creak"] = _make(s)
	return _cache["creak"]


static func drip() -> AudioStreamWAV:
	if _cache.has("drip"):
		return _cache["drip"]
	var n := 12000
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := exp(-30.0 * t)
		var echo_t := maxf(t - 0.16, 0.0)
		var echo := exp(-30.0 * echo_t) * 0.5
		s[i] = sin(TAU * 1500.0 * t) * env * 0.18 + sin(TAU * 1500.0 * echo_t) * echo * 0.18
	_cache["drip"] = _make(s)
	return _cache["drip"]


static func match() -> AudioStreamWAV:
	if _cache.has("match"):
		return _cache["match"]
	var n := 7000
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / 22050.0
		var env := exp(-9.0 * t)
		s[i] = ((randf() * 2.0 - 1.0) * 0.5 + sin(TAU * 4200.0 * t) * 0.2) * env * 0.35
	_cache["match"] = _make(s)
	return _cache["match"]


static func play(parent: Node, stream: AudioStreamWAV, volume_db := 0.0, pitch := 1.0) -> void:
	if not Settings.sound_on or DisplayServer.get_name() == "headless":
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db + Settings.volume_db()
	p.pitch_scale = pitch
	parent.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


static func play_2d(parent: Node, stream: AudioStreamWAV, pos: Vector2, volume_db := 0.0, pitch := 1.0) -> void:
	if not Settings.sound_on or DisplayServer.get_name() == "headless":
		return
	var p := AudioStreamPlayer2D.new()
	p.stream = stream
	p.volume_db = volume_db + Settings.volume_db()
	p.pitch_scale = pitch
	p.position = pos
	p.max_distance = 320.0
	p.attenuation = 1.4
	parent.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
