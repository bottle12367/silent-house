extends "res://game_base.gd"

const SPAWN := Vector2(24, 152)
const DOOR_POS := Vector2(596, 148)

const WALLS := [
	Rect2(0, 0, 640, 8),
	Rect2(0, 160, 552, 20),
	Rect2(608, 160, 32, 20),
	Rect2(0, 96, 150, 6),
	Rect2(200, 96, 120, 6),
	Rect2(320, 96, 312, 6),
]

const STAIRS := [
	Rect2(150, 146, 24, 5),
	Rect2(158, 130, 24, 5),
	Rect2(166, 114, 24, 5),
	Rect2(174, 98, 24, 5),
	Rect2(560, 300, 28, 5),
	Rect2(560, 270, 28, 5),
	Rect2(560, 240, 28, 5),
	Rect2(560, 210, 28, 5),
	Rect2(560, 180, 28, 5),
]

const NOTE_DATA := [
	{"pos": Vector2(48, 148), "text": "«Я не помню, как здесь оказался. На часах 03:17 — они стоят уже давно.»"},
	{"pos": Vector2(120, 84), "text": "«На фото — двое. Лицо второго стёрто. Я уверен: в доме я один.»"},
	{"pos": Vector2(270, 84), "text": "«Дверь открывается тому, кто вспомнил. Кажется, я вспомнил. Наверное.»"},
	{"pos": Vector2(430, 148), "text": "«В дальнем коридоре пахнет мокрой землёй. Откуда здесь земля?»"},
	{"pos": Vector2(520, 148), "text": "«Наверху кто-то ходит. Я слышу шаги прямо над собой.»"},
	{"pos": Vector2(150, 330), "text": "«Под домом пусто. Совсем пусто. Здесь даже эхо не отзывается.»"},
]

const SECRET_NOTE := {
	"pos": Vector2(30, 74),
	"text": "«Во сне я слышу, как кто-то считает двери. Раз, два, три… На четвёртой я просыпаюсь.»",
}

const SYMBOL_POS := [Vector2(95, 72), Vector2(170, 64), Vector2(250, 58)]
const MATCH_POS := Vector2(92, 145)
const BATTERY_POS := [Vector2(268, 92), Vector2(145, 156)]
const BOX_POS := Vector2(132, 156)
const FUSE_POS := Vector2(270, 152)

const WHISPERS := [
	"Не оборачивайся.",
	"Ты слышишь это тоже?",
	"Свет не спасёт.",
	"Оно помнит тебя.",
	"Дом дышит.",
]

const ENTITY_SPAWNS := [
	Vector2(40, 60),
	Vector2(90, 120),
	Vector2(150, 60),
	Vector2(250, 120),
	Vector2(290, 60),
	Vector2(60, 120),
	Vector2(220, 80),
	Vector2(180, 140),
	Vector2(380, 60),
	Vector2(470, 120),
	Vector2(560, 60),
	Vector2(600, 140),
]

const CHASE_TIME := 4.0
const LURK_TIME := 1.3
const WAIT_TIME := 3.0
const VANISH_TIME := 0.55
const CHASE_SPEED := 30.0
const LIT_SPEED := 18.0
const VANISH_SPEED := 120.0
const NORMAL_DARK := Color(0.30, 0.29, 0.35)
const CHASE_DARK := Color(0.38, 0.26, 0.27)

enum EntityState { HIDDEN, WAIT, LURK, CHASE, VANISH }

var notes: Array = []
var read_count := 0
var ending := false
var caught := false
var entity
var entity_active := false
var entity_state: int = EntityState.HIDDEN
var state_timer := 0.0
var vanish_target := Vector2.ZERO
var candle_lights: Array = []
var secret_note = null
var rain_drops: Array = []
var pendulum: Sprite2D
var storm_cd := 12.0
var tick_cd := 2.0
var cat_cd := 20.0
var cat: Sprite2D
var door_spr: Sprite2D
var wardrobe_pos := Vector2(262, 81)
var hiding := false
var matchbox: Sprite2D
var matches := 0
var battery_items: Array = []
var symbols: Array = []
var found_symbols := 0
var clock_hand: Sprite2D
var curtain: Sprite2D
var storm_shadow: Sprite2D
var mirror_told := false
var creak_cd := 8.0
var box_pos := BOX_POS
var fuse_pos := FUSE_POS
var power_on := false
var power_light: PointLight2D
var hide_kind := ""
var confuse_timer := 0.0
var extra_wait := 0.0
var light_warned := false
var entity_spr: Sprite2D


