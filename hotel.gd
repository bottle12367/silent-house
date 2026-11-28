extends "res://game_base.gd"

const FLOORS := [168.0, 136.0, 104.0, 72.0, 40.0]
const ELEVATOR_X := 32.0
const FLOOR_SIGNS := ["11 ЭТАЖ", "12 ЭТАЖ", "14 ЭТАЖ", "15 ЭТАЖ", "16 ЭТАЖ"]
const SPAWN := Vector2(64, 161)
const FOLLOW_TIME := 7.0

var tasks: Array = []
var tasks_done := 0
var ending := false
var caught := false
var guard
var guard_spr: Sprite2D
var follow_timer := 0.0
var lamps: Array = []
var hiding := false
var alert_label: Label
var guard_step_cd := 0.0
var drip_cd := 6.0


func _ready() -> void:
	map_name = "ОТЕЛЬ"
	setup_input()
	build_background()
	build_darkness(Color(0.30, 0.29, 0.35))
	add_structure(Rect2(0, 0, 320, 8))
	add_structure(Rect2(0, 172, 320, 8))
	add_side_wall(Rect2(0, 8, 8, 164))
	add_side_wall(Rect2(312, 8, 8, 164))
	for fy in FLOORS:
		add_structure(Rect2(0, fy, 320, 4))
	_build_elevator()
	_build_lamps()
	_build_furniture()
	_build_tasks()
	build_player(SPAWN)
	build_camera()
	build_hud("Задания: 0/%d" % 5, "A/D — идти · Shift — бег · Ctrl — тихо · F — фонарь\nE — задание или лифт · S — лифт вниз · Esc — пауза")
	_build_guard()
	_update_hud()
	whisper("Отель. Пять этажей. Пять дел.")


func _tick(delta: float) -> void:
	if not ending and not caught:
		_update_follow(delta)
		_check_catch()
	_update_prompt()
	for l in lamps:
		var light: PointLight2D = l["light"]
		var base: float = l["base"]
		var phase: float = l["phase"]
		var energy := base + sin(time * 4.0 + phase) * 0.05
		var flick: float = l["flicker"] - delta
		if flick > 0.0:
			energy *= 0.22
		elif randf() < 0.006:
			flick = 0.1
		l["flicker"] = flick
		light.energy = energy
	var near: bool = guard != null and absf(guard.position.y - player.position.y) < 20.0 and absf(guard.position.x - player.position.x) < 120.0
	vignette.modulate.a = 0.78 + sin(time * 6.0) * 0.12 if near else 0.55
	threat = not ending and not caught and guard != null and (near or guard.chasing)
	if guard_spr:
		guard_spr.position.y = -3.0 + (1.0 if sin(time * 8.0) > 0.0 else 0.0)
	if alert_label and guard:
		alert_label.visible = guard.chasing and not hiding and not ending and not caught
		alert_label.position = guard.position + Vector2(-2, -22)
	if not ending and not caught and guard:
		var dg: float = guard.position.distance_to(player.position)
		if dg < 170.0:
			guard_step_cd -= delta
			if guard_step_cd <= 0.0:
				guard_step_cd = 0.5
				Sound.play_2d(self, Sound.step(), guard.position, -18.0, 0.75)
		drip_cd -= delta
		if drip_cd <= 0.0:
			drip_cd = randf_range(6.0, 12.0)
			Sound.play_2d(self, Sound.drip(), Vector2(randf_range(50.0, 300.0), FLOORS[randi() % FLOORS.size()] - 6.0), -20.0, randf_range(1.0, 1.4))


func _action(event: InputEvent) -> void:
	if ending or caught:
		return
	if hiding:
		if event.is_action_pressed("interact"):
			_toggle_hide()
		return
	if event.is_action_pressed("interact"):
		var idx := _nearest_task_index()
		if idx >= 0:
			_do_task(idx)
		elif _near_elevator():
			_ride_elevator(1)
		elif _near_desk():
			_toggle_hide()
		return
	if event.is_action_pressed("down") and _near_elevator():
		_ride_elevator(-1)


func _near_desk() -> bool:
	return absf(player.position.x - 150.0) < 26.0 and absf(player.position.y + 7.0 - FLOORS[0]) < 8.0


func _toggle_hide() -> void:
	if hiding:
		hiding = false
		player.frozen = false
		player.modulate.a = 1.0
		if guard:
			guard.player = player
			guard.ignore_timer = 0.0
		Sound.play(self, Sound.creak(), -22.0, 1.3)
		prompt.text = ""
		return
	hiding = true
	player.frozen = true
	player.position = Vector2(150, 165)
	player.velocity = Vector2.ZERO
	player.modulate.a = 0.3
	if guard:
		guard.frozen = false
		guard.ignore_timer = 6.0
		guard.dir = 1.0 if guard.position.x < 150.0 else -1.0
	Sound.play(self, Sound.creak(), -22.0, 1.25)
	whisper("Стойка скрывает тебя. Не высовывайся.")


func _build_elevator() -> void:
	for fy in FLOORS:
		var spr := Sprite2D.new()
		spr.texture = SideArt.elevator_texture()
		spr.position = Vector2(ELEVATOR_X, fy - 13.0)
		spr.z_index = 1
		add_child(spr)


