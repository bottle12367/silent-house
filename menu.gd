extends Control

const Art := preload("res://art_h.gd")
const Settings := preload("res://settings.gd")
const Sound := preload("res://sound.gd")

var house_button: Button
var hotel_button: Button
var continue_button: Button
var achievements_panel: Control
var achievements_label: Label
var ach_scroll: ScrollContainer
var help_scroll: ScrollContainer
var help_panel: Control
var settings_panel: Control
var fog_nodes: Array = []
var dust_nodes: Array = []
var title_label: Label
var sub_label: Label
var ambient: AudioStreamPlayer


func _ready() -> void:
	Settings.ensure_loaded()
	_ensure_action("menu", KEY_ESCAPE)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if DisplayServer.get_name() != "headless":
		var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if Settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		DisplayServer.window_set_mode(mode)

	var bg := ColorRect.new()
	bg.color = Color8(10, 9, 14)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	for i in 18:
		var fog := Sprite2D.new()
		fog.texture = Art.fog_texture(48)
		fog.position = Vector2(randf() * 320.0, randf() * 180.0)
		fog.modulate = Color(0.7, 0.68, 0.9, randf_range(0.03, 0.08))
		fog.scale = Vector2.ONE * randf_range(0.7, 1.6)
		add_child(fog)
		fog_nodes.append(fog)

	for i in 26:
		var speck := Sprite2D.new()
		speck.texture = Art.dust_texture()
		speck.position = Vector2(randf() * 320.0, randf() * 180.0)
		speck.modulate = Color(0.8, 0.78, 0.95, randf_range(0.06, 0.2))
		speck.scale = Vector2.ONE * randf_range(1.0, 2.0)
		add_child(speck)
		dust_nodes.append(speck)

	var vig := TextureRect.new()
	vig.texture = Art.vignette_texture(320, 180)
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(vig)

	title_label = Label.new()
	title_label.text = "ТИХИЕ ЭТАЖИ"
	title_label.position = Vector2(0, 4)
	title_label.size = Vector2(320, 22)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", Art.ui_fs(17))
	title_label.add_theme_color_override("font_color", Color8(235, 228, 210))
	add_child(title_label)
	_crisp(title_label)

	sub_label = Label.new()
	sub_label.position = Vector2(0, 30)
	sub_label.size = Vector2(320, 13)
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_label.add_theme_font_size_override("font_size", Art.ui_fs(8))
	sub_label.add_theme_color_override("font_color", Color8(150, 144, 162))
	add_child(sub_label)
	_crisp(sub_label)

	var stack := VBoxContainer.new()
	stack.position = Vector2(36, 56)
	stack.add_theme_constant_override("separation", 2)
	add_child(stack)

	continue_button = _make_button(stack, "ПРОДОЛЖИТЬ", Art.ui_fs(9))
	continue_button.icon = Art.house_icon_texture()
	continue_button.add_theme_constant_override("icon_max_width", 16)
	house_button = _make_button(stack, "ДОМ", Art.ui_fs(9))
	house_button.icon = Art.house_icon_texture()
	house_button.add_theme_constant_override("icon_max_width", 16)
	hotel_button = _make_button(stack, "ОТЕЛЬ", Art.ui_fs(9))
	hotel_button.icon = Art.hotel_icon_texture()
	hotel_button.add_theme_constant_override("icon_max_width", 16)

	continue_button.pressed.connect(_continue)
	house_button.pressed.connect(_start_house)
	hotel_button.pressed.connect(_start_hotel)
	continue_button.focus_entered.connect(_update_sub)
	house_button.focus_entered.connect(_update_sub)
	hotel_button.focus_entered.connect(_update_sub)
	for b in [continue_button, house_button, hotel_button]:
		b.focus_entered.connect(_blip)
		b.pressed.connect(_blip)

	var settings_btn := _mini_button(self, "НАСТР.", Vector2(2, 146), Vector2(60, 16))
	settings_btn.pressed.connect(_open_settings)
	var help_btn := _mini_button(self, "СПРАВ.", Vector2(66, 146), Vector2(60, 16))
	help_btn.pressed.connect(_open_help)
	var ach_btn := _mini_button(self, "НАГРАДЫ", Vector2(130, 146), Vector2(60, 16))
	ach_btn.pressed.connect(_open_achievements)
	var sound_btn := _mini_button(self, "ЗВУК", Vector2(194, 146), Vector2(60, 16))
	sound_btn.pressed.connect(_toggle_sound.bind(sound_btn))
	_update_sound_btn(sound_btn)
	var shop_btn := _mini_button(self, "МАГАЗИН", Vector2(258, 146), Vector2(60, 16))
	shop_btn.pressed.connect(_open_shop)

	for b in [settings_btn, help_btn, sound_btn, ach_btn, shop_btn]:
		b.focus_entered.connect(_update_sub)

	_build_achievements_panel()
	_build_help_panel()

	ambient = AudioStreamPlayer.new()
	ambient.stream = Sound.drone()
	ambient.volume_db = -24.0 + Settings.volume_db()
	add_child(ambient)
	if Settings.sound_on and DisplayServer.get_name() != "headless":
		ambient.play()

	_update_continue()
	_update_sub()
	continue_button.grab_focus()


