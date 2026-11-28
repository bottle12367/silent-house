extends Node2D

const Art := preload("res://art_h.gd")
const SideArt := preload("res://art_side.gd")
const PlayerScript := preload("res://player_side.gd")
const Settings := preload("res://settings.gd")
const Sound := preload("res://sound.gd")

const KEYS := {
	"left": [KEY_A, KEY_LEFT],
	"right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_SPACE, KEY_W, KEY_UP],
	"interact": [KEY_E],
	"down": [KEY_S, KEY_DOWN],
	"restart": [KEY_R, KEY_ENTER],
	"menu": [KEY_ESCAPE],
	"run": [KEY_SHIFT],
	"crouch": [KEY_CTRL],
	"light": [KEY_F],
}

var player
var flashlight: PointLight2D
var camera: Camera2D
var darkness: CanvasModulate

var hud: Label
var prompt: Label
var hint_label: Label
var whisper_label: Label
var vignette: TextureRect
var fade_rect: ColorRect
var flash_rect: ColorRect
var message_label: Label
var toast_label: Label
var timer_label: Label
var stamina_bar: ColorRect
var battery_bar: ColorRect
var text_layer: CanvasLayer
var text_label: Label
var text_open := false

var time := 0.0
var run_time := 0.0
var hits := 0
var threat := false
var light_glitch := 0.0
var heart_cd := 0.0
var print_cd := 0.0
var whisper_cd := 0.0
var battery := 1.0
var light_on := true
var map_name := "ДОМ"
var shake := 0.0
var ambient: AudioStreamPlayer
var step_cd := 0.0
var pause_layer: CanvasLayer
var map_width := 320
var map_height := 180
var bg: Sprite2D
var ui_m := 1.0
var stamina_w := 40.0
var battery_w := 40.0
var noise_bar: ColorRect
var flash_dot: ColorRect
var hide_label: Label
var touch