func _ready() -> void:
	map_name = "ДОМ"
	map_width = 640
	map_height = 360
	setup_input()
	build_background()
	bg.modulate = Color(1.25, 0.95, 0.72)
	var right_bg := Sprite2D.new()
	right_bg.texture = Art.floor_texture(320, 180)
	right_bg.centered = false
	right_bg.position = Vector2(320, 0)
	right_bg.z_index = -9
	right_bg.modulate = Color(0.45, 0.55, 0.95)
	add_child(right_bg)
	build_darkness(NORMAL_DARK)
	for r in WALLS:
		add_structure(r)
	for r in STAIRS:
		add_structure(r, true)
	add_side_wall(Rect2(0, 8, 8, 152))
	add_side_wall(Rect2(632, 8, 8, 152))
	_build_stairs()
	_build_props()
	_build_atmosphere()
	_build_new_props()
	_build_services()
	_build_basement()
	_build_door()
	_build_notes()
	build_player(SPAWN)
	build_camera()
	build_hud("Воспоминания: 0/%d" % NOTE_DATA.size(), "A/D — идти · Shift — бег · Ctrl — тихо · F — фонарь\nSpace — прыжок · E — действие · Esc — пауза")
	_build_entity()
	whisper("03:17. Ты снова здесь.")
	var chime := create_tween()
	for i in 3:
		chime.tween_callback(_chime_bell)
		chime.tween_interval(0.7)


func _chime_bell() -> void:
	Sound.play(self, Sound.bell(), -22.0, 0.65)


func _tick(delta: float) -> void:
	_update_entity(delta)
	_update_prompt()
	_update_atmosphere(delta)
	for c in candle_lights:
		var light: PointLight2D = c["light"]
		if not c["lit"]:
			light.energy = 0.0
			continue
		var phase: float = c["phase"]
		var base: float = c["base"]
		light.energy = base + sin(time * 6.5 + phase) * 0.1 + randf() * 0.04
	if entity_active and not ending and not caught and not text_open:
		whisper_cd -= delta
		if whisper_cd <= 0.0:
			whisper(WHISPERS.pick_random())
	if entity.visible:
		entity.scale = Vector2.ONE * (1.0 + sin(time * 3.0) * 0.03)