func _ensure_action(action: String, key: int) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	InputMap.action_add_event(action, ev)


func _make_button(parent: Node, text: String, font_size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(248, 20)
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color8(190, 184, 200))
	b.add_theme_color_override("font_focus_color", Color8(255, 240, 200))
	b.add_theme_color_override("font_hover_color", Color8(255, 240, 200))
	b.add_theme_stylebox_override("normal", _style(Color8(20, 18, 26), Color8(52, 46, 62)))
	b.add_theme_stylebox_override("hover", _style(Color8(34, 28, 36), Color8(120, 100, 70)))
	b.add_theme_stylebox_override("focus", _style(Color8(38, 32, 30), Color8(190, 160, 90)))
	b.add_theme_stylebox_override("pressed", _style(Color8(48, 38, 30), Color8(220, 190, 110)))
	parent.add_child(b)
	_crisp(b)
	return b


func _mini_button(parent: Node, text: String, pos: Vector2, size: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.custom_minimum_size = size
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", Art.crisp_font())
	b.add_theme_font_size_override("font_size", Art.ui_fs(8))
	b.add_theme_color_override("font_color", Color8(150, 146, 160))
	b.add_theme_color_override("font_focus_color", Color8(255, 240, 200))
	b.add_theme_stylebox_override("normal", _style(Color8(14, 13, 18), Color8(40, 36, 48)))
	b.add_theme_stylebox_override("hover", _style(Color8(26, 22, 28), Color8(90, 76, 50)))
	b.add_theme_stylebox_override("focus", _style(Color8(26, 22, 24), Color8(150, 126, 74)))
	b.pressed.connect(_blip)
	b.focus_entered.connect(_blip)
	parent.add_child(b)
	return b


func _style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	return sb


func _crisp(control: Control) -> void:
	control.add_theme_font_override("font", Art.crisp_font())


func _update_continue() -> void:
	if continue_button == null:
		return
	var hotel := Settings.last_map == "hotel"
	continue_button.text = "ПРОДОЛЖИТЬ: " + ("ОТЕЛЬ" if hotel else "ДОМ")
	continue_button.icon = Art.hotel_icon_texture() if hotel else Art.house_icon_texture()


func _update_sub() -> void:
	if sub_label == null:
		return
	if house_button and house_button.has_focus():
		sub_label.text = "3 воспоминания · тень · лучшее %s" % Settings.best_text("house")
	elif hotel_button and hotel_button.has_focus():
		sub_label.text = "5 этажей · 5 заданий · страж · лучшее %s" % Settings.best_text("hotel")
	else:
		sub_label.text = "продолжить с последней карты"


func _start_house() -> void:
	Settings.last_map = "house"
	Settings.save_data()
	get_tree().change_scene_to_file("res://house.tscn")


func _start_hotel() -> void:
	Settings.last_map = "hotel"
	Settings.save_data()
	get_tree().change_scene_to_file("res://hotel.tscn")


func _continue() -> void:
	if Settings.last_map == "hotel":
		_start_hotel()
	else:
		_start_house()


func _blip() -> void:
	Sound.play(self, Sound.blip(), -20.0)


func _toggle_sound(btn: Button) -> void:
	Settings.sound_on = not Settings.sound_on
	Settings.save_data()
	_update_sound_btn(btn)
	_update_ambient()
	Sound.play(self, Sound.blip(), -16.0)


func _update_sound_btn(btn: Button) -> void:
	btn.text = "ЗВУК ВКЛ" if Settings.sound_on else "ЗВУК ВЫКЛ"


func _update_ambient() -> void:
	if ambient == null:
		return
	ambient.volume_db = -24.0 + Settings.volume_db()
	if Settings.sound_on and DisplayServer.get_name() != "headless":
		if not ambient.playing:
			ambient.play()
	else:
		ambient.stop()


func _open_settings() -> void:
	if settings_panel != null:
		return
	settings_panel = preload("res://settings_panel.gd").new()
	add_child(settings_panel)
	settings_panel.closed.connect(_on_settings_closed)
	settings_panel.changed.connect(_update_ambient)


func _on_settings_closed() -> void:
	var reload := bool(settings_panel.needs_reload) if settings_panel else false
	settings_panel = null
	if reload and get_tree().current_scene != null:
		get_tree().reload_current_scene()


func _scroll_key(event: InputEvent, sc: ScrollContainer) -> bool:
	if sc == null or not (event is InputEventKey) or not event.pressed or event.echo:
		return false
	match event.keycode:
		KEY_DOWN:
			sc.scroll_vertical += 14
		KEY_UP:
			sc.scroll_vertical -= 14
		KEY_PAGEDOWN:
			sc.scroll_vertical += 90
		KEY_PAGEUP:
			sc.scroll_vertical -= 90
		_:
			return false
	return true


func _build_help_panel() -> void:
	help_panel = Control.new()
	help_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	help_panel.hide()
	add_child(help_panel)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.03, 1.0)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	help_panel.add_child(dim)

	var title := Label.new()
	title.text = "СПРАВКА"
	title.position = Vector2(0, 12)
	title.size = Vector2(320, 16)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", Art.ui_fs(12))
	title.add_theme_color_override("font_color", Color8(235, 228, 210))
	help_panel.add_child(title)
	_crisp(title)

	help_scroll = ScrollContainer.new()
	help_scroll.position = Vector2(20, 30)
	help_scroll.size = Vector2(280, 102)
	help_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	help_panel.add_child(help_scroll)

	var text := Label.new()
	text.text = "A/D — идти   Shift — бег   Ctrl — тихо\nSpace — прыжок   F — фонарь   E — действие\nS — лифт вниз   Esc — пауза   R — заново\n\nДом: записки, щиток, коробка, шкаф.\nОтель: 5 заданий, лифт и портье.\nCtrl в погоне — тень теряет след (без света).\n\nТихие этажи · v1.2"
	text.custom_minimum_size = Vector2(272, 0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_size_override("font_size", Art.ui_fs(8))
	text.add_theme_constant_override("line_spacing", 3)
	text.add_theme_color_override("font_color", Color8(200, 194, 208))
	help_scroll.add_child(text)
	_crisp(text)

	var scroll_hint := Label.new()
	scroll_hint.text = "↑/↓ — листать · Esc — назад"
	scroll_hint.position = Vector2(0, 133)
	scroll_hint.size = Vector2(320, 8)
	scroll_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scroll_hint.add_theme_font_size_override("font_size", Art.fs(7))
	scroll_hint.add_theme_color_override("font_color", Color8(120, 116, 132))
	help_panel.add_child(scroll_hint)
	_crisp(scroll_hint)

	var back := _mini_button(help_panel, "НАЗАД", Vector2(110, 146), Vector2(100, 18))
	back.pressed.connect(_close_help)


func _open_shop() -> void:
	if has_node("ShopPanel"):
		return
	var p = preload("res://shop_panel.gd").new()
	p.name = "ShopPanel"
	add_child(p)
	p.closed.connect(p.queue_free)


func _open_help() -> void:
	help_panel.show()
	if help_scroll != null:
		help_scroll.scroll_vertical = 0


func _close_help() -> void:
	help_panel.hide()
	house_button.grab_focus()


func _build_achievements_panel() -> void:
	achievements_panel = Control.new()
	achievements_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	achievements_panel.hide()
	add_child(achievements_panel)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.03, 1.0)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	achievements_panel.add_child(dim)

	var title := Label.new()
	title.text = "НАГРАДЫ"
	title.position = Vector2(0, 12)
	title.size = Vector2(320, 16)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", Art.ui_fs(12))
	title.add_theme_color_override("font_color", Color8(235, 228, 210))
	achievements_panel.add_child(title)
	_crisp(title)

	ach_scroll = ScrollContainer.new()
	ach_scroll.position = Vector2(24, 34)
	ach_scroll.size = Vector2(272, 98)
	ach_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	achievements_panel.add_child(ach_scroll)

	achievements_label = Label.new()
	achievements_label.custom_minimum_size = Vector2(252, 0)
	achievements_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	achievements_label.add_theme_font_size_override("font_size", Art.ui_fs(8))
	achievements_label.add_theme_color_override("font_color", Color8(200, 194, 208))
	achievements_label.add_theme_constant_override("line_spacing", 2)
	ach_scroll.add_child(achievements_label)
	_crisp(achievements_label)

	var scroll_hint := Label.new()
	scroll_hint.text = "↑/↓ — листать · Esc — назад"
	scroll_hint.position = Vector2(0, 133)
	scroll_hint.size = Vector2(320, 8)
	scroll_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scroll_hint.add_theme_font_size_override("font_size", Art.fs(7))
	scroll_hint.add_theme_color_override("font_color", Color8(120, 116, 132))
	achievements_panel.add_child(scroll_hint)
	_crisp(scroll_hint)

	var back := _mini_button(achievements_panel, "НАЗАД", Vector2(110, 146), Vector2(100, 18))
	back.pressed.connect(_close_achievements)