func _process(delta: float) -> void:
	time += delta
	run_time += delta
	if flashlight and player:
		flashlight.rotation = 0.0 if player.facing > 0.0 else PI
		var flick := 1.0
		if light_glitch > 0.0 and randf() < light_glitch:
			flick = 0.2 + randf() * 0.3
		if battery < 0.22 and randf() < 0.05:
			flick *= 0.15
		flashlight.energy = (1.9 + sin(time * 7.0) * 0.06 + randf() * 0.03) * flick
		if flashlight.enabled and not text_open:
			battery = maxf(battery - delta * (0.014 if Settings.skin == 3 else 0.02), 0.0)
			if battery <= 0.0:
				_set_light(false)
	if player:
		if player.position.x < 4.0:
			player.position.x = map_width - 4.0
		elif player.position.x > map_width - 4.0:
			player.position.x = 4.0
		if camera:
			camera.position.x = clampf(player.position.x, 160.0, maxf(160.0, map_width - 160.0))
			camera.position.y = clampf(player.position.y, 90.0, maxf(90.0, map_height - 90.0))
	update_shake(delta)
	if timer_label:
		timer_label.text = Settings.format_time(run_time)
		timer_label.visible = Settings.timer_on
	if hint_label:
		hint_label.visible = Settings.hints_on
	if vignette:
		vignette.visible = Settings.vignette_on
	if stamina_bar and player:
		stamina_bar.size.x = stamina_w * player.stamina
		if player.stamina < 0.25:
			stamina_bar.color = Color8(190, 88, 78)
		else:
			stamina_bar.color = Color8(118, 188, 138)
	if battery_bar:
		battery_bar.size.x = battery_w * battery
		if battery < 0.25:
			battery_bar.color = Color8(196, 86, 72)
		elif battery < 0.55:
			battery_bar.color = Color8(206, 176, 92)
		else:
			battery_bar.color = Color8(118, 188, 138)
	if noise_bar:
		noise_bar.visible = Settings.show_noise
		if player:
			var spd := absf(player.velocity.x)
			var n := clampf((spd - 15.0) / 150.0, 0.0, 1.0)
			noise_bar.size.x = stamina_w * n
			if n > 0.66:
				noise_bar.color = Color8(200, 90, 80)
			elif n > 0.3:
				noise_bar.color = Color8(200, 176, 92)
			else:
				noise_bar.color = Color8(110, 160, 190)
	if flash_dot:
		var lit_now: bool = light_on and battery > 0.0
		flash_dot.color = Color8(240, 224, 150) if lit_now else Color8(70, 66, 78)
		if lit_now and battery < 0.22 and int(time * 3.0) % 2 == 0:
			flash_dot.color = Color8(140, 66, 56)
	if hide_label:
		hide_label.visible = get("hiding") == true
	if not flashlight.enabled or text_open:
		battery = minf(battery + delta * 0.0012, 1.0)
	_footsteps(delta)
	if threat and Settings.heartbeat_on:
		heart_cd -= delta
		if heart_cd <= 0.0:
			heart_cd = 0.7
			Sound.play(self, Sound.heart(), -20.0, randf_range(0.9, 1.1))
	_tick(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu"):
		if pause_layer:
			pause_layer.open()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
		return
	if text_open:
		if event.is_action_pressed("interact"):
			close_text()
		return
	if event.is_action_pressed("light"):
		_toggle_light()
		return
	_action(event)


func _tick(_delta: float) -> void:
	pass


func _action(_event: InputEvent) -> void:
	pass


func setup_input() -> void:
	Settings.ensure_loaded()
	for action in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in KEYS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
	pause_layer = preload("res://pause_menu.gd").new()
	add_child(pause_layer)
	_init_audio()
	_init_effects()


func build_background() -> void:
	var spr := Sprite2D.new()
	spr.texture = Art.floor_texture(int(map_width), 180)
	spr.centered = false
	spr.z_index = -10
	add_child(spr)
	bg = spr


func build_darkness(color: Color) -> void:
	darkness = CanvasModulate.new()
	darkness.color = color
	add_child(darkness)


func add_structure(r: Rect2, one_way := false, layer := 1, front := false) -> void:
	var body := StaticBody2D.new()
	body.position = r.get_center()
	body.collision_layer = layer
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	shape.one_way_collision = one_way
	body.add_child(shape)
	var spr := Sprite2D.new()
	spr.texture = Art.wall_texture(Vector2i(r.size))
	spr.z_index = 7 if front else 0
	body.add_child(spr)
	var occ := LightOccluder2D.new()
	var poly := OccluderPolygon2D.new()
	var hx: float = r.size.x * 0.5
	var hy: float = r.size.y * 0.5
	poly.polygon = PackedVector2Array([
		Vector2(-hx, -hy), Vector2(hx, -hy), Vector2(hx, hy), Vector2(-hx, hy),
	])
	occ.occluder = poly
	body.add_child(occ)
	add_child(body)


func add_side_wall(r: Rect2) -> void:
	add_structure(r, false, 8, true)


func build_player(spawn: Vector2) -> void:
	player = PlayerScript.new()
	player.position = spawn
	player.collision_layer = 2
	player.collision_mask = 1

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(8, 14)
	shape.shape = rect
	player.add_child(shape)

	var spr := SideArt.player_sprite()
	spr.name = "Sprite2D"
	spr.z_index = 5
	player.add_child(spr)

	flashlight = PointLight2D.new()
	flashlight.texture = Art.cone_texture(256, deg_to_rad(30.0))
	flashlight.texture_scale = 0.75
	flashlight.energy = 1.9
	flashlight.color = Color(1.0, 0.94, 0.82)
	flashlight.shadow_enabled = true
	flashlight.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	player.add_child(flashlight)

	var glow := PointLight2D.new()
	glow.texture = Art.radial_texture(64)
	glow.texture_scale = 0.6
	glow.energy = 1.0
	glow.color = Color(1.0, 0.88, 0.72)
	player.add_child(glow)

	add_child(player)


func build_camera() -> void:
	camera = Camera2D.new()
	camera.position = Vector2(160, 90)
	add_child(camera)


func build_hud(hud_text: String, hint_text: String) -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui_m = Settings.ui_mult()
	var m := ui_m

	hud = Label.new()
	hud.text = hud_text
	hud.position = Vector2(6, 3)
	hud.add_theme_font_size_override("font_size", Art.hud_fs(10))
	hud.add_theme_color_override("font_color", Color8(206, 200, 216))
	layer.add_child(hud)
	_crisp(hud)

	timer_label = Label.new()
	timer_label.text = "00:00"
	timer_label.size = Vector2(64.0 * m, 12.0 * m)
	timer_label.position = Vector2(320.0 - 6.0 - 64.0 * m, 3)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	timer_label.add_theme_font_size_override("font_size", 9)
	timer_label.add_theme_color_override("font_color", Color8(206, 96, 84) if Settings.nightmare else Color8(160, 156, 174))
	layer.add_child(timer_label)
	_crisp(timer_label)

	stamina_w = 40.0 * m
	battery_w = 40.0 * m
	var bar_x := 320.0 - 6.0 - stamina_w
	var bar_h := maxf(2.0, roundf(2.0 * m))

	var stamina_bg := ColorRect.new()
	stamina_bg.color = Color8(40, 38, 50)
	stamina_bg.position = Vector2(bar_x, 16)
	stamina_bg.size = Vector2(stamina_w, bar_h)
	layer.add_child(stamina_bg)

	stamina_bar = ColorRect.new()
	stamina_bar.color = Color8(118, 188, 138)
	stamina_bar.position = stamina_bg.position
	stamina_bar.size = stamina_bg.size
	layer.add_child(stamina_bar)

	var battery_bg := ColorRect.new()
	battery_bg.color = Color8(40, 38, 50)
	battery_bg.position = Vector2(bar_x, 16.0 + 3.0 * m)
	battery_bg.size = Vector2(battery_w, bar_h)
	layer.add_child(battery_bg)

	battery_bar = ColorRect.new()
	battery_bar.color = Color8(118, 188, 138)
	battery_bar.position = battery_bg.position
	battery_bar.size = battery_bg.size
	layer.add_child(battery_bar)

	noise_bar = ColorRect.new()
	noise_bar.color = Color8(110, 160, 190)
	noise_bar.position = Vector2(bar_x, 16.0 + 6.0 * m)
	noise_bar.size = Vector2(0, bar_h)
	layer.add_child(noise_bar)

	flash_dot = ColorRect.new()
	flash_dot.color = Color8(240, 224, 150)
	flash_dot.position = Vector2(bar_x - 8.0, 16.0)
	flash_dot.size = Vector2(3, 3)
	layer.add_child(flash_dot)

	hint_label = null

	prompt = Label.new()
	prompt.position = Vector2(0, 136)
	prompt.size = Vector2(320, 14)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", Art.hud_fs(9))
	prompt.add_theme_color_override("font_color", Color8(240, 230, 204))
	layer.add_child(prompt)
	_crisp(prompt)

	hide_label = Label.new()
	hide_label.text = "ТЫ СПРЯТАН"
	hide_label.position = Vector2(0, 14)
	hide_label.size = Vector2(320, 10)
	hide_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hide_label.add_theme_font_size_override("font_size", Art.hud_fs(8))
	hide_label.add_theme_color_override("font_color", Color8(150, 200, 160))
	hide_label.visible = false
	layer.add_child(hide_label)
	_crisp(hide_label)

	whisper_label = Label.new()
	whisper_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	whisper_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	whisper_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	whisper_label.add_theme_font_size_override("font_size", Art.fs(12))
	whisper_label.add_theme_color_override("font_color", Color8(214, 206, 226))
	whisper_label.modulate.a = 0.0
	layer.add_child(whisper_label)
	_crisp(whisper_label)

	toast_label = Label.new()
	toast_label.position = Vector2(0, 24)
	toast_label.size = Vector2(320, 12)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", Art.hud_fs(10))
	toast_label.add_theme_color_override("font_color", Color8(240, 214, 140))
	toast_label.modulate.a = 0.0
	layer.add_child(toast_label)
	_crisp(toast_label)

	var vlayer := CanvasLayer.new()
	vlayer.layer = 3
	vignette = TextureRect.new()
	vignette.texture = Art.vignette_texture(320, 180)
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vlayer.add_child(vignette)
	add_child(vlayer)

	text_layer = CanvasLayer.new()
	text_layer.layer = 10
	add_child(text_layer)
	var panel := ColorRect.new()
	panel.color = Color(0.02, 0.02, 0.03, 0.94)
	panel.position = Vector2(10, 54)
	panel.size = Vector2(300, 70)
	text_layer.add_child(panel)
	text_label = Label.new()
	text_label.position = Vector2(18, 60)
	text_label.size = Vector2(284, 52)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.add_theme_font_size_override("font_size", Art.fs(9))
	text_label.add_theme_constant_override("line_spacing", 2)
	text_label.add_theme_color_override("font_color", Color8(222, 216, 204))
	text_layer.add_child(text_label)
	_crisp(text_label)
	var close_hint := Label.new()
	close_hint.text = "E — закрыть"
	close_hint.position = Vector2(18, 114)
	close_hint.add_theme_font_size_override("font_size", Art.fs(8))
	close_hint.add_theme_color_override("font_color", Color8(150, 146, 160))
	text_layer.add_child(close_hint)
	_crisp(close_hint)
	text_layer.hide()

	var flayer := CanvasLayer.new()
	flayer.layer = 20
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flayer.add_child(fade_rect)
	add_child(flayer)

	touch = load("res://touch_controls.gd").new()
	add_child(touch)
	touch.visible = Settings.touch_enabled()

	var flash_layer := CanvasLayer.new()
	flash_layer.layer = 19
	flash_rect = ColorRect.new()
	flash_rect.color = Color(1.0, 0.95, 0.85, 0.0)
	flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_layer.add_child(flash_rect)
	add_child(flash_layer)

	var mlayer := CanvasLayer.new()
	mlayer.layer = 21
	message_label = Label.new()
	message_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", Art.fs(13))
	message_label.add_theme_color_override("font_color", Color8(230, 222, 210))
	message_label.hide()
	mlayer.add_child(message_label)
	_crisp(message_label)

	fade_rect.color.a = 1.0
	var intro := create_tween()
	intro.tween_property(fade_rect, "color:a", 0.0, 0.8)
	add_child(mlayer)


func open_text(text: String) -> void:
	text_open = true
	player.frozen = true
	text_label.text = text
	text_layer.show()


func close_text() -> void:
	text_open = false
	text_layer.hide()
	player.frozen = false


func update_shake(delta: float) -> void:
	shake = move_toward(shake, 0.0, delta * 2.2)
	if not Settings.shake_on:
		shake = 0.0
	if camera:
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake


func fade(to_alpha: float, duration: float) -> void:
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", to_alpha, duration)
	await tw.finished


func whisper(text: String) -> void:
	whisper_label.text = text
	whisper_label.modulate.a = 0.0
	whisper_cd = randf_range(9.0, 18.0)
	var tw := create_tween()
	tw.tween_property(whisper_label, "modulate:a", 0.9, 0.6)
	tw.tween_interval(2.2)
	tw.tween_property(whisper_label, "modulate:a", 0.0, 1.2)


func toast(text: String) -> void:
	if toast_label == null:
		return
	toast_label.text = text
	toast_label.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(toast_label, "modulate:a", 1.0, 0.25)
	tw.tween_interval(2.4)
	tw.tween_property(toast_label, "modulate:a", 0.0, 0.6)


func flash(strength := 0.32, duration := 0.28) -> void:
	if flash_rect == null:
		return
	flash_rect.color.a = strength
	var tw := create_tween()
	tw.tween_property(flash_rect, "color:a", 0.0, duration)


func _footsteps(delta: float) -> void:
	if player == null or not player.is_on_floor() or absf(player.velocity.x) < 20.0:
		step_cd = 0.0
		print_cd = 0.0
		return
	var interval := 0.3
	if player.running:
		interval = 0.22
	elif player.crouching:
		interval = 0.5
	step_cd -= delta
	if step_cd <= 0.0:
		step_cd = interval
		Sound.play(self, Sound.step(), -18.0, randf_range(0.9, 1.1))
	print_cd -= delta
	if print_cd <= 0.0:
		print_cd = interval * 0.75
		var spr := Sprite2D.new()
		spr.texture = Art.foot_texture()
		spr.position = player.position + Vector2(0, 7)
		spr.z_index = 1
		add_child(spr)
		var tw := create_tween()
		tw.tween_property(spr, "modulate:a", 0.0, 1.1)
		tw.tween_callback(spr.queue_free)


func tint(color: Color) -> void:
	if darkness == null:
		return
	var tw := create_tween()
	tw.tween_property(darkness, "color", color, 0.35)


func _crisp(control: Control) -> void:
	control.add_theme_font_override("font", Art.crisp_font())


func _init_audio() -> void:
	ambient = AudioStreamPlayer.new()
	ambient.stream = Sound.drone()
	ambient.volume_db = -17.0
	ambient.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ambient)
	if Settings.sound_on and DisplayServer.get_name() != "headless":
		ambient.play()