func _build_lamps() -> void:
	for fy in FLOORS:
		var light := PointLight2D.new()
		light.texture = Art.radial_texture(64)
		light.texture_scale = 0.6
		light.energy = 0.45
		light.color = Color(1.0, 0.85, 0.6)
		light.position = Vector2(160, fy - 24.0)
		add_child(light)
		lamps.append({"light": light, "base": 0.45, "phase": randf() * TAU, "flicker": 0.0})


func _build_furniture() -> void:
	for fy in FLOORS:
		for n in 4:
			_add_deco(SideArt.carpet_texture(), Vector2(78 + n * 56, fy - 2.0))
	_add_deco(SideArt.desk_texture(), Vector2(150, 162))
	_add_deco(SideArt.radio_texture(), Vector2(146, 154))
	_add_deco(SideArt.key_texture(), Vector2(158, 153))
	_add_deco(SideArt.suitcase_texture(), Vector2(110, 99))
	_add_deco(SideArt.plant_texture(), Vector2(232, 127))
	_add_deco(SideArt.plant_texture(), Vector2(60, 63))
	_add_deco(SideArt.sofa_texture(), Vector2(120, 32))
	_add_deco(SideArt.armchair_texture(), Vector2(200, 33))
	_add_deco(SideArt.floor_lamp_texture(), Vector2(70, 123))
	_add_deco(Art.painting_texture(), Vector2(200, 118))
	for i in range(1, 5):
		_add_deco(SideArt.hotel_door_texture(), Vector2(300, FLOORS[i] - 11.0))
		var number := Label.new()
		number.text = str(100 + i * 101)
		number.position = Vector2(266, FLOORS[i] - 19.0)
		number.size = Vector2(26, 8)
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		number.add_theme_font_size_override("font_size", 9)
		number.add_theme_color_override("font_color", Color8(196, 180, 140))
		number.z_index = 3
		add_child(number)
		_crisp(number)
	for i in FLOORS.size():
		var sign_label := Label.new()
		sign_label.text = FLOOR_SIGNS[i]
		sign_label.position = Vector2(46, FLOORS[i] - 24.0)
		sign_label.size = Vector2(40, 8)
		sign_label.add_theme_font_size_override("font_size", 9)
		sign_label.add_theme_color_override("font_color", Color8(150, 140, 120))
		sign_label.z_index = 2
		add_child(sign_label)
		_crisp(sign_label)


func _add_deco(tex: Texture2D, pos: Vector2) -> void:
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.position = pos
	spr.z_index = 1
	add_child(spr)


func _build_tasks() -> void:
	var defs := [
		[Vector2(250, 162), SideArt.fuse_texture(), "Свет в холле включён."],
		[Vector2(160, 132), SideArt.key_texture(), "Ключ от номера 204 найден."],
		[Vector2(250, 100), SideArt.radio_texture(), "Радио замолчало."],
		[Vector2(100, 67), SideArt.journal_texture(), "Ты прочитал запись жильца."],
		[Vector2(270, 34), SideArt.panel_texture(), "Лифт на крышу запущен."],
	]
	for d in defs:
		var spr := Sprite2D.new()
		spr.texture = d[1]
		spr.position = d[0]
		spr.z_index = 2
		var glow := PointLight2D.new()
		glow.texture = Art.radial_texture(64)
		glow.texture_scale = 0.3
		glow.energy = 0.5
		glow.color = Color(1.0, 0.85, 0.55)
		spr.add_child(glow)
		add_child(spr)
		tasks.append({"pos": d[0], "sprite": spr, "line": d[2], "done": false})


func _build_guard() -> void:
	guard = preload("res://guard.gd").new()
	guard.position = Vector2(250, FLOORS[2] - 10.0)
	guard.collision_layer = 4
	guard.collision_mask = 9
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 16)
	shape.shape = rect
	guard.add_child(shape)
	var spr := SideArt.guard_sprite()
	spr.z_index = 6
	spr.position = Vector2(0, -3)
	guard.add_child(spr)
	guard_spr = spr
	var glow := PointLight2D.new()
	glow.texture = Art.radial_texture(64)
	glow.texture_scale = 0.4
	glow.energy = 0.5
	glow.color = Color(0.9, 0.22, 0.28)
	guard.add_child(glow)
	guard.player = player
	guard.speed_mult = 1.6 if Settings.nightmare else 1.0
	add_child(guard)
	alert_label = Label.new()
	alert_label.text = "!"
	alert_label.position = Vector2(-2, -22)
	alert_label.z_index = 7
	alert_label.add_theme_font_override("font", Art.crisp_font())
	alert_label.add_theme_font_size_override("font_size", Art.fs(10))
	alert_label.add_theme_color_override("font_color", Color8(244, 96, 86))
	alert_label.visible = false
	add_child(alert_label)


func _floor_of(y_feet: float) -> int:
	var best := 0
	var best_dist := 1e9
	for i in FLOORS.size():
		var d: float = absf(y_feet - FLOORS[i])
		if d < best_dist:
			best_dist = d
			best = i
	return best