func _action(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return
	if ending or caught:
		return
	if hiding:
		_toggle_hide()
		return
	var note = _nearest_note()
	if note != null:
		_open_note(note)
	elif _near_fuse():
		_toggle_power()
	elif player.position.distance_to(DOOR_POS) < 26.0:
		_try_door()
	elif _near_matchbox():
		_pick_matches()
	elif _nearest_battery_index() >= 0:
		_take_battery(_nearest_battery_index())
	elif _near_candle_index() >= 0:
		_light_candle(_near_candle_index())
	elif _near_symbol_index() >= 0:
		_read_symbol(_near_symbol_index())
	elif _near_box():
		_enter_hide("box")
	elif _near_wardrobe():
		_toggle_hide()


func _build_stairs() -> void:
	for r in STAIRS:
		var spr := Sprite2D.new()
		spr.texture = SideArt.stair_texture()
		spr.position = r.get_center()
		spr.z_index = 1
		add_child(spr)
	var rail := Sprite2D.new()
	rail.texture = SideArt.rail_texture()
	rail.position = Vector2(174, 116)
	rail.z_index = 1
	add_child(rail)


func _build_props() -> void:
	_add_prop(SideArt.rug_texture(), Vector2(50, 158))
	_add_prop(SideArt.table_texture(), Vector2(90, 154))
	_add_prop(SideArt.chair_texture(), Vector2(116, 154))
	_add_prop(SideArt.sofa_texture(), Vector2(240, 152))
	_add_prop(SideArt.stool_texture(), Vector2(210, 156))
	_add_prop(SideArt.rug_texture(), Vector2(230, 94))
	_add_prop(SideArt.shelf_texture(), Vector2(30, 82))
	_add_prop(SideArt.plant_texture(), Vector2(52, 87))
	_add_prop(Art.painting_texture(), Vector2(60, 70))
	_add_prop(Art.clock_texture(), Vector2(200, 80))
	_add_prop(Art.mirror_texture(), Vector2(280, 76))
	_add_prop(SideArt.rug_texture(), Vector2(430, 158))
	_add_prop(SideArt.sofa_texture(), Vector2(510, 152))
	_add_prop(SideArt.shelf_texture(), Vector2(370, 82))
	_add_prop(SideArt.plant_texture(), Vector2(600, 87))
	_add_prop(SideArt.table_texture(), Vector2(560, 154))
	_add_prop(SideArt.chair_texture(), Vector2(586, 154))
	_add_candle(Vector2(430, 150))
	_add_candle(Vector2(595, 150))
	_add_prop(SideArt.rug_texture(), Vector2(430, 158))
	_add_prop(SideArt.shelf_texture(), Vector2(360, 150))
	_add_prop(Art.painting_texture(), Vector2(500, 112))
	_add_prop(SideArt.stool_texture(), Vector2(470, 156))
	_add_prop(Art.bookshelf_texture(), Vector2(610, 150))
	_add_candle(Vector2(430, 150))
	_add_candle(Vector2(560, 146))
	_add_candle(Vector2(74, 155))
	_add_candle(Vector2(250, 91))


func _add_prop(tex: Texture2D, pos: Vector2) -> void:
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.position = pos
	spr.z_index = 1
	add_child(spr)


func _build_services() -> void:
	var box := Sprite2D.new()
	box.texture = SideArt.box_texture()
	box.position = box_pos
	box.modulate = Color(1.45, 1.4, 1.3)
	box.z_index = 1
	add_child(box)
	var fuse := Sprite2D.new()
	fuse.texture = SideArt.fuse_texture()
	fuse.position = fuse_pos
	fuse.modulate = Color(1.4, 1.45, 1.6)
	fuse.z_index = 1
	add_child(fuse)
	power_light = PointLight2D.new()
	power_light.texture = Art.radial_texture(128)
	power_light.texture_scale = 5.0
	power_light.energy = 0.0
	power_light.color = Color(1.0, 0.86, 0.72)
	power_light.position = Vector2(160, 70)
	add_child(power_light)


func _near_fuse() -> bool:
	return player.position.distance_to(fuse_pos) < 20.0


func _near_box() -> bool:
	return player.position.distance_to(box_pos) < 20.0


func _toggle_power() -> void:
	power_on = not power_on
	power_light.energy = 1.0 if power_on else 0.0
	if power_on:
		whisper("Щиток щёлкнул. Свет залил дом.")
		Sound.play(self, Sound.blip(), -12.0, 0.5)
		if Settings.unlock("electrician"):
			toast("Достижение: электрик")
	else:
		whisper("Свет погас.")
		Sound.play(self, Sound.blip(), -20.0, 0.8)
	if entity_state != EntityState.CHASE:
		tint(_ambient_tint())


func _ambient_tint() -> Color:
	return Color(0.86, 0.8, 0.74) if power_on else NORMAL_DARK


func _chase_tint() -> Color:
	return Color(0.7, 0.56, 0.5) if power_on else CHASE_DARK


func _build_atmosphere() -> void:
	var win := Sprite2D.new()
	win.texture = SideArt.window_texture()
	win.position = Vector2(22, 46)
	win.z_index = 1
	add_child(win)
	for i in 9:
		var drop := Sprite2D.new()
		drop.texture = Art.dust_texture()
		drop.scale = Vector2(1, 3)
		drop.modulate = Color(0.55, 0.65, 0.9, 0.75)
		drop.position = Vector2(randf_range(13.0, 31.0), randf_range(38.0, 54.0))
		drop.z_index = 2
		add_child(drop)
		rain_drops.append(drop)
	pendulum = Sprite2D.new()
	pendulum.texture = SideArt.pendulum_texture()
	pendulum.position = Vector2(200, 86)
	pendulum.offset = Vector2(0, 7)
	pendulum.z_index = 1
	add_child(pendulum)


func _update_atmosphere(delta: float) -> void:
	for drop in rain_drops:
		var spr: Sprite2D = drop
		spr.position.y += 34.0 * delta
		if spr.position.y > 55.0:
			spr.position.y = 38.0
			spr.position.x = randf_range(13.0, 31.0)
	if pendulum:
		pendulum.rotation = sin(time * 2.4) * 0.32
	tick_cd -= delta
	if tick_cd <= 0.0:
		tick_cd = 2.0
		Sound.play(self, Sound.tick(), -28.0)
	storm_cd -= delta
	if storm_cd <= 0.0:
		storm_cd = randf_range(16.0, 30.0)
		flash(0.3, 0.35)
		Sound.play(self, Sound.thunder(), -15.0)
		storm_shadow.position.x = randf_range(17.0, 27.0)
		storm_shadow.modulate.a = 0.95
		storm_shadow.visible = true
		var stw := create_tween()
		stw.tween_interval(0.25)
		stw.tween_property(storm_shadow, "modulate:a", 0.0, 0.35)
		stw.tween_callback(_hide_shadow)
	cat_cd -= delta
	if cat_cd <= 0.0:
		cat_cd = randf_range(22.0, 40.0)
		_run_cat()
	if curtain:
		curtain.rotation = sin(time * 1.6) * 0.06
	if clock_hand:
		clock_hand.rotation = time * 0.08
	if not mirror_told and player.position.distance_to(Vector2(280, 80)) < 24.0:
		mirror_told = true
		whisper("В отражении кто-то стоит за твоей спиной.")
	creak_cd -= delta
	if creak_cd <= 0.0:
		creak_cd = randf_range(8.0, 16.0)
		Sound.play(self, Sound.creak(), -24.0, randf_range(0.7, 1.1))


func _build_new_props() -> void:
	var wardrobe := Sprite2D.new()
	wardrobe.texture = SideArt.wardrobe_texture()
	wardrobe.position = wardrobe_pos
	wardrobe.z_index = 1
	add_child(wardrobe)

	matchbox = Sprite2D.new()
	matchbox.texture = SideArt.matchbox_texture()
	matchbox.position = MATCH_POS
	matchbox.z_index = 2
	add_child(matchbox)

	for pos in BATTERY_POS:
		var b := Sprite2D.new()
		b.texture = SideArt.battery_texture()
		b.position = pos
		b.z_index = 2
		var glow := PointLight2D.new()
		glow.texture = Art.radial_texture(64)
		glow.texture_scale = 0.22
		glow.energy = 0.4
		glow.color = Color(0.6, 1.0, 0.7)
		b.add_child(glow)
		add_child(b)
		battery_items.append(b)

	for i in SYMBOL_POS.size():
		var s := Sprite2D.new()
		s.texture = Art.symbol_texture(i)
		s.position = SYMBOL_POS[i]
		s.z_index = 2
		s.modulate = Color(1.3, 1.2, 1.5, 0.85)
		add_child(s)
		symbols.append({"pos": SYMBOL_POS[i], "spr": s, "found": false})

	curtain = Sprite2D.new()
	curtain.texture = SideArt.curtain_texture()
	curtain.position = Vector2(36, 50)
	curtain.offset = Vector2(0, -14)
	curtain.z_index = 1
	add_child(curtain)

	clock_hand = Sprite2D.new()
	clock_hand.texture = Art.dust_texture()
	clock_hand.scale = Vector2(1, 4)
	clock_hand.offset = Vector2(0, -2)
	clock_hand.position = Vector2(200, 80)
	clock_hand.z_index = 2
	add_child(clock_hand)

	storm_shadow = Sprite2D.new()
	storm_shadow.texture = SideArt.entity_sprite().texture
	storm_shadow.scale = Vector2(0.4, 0.4)
	storm_shadow.modulate = Color(0.15, 0.15, 0.22, 0.95)
	storm_shadow.position = Vector2(22, 46)
	storm_shadow.z_index = 2
	storm_shadow.visible = false
	add_child(storm_shadow)


func _update_hud() -> void:
	var text := "Воспоминания: %d/%d" % [read_count, notes.size()]
	if matches > 0:
		text += " · спички %d" % matches
	hud.text = text


func _near(pos: Vector2, radius := 20.0) -> bool:
	return player.position.distance_to(pos) < radius


func _near_wardrobe() -> bool:
	return absf(player.position.x - wardrobe_pos.x) < 16.0 and absf(player.position.y + 7.0 - 96.0) < 9.0


func _near_matchbox() -> bool:
	return matchbox != null and _near(MATCH_POS, 20.0)


func _nearest_battery_index() -> int:
	for i in battery_items.size():
		if battery_items[i] != null and _near(battery_items[i].position, 18.0):
			return i
	return -1


func _near_candle_index() -> int:
	for i in candle_lights.size():
		var c: Dictionary = candle_lights[i]
		if not c["lit"] and _near(c["pos"], 24.0):
			return i
	return -1


func _near_symbol_index() -> int:
	for i in symbols.size():
		var s: Dictionary = symbols[i]
		if not s["found"] and _near(s["pos"], 22.0):
			return i
	return -1


func _pick_matches() -> void:
	matches = 5
	matchbox.queue_free()
	matchbox = null
	Sound.play(self, Sound.pickup(), -14.0)
	toast("Спички: 5")
	_update_hud()


func _take_battery(idx: int) -> void:
	var spr: Sprite2D = battery_items[idx]
	spr.queue_free()
	battery_items.remove_at(idx)
	pick_battery()


func _light_candle(idx: int) -> void:
	var c: Dictionary = candle_lights[idx]
	if matches <= 0:
		whisper("Нужны спички.")
		Sound.play(self, Sound.blip(), -20.0, 0.6)
		return
	matches -= 1
	c["lit"] = true
	var spr: Sprite2D = c["sprite"]
	spr.modulate = Color(1, 1, 1)
	Sound.play(self, Sound.match(), -14.0)
	whisper("Свеча зажжена.")
	_update_hud()


func _read_symbol(idx: int) -> void:
	var data: Dictionary = symbols[idx]
	data["found"] = true
	found_symbols += 1
	var spr: Sprite2D = data["spr"]
	spr.modulate = Color(1.5, 1.4, 1.7)
	Sound.play(self, Sound.blip(), -16.0, 0.8)
	if found_symbols >= symbols.size():
		whisper("Три знака сложились: НЕ ОБОРАЧИВАЙСЯ.")
		if Settings.unlock("symbols"):
			toast("Достижение: все символы")
	else:
		whisper("Символ %d из 3." % found_symbols)


func _toggle_hide() -> void:
	if hiding:
		hiding = false
		if hide_kind == "box":
			player.position = box_pos + Vector2(0, -12)
		hide_kind = ""
		player.frozen = false
		player.modulate.a = 1.0
		Sound.play(self, Sound.creak(), -20.0, 1.3)
		prompt.text = ""
		return
	_enter_hide("wardrobe")


func _enter_hide(kind: String) -> void:
	if hiding:
		return
	hiding = true
	hide_kind = kind
	player.frozen = true
	player.crouching = false
	player.running = false
	player.velocity = Vector2.ZERO
	if kind == "box":
		player.position = box_pos + Vector2(0, -2)
		player.modulate.a = 0.0
		whisper("Ты в коробке. Не шевелись. Ctrl здесь не работает.")
		Sound.play(self, Sound.creak(), -20.0, 0.8)
		if Settings.unlock("boxed"):
			toast("Достижение: в коробке")
	else:
		player.position = Vector2(wardrobe_pos.x, 89.0)
		player.modulate.a = 0.25
		whisper("Ты в шкафу. Не дыши.")
		Sound.play(self, Sound.creak(), -20.0, 1.25)
	if Settings.unlock("shadow_hide"):
		toast("Достижение: спрятался от тени")
	if entity_state == EntityState.CHASE:
		_start_vanish()


func _hide_shadow() -> void:
	storm_shadow.visible = false
	storm_shadow.modulate.a = 0.95


func _run_cat() -> void:
	if cat != null:
		return
	cat = Sprite2D.new()
	cat.texture = SideArt.cat_texture()
	cat.position = Vector2(2, 156)
	cat.z_index = 2
	add_child(cat)
	Sound.play(self, Sound.meow(), -16.0, randf_range(0.9, 1.1))
	var tw := create_tween()
	tw.tween_property(cat, "position:x", 322.0, 3.0)
	tw.tween_callback(_clear_cat)


func _clear_cat() -> void:
	if cat:
		cat.queue_free()
	cat = null


func _add_candle(pos: Vector2) -> void:
	var spr := Sprite2D.new()
	spr.texture = Art.candle_texture()
	spr.position = pos
	spr.z_index = 1
	spr.modulate = Color(0.55, 0.55, 0.6)
	add_child(spr)
	var light := PointLight2D.new()
	light.texture = Art.radial_texture(64)
	light.texture_scale = 0.4
	light.energy = 0.0
	light.color = Color(1.0, 0.72, 0.42)
	light.position = pos + Vector2(0, -3)
	add_child(light)
	candle_lights.append({"light": light, "phase": randf() * TAU, "base": 0.55, "pos": pos, "lit": false, "sprite": spr})


func _build_basement() -> void:
	add_structure(Rect2(0, 336, 640, 8))
	add_side_wall(Rect2(0, 168, 8, 168))
	add_side_wall(Rect2(632, 168, 8, 168))
	var back := Sprite2D.new()
	back.texture = Art.floor_texture(640, 180)
	back.centered = false
	back.position = Vector2(0, 180)
	back.z_index = -10
	back.modulate = Color(0.35, 0.4, 0.6)
	add_child(back)
	_add_prop(SideArt.shelf_texture(), Vector2(60, 326))
	_add_prop(Art.bookshelf_texture(), Vector2(460, 326))
	_add_prop(SideArt.table_texture(), Vector2(300, 330))
	_add_prop(SideArt.plant_texture(), Vector2(380, 326))
	_add_candle(Vector2(300, 322))
	_add_candle(Vector2(180, 326))
	_add_prop(SideArt.rug_texture(), Vector2(110, 334))
	_add_prop(SideArt.sofa_texture(), Vector2(210, 328))
	_add_prop(SideArt.chair_texture(), Vector2(250, 330))
	_add_prop(SideArt.stool_texture(), Vector2(420, 332))
	_add_prop(SideArt.table_texture(), Vector2(500, 330))
	_add_prop(SideArt.shelf_texture(), Vector2(580, 326))
	_add_prop(SideArt.plant_texture(), Vector2(620, 326))
	_add_prop(Art.painting_texture(), Vector2(300, 308))
	var egg := Label.new()
	egg.text = "67"
	egg.position = Vector2(24, 300)
	egg.size = Vector2(80, 30)
	egg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	egg.add_theme_font_override("font", Art.crisp_font())
	egg.add_theme_font_size_override("font_size", 24)
	egg.add_theme_color_override("font_color", Color8(226, 96, 82))
	egg.z_index = 2
	add_child(egg)


func _build_door() -> void:
	door_spr = Sprite2D.new()
	door_spr.texture = SideArt.door_texture()
	door_spr.centered = false
	door_spr.position = Vector2(DOOR_POS.x - 8, DOOR_POS.y - 12)
	door_spr.z_index = 2
	add_child(door_spr)


func _build_notes() -> void:
	for data in NOTE_DATA:
		var item: Dictionary = data.duplicate()
		item["read"] = false
		var spr := SideArt.note_sprite()
		spr.position = item["pos"]
		spr.z_index = 2
		var glow := PointLight2D.new()
		glow.texture = Art.radial_texture(64)
		glow.texture_scale = 0.3
		glow.energy = 0.55
		glow.color = Color(1.0, 0.85, 0.55)
		spr.add_child(glow)
		add_child(spr)
		item["sprite"] = spr
		notes.append(item)
	secret_note = SECRET_NOTE.duplicate()
	secret_note["read"] = false
	secret_note["secret"] = true
	var secret_spr := SideArt.note_sprite()
	secret_spr.position = secret_note["pos"]
	secret_spr.z_index = 2
	secret_spr.modulate = Color(1.25, 0.8, 0.9)
	var secret_glow := PointLight2D.new()
	secret_glow.texture = Art.radial_texture(64)
	secret_glow.texture_scale = 0.34
	secret_glow.energy = 0.6
	secret_glow.color = Color(1.0, 0.55, 0.7)
	secret_spr.add_child(secret_glow)
	add_child(secret_spr)
	secret_note["sprite"] = secret_spr


func _build_entity() -> void:
	entity = Node2D.new()
	entity.position = ENTITY_SPAWNS[0]
	var spr := SideArt.entity_sprite()
	spr.z_index = 6
	entity.add_child(spr)
	entity_spr = spr
	var glow := PointLight2D.new()
	glow.texture = Art.radial_texture(64)
	glow.texture_scale = 0.45
	glow.energy = 0.55
	glow.color = Color(0.9, 0.22, 0.28)
	entity.add_child(glow)
	entity.visible = false
	add_child(entity)


func _nearest_note():
	var best = null
	var best_dist := 22.0
	for note in notes:
		if note["read"]:
			continue
		var d: float = player.position.distance_to(note["pos"])
		if d < best_dist:
			best_dist = d
			best = note
	if secret_note != null and not secret_note["read"]:
		var ds: float = player.position.distance_to(secret_note["pos"])
		if ds < best_dist:
			best = secret_note
	return best


func _update_prompt() -> void:
	if text_open or ending or caught:
		prompt.text = ""
		return
	if hiding:
		prompt.text = "E — выйти"
		return
	if _nearest_note() != null:
		prompt.text = "E — прочитать"
	elif _near_fuse():
		prompt.text = "E — выключить свет" if power_on else "E — включить щиток"
	elif player.position.distance_to(DOOR_POS) < 26.0:
		if read_count >= notes.size():
			prompt.text = "E — открыть дверь"
		else:
			prompt.text = "E — дверь закрыта (%d/%d)" % [read_count, notes.size()]
	elif _near_matchbox():
		prompt.text = "E — взять спички"
	elif _nearest_battery_index() >= 0:
		prompt.text = "E — взять батарейку"
	elif _near_candle_index() >= 0:
		prompt.text = "E — зажечь свечу"
	elif _near_symbol_index() >= 0:
		prompt.text = "E — осмотреть символ"
	elif _near_box():
		prompt.text = "E — залезть в коробку"
	elif _near_wardrobe():
		prompt.text = "E — спрятаться"
	else:
		prompt.text = ""


func _open_note(note: Dictionary) -> void:
	note["read"] = true
	var spr: Sprite2D = note["sprite"]
	spr.modulate = Color(1, 1, 1, 0.35)
	Sound.play(self, Sound.pickup(), -14.0)
	if note.get("secret", false):
		open_text(note["text"])
		if Settings.unlock("all_notes"):
			toast("Достижение: все записки найдены")
		whisper("Этот сон ты ещё не видел.")
		return
	read_count += 1
	_update_hud()
	open_text(note["text"])
	if read_count == 1:
		entity_active = true
		entity.visible = false
		entity_state = EntityState.WAIT
		state_timer = 1.0
		whisper("Ты не один в этом доме.")
	elif read_count == notes.size():
		whisper("Дверь. Пора.")


func _try_door() -> void:
	if read_count < notes.size():
		Sound.play(self, Sound.blip(), -14.0, 0.6)
		whisper("Дверь не поддаётся. Ты ещё не всё вспомнил.")
		return
	_start_ending()


func _start_ending() -> void:
	ending = true
	player.frozen = true
	prompt.text = ""
	entity.visible = false
	entity_state = EntityState.HIDDEN
	threat = false
	light_glitch = 0.0
	tint(NORMAL_DARK)
	Sound.play(self, Sound.bell(), -16.0)
	Sound.play(self, Sound.creak(), -14.0, 0.85)
	var dt := create_tween()
	dt.tween_property(door_spr, "position:x", door_spr.position.x - 14.0, 0.9)
	var record := Settings.finish("house", run_time)
	var text := "Ты открываешь дверь.\nЗа ней — та же комната.\n\nВремя %s%s" % [Settings.format_time(run_time), " · рекорд" if record else ""]
	var ach := ""
	if hits == 0 and Settings.unlock("untouched"):
		ach += "\nДостижение: нетронутый дом"
	if run_time < 180.0 and Settings.unlock("fast_house"):
		ach += "\nДостижение: быстрее тени"
	await fade(1.0, 1.2)
	message_label.text = text + ach + "\n\nR — заново.  Esc — меню"
	message_label.show()


func _is_lit(pos: Vector2) -> bool:
	var to: Vector2 = pos - player.position
	if absf(to.x) > 92.0 or absf(to.y) > 40.0:
		return false
	return signf(to.x) == player.facing or absf(to.x) < 6.0


func _update_entity(delta: float) -> void:
	if ending or text_open or caught:
		return
	match entity_state:
		EntityState.WAIT:
			state_timer -= delta
			if state_timer <= 0.0:
				_apparition()
		EntityState.LURK:
			state_timer -= delta
			_try_catch()
			if caught:
				return
			if state_timer <= 0.0:
				_start_chase()
		EntityState.CHASE:
			if hiding:
				_start_vanish()
				return
			if _near_lit_candle(entity.position):
				extra_wait = 3.0
				whisper("Тень боится огня.")
				_start_vanish()
				return
			if flashlight.enabled and _is_lit(entity.position):
				extra_wait = 5.0
				whisper("Тень шарахнулась от света.")
				_start_vanish()
				return
			if player.crouching and not player.running and not power_on:
				confuse_timer += delta
				entity.rotation = sin(time * 20.0) * 0.25
				if entity_spr != null:
					entity_spr.flip_h = int(time * 6.0) % 2 == 0
				shake = maxf(shake, 0.5)
				if confuse_timer >= (0.8 if Settings.skin == 2 else 1.1):
					_lose_track()
				return
			if player.crouching and not player.running and power_on and not light_warned:
				light_warned = true
				whisper("Свет выдаёт тебя. Прячься в коробку.")
			confuse_timer = 0.0
			entity.rotation = 0.0
			state_timer -= delta
			_chase_move(delta)
			_try_catch()
			if caught:
				return
			if state_timer <= 0.0:
				_start_vanish()
		EntityState.VANISH:
			state_timer -= delta
			_vanish_move(delta)
			if state_timer <= 0.0:
				_end_vanish()
	_update_vignette()


func _apparition() -> void:
	entity.position = _pick_spawn()
	entity.visible = true
	entity.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(entity, "modulate:a", 0.95, 0.25)
	var flash := PointLight2D.new()
	flash.texture = Art.radial_texture(64)
	flash.texture_scale = 0.9
	flash.energy = 1.8
	flash.color = Color(0.85, 0.9, 1.0)
	flash.position = entity.position
	add_child(flash)
	var ftw := create_tween()
	ftw.tween_property(flash, "energy", 0.0, 0.6)
	ftw.tween_callback(flash.queue_free)
	entity_state = EntityState.LURK
	state_timer = LURK_TIME * (0.7 if Settings.nightmare else 1.0)
	shake = maxf(shake, 1.4)
	whisper(str(["Я здесь.", "Ты слышишь?", "Не смотри."].pick_random()))
	Sound.play(self, Sound.bell(), -20.0, 1.4)


func _near_lit_candle(pos: Vector2) -> bool:
	for c in candle_lights:
		if bool(c["lit"]) and pos.distance_to(c["pos"]) < 34.0:
			return true
	return false


func _pick_spawn() -> Vector2:
	var best: Vector2 = ENTITY_SPAWNS[0]
	var best_score := -1e9
	for spot in ENTITY_SPAWNS:
		var spot_vec: Vector2 = spot
		var d := spot_vec.distance_to(player.position)
		var score := -absf(d - 90.0)
		if _is_lit(spot_vec):
			score -= 1000.0
		if _near_lit_candle(spot_vec):
			score -= 300.0
		if d < 55.0:
			score -= 500.0
		if score > best_score:
			best_score = score
			best = spot_vec
	return best


func _start_chase() -> void:
	entity_state = EntityState.CHASE
	state_timer = CHASE_TIME
	confuse_timer = 0.0
	extra_wait = 0.0
	light_warned = false
	shake = maxf(shake, 1.0)
	threat = true
	light_glitch = 0.3
	tint(_chase_tint())
	whisper(str(["Беги.", "Не оглядывайся.", "Оно рядом."].pick_random()))
	Sound.play(self, Sound.sting(), -12.0)


func _chase_move(delta: float) -> void:
	var to: Vector2 = player.position - entity.position
	var dist := to.length()
	if dist > 1.0:
		var speed: float = LIT_SPEED if _is_lit(entity.position) else CHASE_SPEED
		if Settings.nightmare:
			speed *= 1.5
		entity.position += to / dist * speed * delta
	shake = maxf(shake, 0.7)


func _try_catch() -> void:
	if hiding:
		return
	if entity.position.distance_to(player.position) < 7.0:
		_caught()


func _lose_track() -> void:
	confuse_timer = 0.0
	entity.rotation = 0.0
	extra_wait = 4.0
	whisper("Тень огляделась и ушла.")
	if Settings.unlock("quiet_step"):
		toast("Достижение: тихий шаг")
	Sound.play(self, Sound.blip(), -14.0, 0.6)
	_start_vanish()


func _start_vanish() -> void:
	entity_state = EntityState.VANISH
	state_timer = VANISH_TIME
	vanish_target = _nearest_wall_point(entity.position)
	shake = maxf(shake, 0.8)


func _vanish_move(delta: float) -> void:
	var pos: Vector2 = entity.position
	entity.position = pos.move_toward(vanish_target, VANISH_SPEED * delta)
	entity.modulate.a = clampf(state_timer / VANISH_TIME, 0.0, 1.0)


func _end_vanish() -> void:
	entity.visible = false
	entity.modulate.a = 1.0
	entity.rotation = 0.0
	entity_state = EntityState.WAIT
	state_timer = (WAIT_TIME + extra_wait) * (0.65 if Settings.nightmare else 1.0)
	extra_wait = 0.0
	threat = false
	light_glitch = 0.0
	tint(_ambient_tint())


func _nearest_wall_point(pos: Vector2) -> Vector2:
	var best := Vector2.ZERO
	var best_dist := 1e9
	for r in WALLS:
		var rect: Rect2 = r
		var p: Vector2 = pos.clamp(rect.position, rect.position + rect.size)
		var d := pos.distance_squared_to(p)
		if d < best_dist:
			best_dist = d
			best = p
	return best


func _update_vignette() -> void:
	if entity_state == EntityState.CHASE:
		vignette.modulate.a = 1.0
	elif entity_state == EntityState.VANISH or entity_state == EntityState.LURK:
		vignette.modulate.a = 0.85
	else:
		vignette.modulate.a = 0.55


func _caught() -> void:
	caught = true
	hits += 1
	threat = false
	light_glitch = 0.0
	player.frozen = true
	entity.visible = false
	entity_state = EntityState.HIDDEN
	prompt.text = ""
	shake = 2.4
	tint(NORMAL_DARK)
	Sound.play(self, Sound.sting(), -10.0, 0.8)
	await fade(1.0, 0.9)
	message_label.text = "Оно нашло тебя.\nТы просыпаешься снова."
	message_label.show()
	await get_tree().create_timer(1.6).timeout
	message_label.hide()
	player.position = SPAWN
	await fade(0.0, 0.9)
	player.frozen = false
	caught = false
	entity_state = EntityState.WAIT
	state_timer = 2.5
	entity.modulate.a = 1.0
	whisper("Ты уже был здесь.")