func apply_sound_setting() -> void:
	if ambient == null:
		return
	ambient.volume_db = -17.0 + Settings.volume_db()
	if Settings.sound_on and DisplayServer.get_name() != "headless":
		if not ambient.playing:
			ambient.play()
	else:
		ambient.stop()


func _toggle_light() -> void:
	if flashlight == null:
		return
	if battery <= 0.0 and not flashlight.enabled:
		Sound.play(self, Sound.blip(), -22.0, 0.6)
		return
	_set_light(not flashlight.enabled)


func _set_light(on: bool) -> void:
	if flashlight == null:
		return
	flashlight.enabled = on
	light_on = on
	Sound.play(self, Sound.blip(), -20.0, 0.9 if on else 0.65)


func pick_battery() -> void:
	battery = minf(battery + 0.45, 1.0)
	Sound.play(self, Sound.pickup(), -14.0, 1.2)
	toast("Батарейка: заряд +45%")


func _init_effects() -> void:
	var dust := CPUParticles2D.new()
	dust.amount = 45
	dust.lifetime = 7.0
	dust.preprocess = 7.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(160, 90)
	dust.position = Vector2(160, 90)
	dust.direction = Vector2(0, -1)
	dust.spread = 25.0
	dust.gravity = Vector2(0, -1.2)
	dust.initial_velocity_min = 1.0
	dust.initial_velocity_max = 4.0
	dust.scale_amount_min = 1.0
	dust.scale_amount_max = 1.0
	dust.color = Color(0.75, 0.75, 0.85, 0.3)
	dust.texture = Art.dust_texture()
	dust.z_index = 3
	add_child(dust)

	var layer := CanvasLayer.new()
	layer.layer = 2
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.visible = Settings.grain_on
	var mat := ShaderMaterial.new()
	mat.shader = load("res://grain.gdshader")
	rect.material = mat
	layer.add_child(rect)
	add_child(layer)