func floor_y(index: int) -> float:
	return FLOORS[index]


func _nearest_task_index() -> int:
	var best := -1
	var best_dist := 22.0
	for i in tasks.size():
		if tasks[i]["done"]:
			continue
		var d: float = player.position.distance_to(tasks[i]["pos"])
		if d < best_dist:
			best_dist = d
			best = i
	return best


func _near_elevator() -> bool:
	var fi := _floor_of(player.position.y + 7.0)
	return absf(player.position.x - ELEVATOR_X) < 14.0 and absf(player.position.y + 7.0 - FLOORS[fi]) < 10.0


func _ride_elevator(step: int) -> void:
	var fi := _floor_of(player.position.y + 7.0)
	var nxt := (fi + step + FLOORS.size()) % FLOORS.size()
	player.position = Vector2(ELEVATOR_X, FLOORS[nxt] - 7.0)
	player.velocity = Vector2.ZERO
	shake = maxf(shake, 0.5)
	_update_hud()
	Sound.play(self, Sound.bell(), -16.0)
	Sound.play(self, Sound.creak(), -22.0, 0.8)
	whisper("Этаж %d" % (nxt + 1))


func _do_task(idx: int) -> void:
	if idx == 4 and tasks_done < 4:
		whisper("Сначала остальные задания.")
		return
	tasks[idx]["done"] = true
	var spr: Sprite2D = tasks[idx]["sprite"]
	spr.modulate = Color(1, 1, 1, 0.4)
	tasks_done += 1
	_update_hud()
	Sound.play(self, Sound.pickup(), -14.0)
	whisper(tasks[idx]["line"])
	shake = maxf(shake, 0.6)
	if tasks_done == tasks.size():
		_start_ending()


func _update_hud() -> void:
	var fi := _floor_of(player.position.y + 7.0) + 1
	hud.text = "Задания: %d/%d  ·  Этаж %d/%d" % [tasks_done, tasks.size(), fi, FLOORS.size()]


func _update_prompt() -> void:
	if ending or caught:
		prompt.text = ""
		return
	if hiding:
		prompt.text = "E — выйти"
		return
	if _nearest_task_index() >= 0:
		prompt.text = "E — осмотреть"
	elif _near_elevator():
		prompt.text = "E — лифт вверх · S — лифт вниз"
	elif _near_desk():
		prompt.text = "E — спрятаться за стойкой"
	else:
		prompt.text = ""


func _update_follow(delta: float) -> void:
	if guard == null:
		return
	var pf := _floor_of(player.position.y + 7.0)
	var gf := _floor_of(guard.position.y + 8.0)
	if pf != gf:
		var mult := 1.0
		if player.running:
			mult = 1.9
		elif player.crouching:
			mult = 0.35
		follow_timer += delta * mult
		if follow_timer > FOLLOW_TIME:
			follow_timer = 0.0
			_guard_arrive(pf)
	else:
		follow_timer = 0.0


func _guard_arrive(floor_index: int) -> void:
	guard.position = Vector2(ELEVATOR_X, FLOORS[floor_index] - 9.0)
	guard.velocity = Vector2.ZERO
	guard.frozen = true
	shake = maxf(shake, 0.8)
	Sound.play(self, Sound.bell(), -18.0, 1.2)
	whisper("Дзынь. Лифт приехал.")
	await get_tree().create_timer(0.9).timeout
	guard.frozen = false


func _check_catch() -> void:
	if hiding:
		return
	if guard.frozen:
		return
	if absf(guard.position.x - player.position.x) < 8.0 and absf(guard.position.y - player.position.y) < 14.0:
		_caught()


func _start_ending() -> void:
	ending = true
	player.frozen = true
	guard.frozen = true
	threat = false
	prompt.text = ""
	Sound.play(self, Sound.bell(), -16.0)
	var record := Settings.finish("hotel", run_time)
	var text := "Все задания выполнены.\nОтель отпускает тебя.\n\nВремя %s%s" % [Settings.format_time(run_time), " · рекорд" if record else ""]
	if hits == 0 and Settings.unlock("silent_hotel"):
		text += "\nДостижение: тихий постоялец"
	await fade(1.0, 1.2)
	message_label.text = text + "\n\nR — заново.  Esc — меню"
	message_label.show()


func _caught() -> void:
	caught = true
	hits += 1
	threat = false
	player.frozen = true
	guard.frozen = true
	prompt.text = ""
	shake = 2.4
	Sound.play(self, Sound.sting(), -10.0, 0.8)
	await fade(1.0, 0.9)
	message_label.text = "Страж нашёл тебя.\nТы просыпаешься в холле."
	message_label.show()
	await get_tree().create_timer(1.6).timeout
	message_label.hide()
	player.position = SPAWN
	guard.position = Vector2(250, FLOORS[4] - 10.0)
	guard.velocity = Vector2.ZERO
	follow_timer = 0.0
	await fade(0.0, 0.9)
	player.frozen = false
	guard.frozen = false
	caught = false
	whisper("Он не проходит сквозь стены. Но идёт за тобой.")