func _open_achievements() -> void:
	achievements_label.text = _achievements_text()
	if ach_scroll != null:
		ach_scroll.scroll_vertical = 0
	achievements_panel.show()


func _close_achievements() -> void:
	achievements_panel.hide()
	house_button.grab_focus()


func _achievements_text() -> String:
	var names := {
		"untouched": "Нетронутый дом — без поимки",
		"all_notes": "Все записки — найти тайную",
		"silent_hotel": "Тихий постоялец — без поимки",
		"fast_house": "Быстрее тени — дом до 3 минут",
		"shadow_hide": "Спрятался — переждать в шкафу",
		"symbols": "Все символы — три знака",
	}
	var text := "Монеты: %d\n\nЛучший дом: %s\nЛучший отель: %s\n\n" % [Settings.coins, Settings.best_text("house"), Settings.best_text("hotel")]
	names["electrician"] = "Электрик — включить щиток"
	names["boxed"] = "В коробке — переждать в коробке"
	names["quiet_step"] = "Тихий шаг — уйти от тени на Ctrl"
	for id in names.keys():
		var mark := "X " if bool(Settings.achievements[id]) else "- "
		text += mark + str(names[id]) + "\n"
	return text


func _process(delta: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if title_label:
		title_label.modulate.a = 0.86 + sin(now * 2.2) * 0.1
	for i in fog_nodes.size():
		var f: Sprite2D = fog_nodes[i]
		f.position.x += (3.0 + i % 3) * delta
		f.position.y += sin(now * 0.25 + i) * 4.0 * delta
		if f.position.x > 340.0:
			f.position.x = -20.0
			f.position.y = randf() * 180.0
	for i in dust_nodes.size():
		var d: Sprite2D = dust_nodes[i]
		d.position.y -= (4.0 + i % 4) * delta
		d.position.x += sin(now + i) * 6.0 * delta
		if d.position.y < -4.0:
			d.position.y = 184.0
			d.position.x = randf() * 320.0
	for b in [continue_button, house_button, hotel_button]:
		if b == null:
			continue
		b.modulate = Color(1.0, 1.0, 1.0, 0.82 + sin(now * 4.0) * 0.18) if b.has_focus() else Color.WHITE


var _konami: Array = []


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	_konami.append(event.keycode)
	if _konami.size() > 10:
		_konami.pop_front()
	var seq := [KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_LEFT, KEY_RIGHT, KEY_B, KEY_A]
	if _konami == seq:
		_konami.clear()
		sub_label.text = "мур."
		Sound.play(self, Sound.meow(), -10.0)


func _unhandled_input(event: InputEvent) -> void:
	if achievements_panel and achievements_panel.visible and _scroll_key(event, ach_scroll):
		get_viewport().set_input_as_handled()
		return
	if help_panel and help_panel.visible and _scroll_key(event, help_scroll):
		get_viewport().set_input_as_handled()
		return
	if not InputMap.has_action("menu") or not event.is_action_pressed("menu"):
		return
	if achievements_panel and achievements_panel.visible:
		_close_achievements()
		get_viewport().set_input_as_handled()
	elif help_panel and help_panel.visible:
		_close_help()
		get_viewport().set_input_as_handled()
