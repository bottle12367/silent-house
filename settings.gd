extends RefCounted

const PATH := "user://silent.cfg"
const TEXT_SCALES := [0.85, 1.0, 1.15, 1.3]
const UI_SCALES := [0.1, 0.3, 0.5, 0.7, 0.9, 1.0]
const VOLUMES := [-8.0, 0.0, 6.0]

static var sound_on := true
static var volume := 1
static var text_scale := 1
static var text_blur := 0
static var ui_scale := 5
static var shake_on := true
static var grain_on := true
static var vignette_on := true
static var fullscreen := false
static var hints_on := true
static var show_noise := true
static var touch_mode := 0
static var nick := ""
static var coins := 0
static var skin := 0
static var owned := {0: true}
static var touch_scale := 1.0
static var touch_pos := {
	"left": Vector2(6, 150),
	"crouch": Vector2(36, 150),
	"right": Vector2(66, 150),
	"interact": Vector2(288, 58),
	"light": Vector2(288, 94),
	"jump": Vector2(288, 132),
}
static var timer_on := true
static var heartbeat_on := true
static var nightmare := false
static var last_map := "house"
static var best := {"house": -1.0, "hotel": -1.0}
static var achievements := {
	"untouched": false,
	"all_notes": false,
	"silent_hotel": false,
	"fast_house": false,
	"shadow_hide": false,
	"symbols": false,
	"electrician": false,
	"boxed": false,
	"quiet_step": false,
}
static var _loaded := false


static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	sound_on = bool(cfg.get_value("settings", "sound_on", true))
	volume = clampi(int(cfg.get_value("settings", "volume", 1)), 0, 2)
	text_scale = clampi(int(cfg.get_value("settings", "text_scale", 1)), 0, TEXT_SCALES.size() - 1)
	text_blur = clampi(int(cfg.get_value("settings", "text_blur", 0)), 0, 100)
	ui_scale = clampi(int(cfg.get_value("settings", "ui_scale", 5)), 0, UI_SCALES.size() - 1)
	shake_on = bool(cfg.get_value("settings", "shake", true))
	grain_on = bool(cfg.get_value("settings", "grain", true))
	vignette_on = bool(cfg.get_value("settings", "vignette", true))
	fullscreen = bool(cfg.get_value("settings", "fullscreen", false))
	hints_on = bool(cfg.get_value("settings", "hints", true))
	show_noise = bool(cfg.get_value("settings", "show_noise", true))
	touch_mode = clampi(int(cfg.get_value("settings", "touch_mode", 0)), 0, 2)
	nick = str(cfg.get_value("settings", "nick", ""))
	coins = int(cfg.get_value("settings", "coins", 0))
	skin = int(cfg.get_value("settings", "skin", 0))
	var owned_raw = cfg.get_value("settings", "owned", {})
	if owned_raw is Dictionary:
		for k in owned_raw:
			owned[int(k)] = bool(owned_raw[k])
	touch_scale = clampf(float(cfg.get_value("settings", "touch_scale", 1.0)), 0.7, 2.0)
	var loaded_pos = cfg.get_value("settings", "touch_pos", touch_pos)
	if loaded_pos is Dictionary:
		for key in touch_pos.keys():
			if loaded_pos.has(key):
				touch_pos[key] = loaded_pos[key]
	timer_on = bool(cfg.get_value("settings", "timer", true))
	heartbeat_on = bool(cfg.get_value("settings", "heartbeat", true))
	nightmare = bool(cfg.get_value("settings", "nightmare", false))
	last_map = str(cfg.get_value("settings", "last_map", "house"))
	for key in best.keys():
		best[key] = float(cfg.get_value("best", key, -1.0))
	for key in achievements.keys():
		achievements[key] = bool(cfg.get_value("achievements", key, false))


static func save_data() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "sound_on", sound_on)
	cfg.set_value("settings", "volume", volume)
	cfg.set_value("settings", "text_scale", text_scale)
	cfg.set_value("settings", "text_blur", text_blur)
	cfg.set_value("settings", "ui_scale", ui_scale)
	cfg.set_value("settings", "shake", shake_on)
	cfg.set_value("settings", "grain", grain_on)
	cfg.set_value("settings", "vignette", vignette_on)
	cfg.set_value("settings", "fullscreen", fullscreen)
	cfg.set_value("settings", "hints", hints_on)
	cfg.set_value("settings", "show_noise", show_noise)
	cfg.set_value("settings", "touch_mode", touch_mode)
	cfg.set_value("settings", "nick", nick)
	cfg.set_value("settings", "coins", coins)
	cfg.set_value("settings", "skin", skin)
	cfg.set_value("settings", "owned", owned)
	cfg.set_value("settings", "touch_scale", touch_scale)
	cfg.set_value("settings", "touch_pos", touch_pos)
	cfg.set_value("settings", "timer", timer_on)
	cfg.set_value("settings", "heartbeat", heartbeat_on)
	cfg.set_value("settings", "nightmare", nightmare)
	cfg.set_value("settings", "last_map", last_map)
	for key in best.keys():
		cfg.set_value("best", key, best[key])
	for key in achievements.keys():
		cfg.set_value("achievements", key, achievements[key])
	cfg.save(PATH)


static func touch_enabled() -> bool:
	if touch_mode == 1:
		return true
	if touch_mode == 2:
		return false
	return DisplayServer.is_touchscreen_available()


static func volume_db() -> float:
	return VOLUMES[clampi(volume, 0, 2)]


static func text_mult() -> float:
	return TEXT_SCALES[clampi(text_scale, 0, TEXT_SCALES.size() - 1)]


static func ui_mult() -> float:
	return UI_SCALES[clampi(ui_scale, 0, UI_SCALES.size() - 1)]


static func reset_progress() -> void:
	best = {"house": -1.0, "hotel": -1.0}
	for key in achievements.keys():
		achievements[key] = false
	save_data()


static func unlock(id: String) -> bool:
	ensure_loaded()
	if bool(achievements.get(id, false)):
		return false
	achievements[id] = true
	coins += 10
	save_data()
	return true


static func finish(run_id: String, seconds: float) -> bool:
	ensure_loaded()
	last_map = run_id
	var prev: float = float(best.get(run_id, -1.0))
	var record := prev < 0.0 or seconds < prev
	if record:
		best[run_id] = seconds
	save_data()
	return record


static func best_text(run_id: String) -> String:
	ensure_loaded()
	var t: float = float(best.get(run_id, -1.0))
	if t < 0.0:
		return "—"
	return format_time(t)


static func shop_items() -> Array:
	return [
		{"id": 0, "name": "ТЕНЬ", "cost": 0, "desc": "без бонусов"},
		{"id": 1, "name": "БЕГУН", "cost": 60, "desc": "бег +15%, стамина экономнее"},
		{"id": 2, "name": "ТИХОХОД", "cost": 80, "desc": "тень теряет след быстрее"},
		{"id": 3, "name": "ЭЛЕКТРИК", "cost": 100, "desc": "фонарь садится на 30% медленнее"},
	]


static func owns(id: int) -> bool:
	return bool(owned.get(id, false))


static func buy_skin(id: int) -> bool:
	for it in shop_items():
		if int(it["id"]) == id:
			if owns(id):
				skin = id
				save_data()
				return true
			if coins >= int(it["cost"]):
				coins -= int(it["cost"])
				owned[id] = true
				skin = id
				save_data()
				return true
	return false


static func add_coins(value: int) -> void:
	coins += value
	save_data()


static func format_time(seconds: float) -> String:
	var s := int(maxf(seconds, 0.0))
	return "%02d:%02d" % [s / 60, s % 60]
