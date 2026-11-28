extends Control

signal closed
signal changed

const Art := preload("res://art_h.gd")
const Settings := preload("res://settings.gd")
const Sound := preload("res://sound.gd")

var needs_reload := false
var _scroll: ScrollContainer
var _reset_btn: Button
var _reset_armed := false
var _open_sections := {}


func _fs(base: int) -> int:
	return maxi(8, int(round(float(base) * Settings.text_mult())))


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.03, 1.0)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var title := Label.new()
	title.text = "НАСТРОЙКИ"
	title.position = Vector2(0, 2)
	title.size = Vector2(320, 12)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", Art.crisp_font())
	title.add_theme_font_size_override("font_size", _fs(12))
	title.add_theme_color_override("font_color", Color8(235, 228, 210))
	add_child(title)

	var nick := LineEdit.new()
	nick.text = Settings.nick
	nick.placeholder_text = "ник"
	nick.position = Vector2(6, 110)
	nick.size = Vector2(198, 16)
	nick.custom_minimum_size = Vector2(198, 16)
	nick.add_theme_font_override("font", Art.crisp_font())
	nick.add_theme_font_size_override("font_size", _fs(9))
	nick.add_theme_color_override("font_color", Color8(220, 214, 226))
	nick.add_theme_color_override("font_placeholder_color", Color8(120, 116, 132))
	add_child(nick)

	var apply := _button("ПРИМЕНИТЬ", Vector2(208, 110), Vector2(106, 16))
	apply.pressed.connect(func() -> void:
		Settings.nick = nick.text.strip_edges()
		Settings.save_data()
		apply.text = "ОК"
	)

	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(4, 18)
	_scroll.size = Vector2(312, 88)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 2)
	_scroll.add_child(list)

	var game_box := _section(list, "ИГРА")
	_row(game_box, func() -> String: return "СЛОЖНОСТЬ: " + ("КОШМАР" if Settings.nightmare else "ТИХО"), _toggle_difficulty)

	var screen_box := _section(list, "ЭКРАН")
	_row(screen_box, func() -> String: return "РАЗМЕР ТЕКСТА: " + ["МЕЛКИЙ", "ОБЫЧНЫЙ", "КРУПНЫЙ", "ОЧ. КРУПНЫЙ"][Settings.text_scale], _cycle_text)
	_row(screen_box, func() -> String: return "РАЗМЕР ИНТЕРФЕЙСА: " + str(int(round(Settings.ui_mult() * 120))) + "%", _cycle_ui)
	_row(screen_box, func() -> String: return "ПОЛНЫЙ ЭКРАН: " + _on_off(Settings.fullscreen), _toggle_fullscreen)
	_row(screen_box, func() -> String: return "ЗЕРНО И ПОМЕХИ: " + _on_off(Settings.grain_on), _toggle_grain)
	_row(screen_box, func() -> String: return "ВИНЬЕТКА: " + _on_off(Settings.vignette_on), _toggle_vignette)
	_row(screen_box, func() -> String: return "ТРЯСКА: " + _on_off(Settings.shake_on), _toggle_shake)

	var sound_box := _section(list, "ЗВУК")
	_row(sound_box, func() -> String: return "ЗВУК: " + _on_off(Settings.sound_on), _toggle_sound)
	_row(sound_box, func() -> String: return "ГРОМКОСТЬ: " + ["ТИХО", "СРЕДНЕ", "ГРОМКО"][Settings.volume], _cycle_volume)

	var hud_box := _section(list, "ПОДСКАЗКИ")
	_row(hud_box, func() -> String: return "ПОДСКАЗКИ: " + _on_off(Settings.hints_on), _toggle_hints)
	_row(hud_box, func() -> String: return "ТАЙМЕР: " + _on_off(Settings.timer_on), _toggle_timer)
	_row(hud_box, func() -> String: return "СЕРДЦЕБИЕНИЕ: " + _on_off(Settings.heartbeat_on), _toggle_heart)
	_row(hud_box, func() -> String: return "ПОКАЗ ШУМА: " + _on_off(Settings.show_noise), _toggle_noise)

	var touch_box := _section(list, "МОБИЛЬНОЕ")
	_row(touch_box, func() -> String: return "МОБ. КНОПКИ: " + ["АВТО", "ВКЛ", "ВЫКЛ"][Settings.touch_mode], _cycle_touch)
	var edit := _row_button(touch_box, "УПРАВЛЕНИЕ: РАСПОЛОЖЕНИЕ И РАЗМЕР", _open_controls)

	_reset_btn = _button("СБРОСИТЬ", Vector2(6, 146), Vector2(112, 18))
	_reset_btn.pressed.connect(_on_reset)
	var save_btn := _button("СОХРАНИТЬ", Vector2(122, 146), Vector2(108, 18))
	save_btn.pressed.connect(func() -> void:
		Settings.nick = nick.text.strip_edges()
		Settings.save_data()
		save_btn.text = "СОХРАНЕНО"
		Sound.play(self, Sound.bell(), -16.0)
	)
	var back := _button("НАЗАД", Vector2(234, 146), Vector2(78, 18))
	back.pressed.connect(_close)


func _section(parent: Node, title: String) -> VBoxContainer:
	var head := Button.new()
	head.text = "[+] " + title
	head.custom_minimum_size = Vector2(0, 14)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_theme_font_override("font", Art.crisp_font())
	head.add_theme_font_size_override("font_size", _fs(9))
	head.add_theme_color_override("font_color", Color8(235, 220, 180))
	head.add_theme_stylebox_override("normal", _style(Color8(22, 20, 30), Color8(64, 56, 72)))
	head.add_theme_stylebox_override("hover", _style(Color8(32, 28, 36), Color8(110, 92, 62)))
	head.add_theme_stylebox_override("focus", _style(Color8(32, 28, 26), Color8(180, 150, 86)))
	parent.add_child(head)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 2)
	body.hide()
	parent.add_child(body)

	head.pressed.connect(func() -> void:
		body.visible = not body.visible
		head.text = ("[-] " if body.visible else "[+] ") + title
		Sound.play(self, Sound.blip(), -22.0)
	)
	return body


func _row(parent: Node, get_text: Callable, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = get_text.call()
	b.custom_minimum_size = Vector2(0, 14)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_override("font", Art.crisp_font())
	b.add_theme_font_size_override("font_size", _fs(9))
	b.add_theme_color_override("font_color", Color8(196, 190, 206))
	b.add_theme_color_override("font_focus_color", Color8(255, 240, 200))
	b.add_theme_stylebox_override("normal", _style(Color8(16, 15, 22), Color8(44, 40, 54)))
	b.add_theme_stylebox_override("hover", _style(Color8(28, 24, 30), Color8(110, 92, 62)))
	b.add_theme_stylebox_override("focus", _style(Color8(32, 28, 26), Color8(180, 150, 86)))
	b.pressed.connect(func() -> void:
		on_press.call()
		Settings.save_data()
		b.text = get_text.call()
		Sound.play(self, Sound.blip(), -18.0)
		changed.emit()
	)
	parent.add_child(b)
	return b


func _row_button(parent: Node, text: String, on_press: Callable) -> Button:
	var b := _row(parent, func() -> String: return text, on_press)
	b.add_theme_color_override("font_color", Color8(220, 200, 150))
	return b


func _blur_row(parent: Node) -> void:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	parent.add_child(box)

	var label := Label.new()
	label.text = "РАЗМЫТИЕ ТЕКСТА"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", Art.crisp_font())
	label.add_theme_font_size_override("font_size", _fs(9))
	label.add_theme_color_override("font_color", Color8(196, 190, 206))
	box.add_child(label)

	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 5
	slider.value = Settings.text_blur
	slider.custom_minimum_size = Vector2(80, 14)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(slider)

	var value_label := Label.new()
	value_label.text = "%d%%" % Settings.text_blur
	value_label.custom_minimum_size = Vector2(28, 0)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value_label.add_theme_font_override("font", Art.crisp_font())
	value_label.add_theme_font_size_override("font_size", _fs(9))
	value_label.add_theme_color_override("font_color", Color8(196, 190, 206))
	box.add_child(value_label)

	var pad := Control.new()
	pad.custom_minimum_size = Vector2(14, 0)
	box.add_child(pad)

	slider.value_changed.connect(func(v: float) -> void:
		Settings.text_blur = int(v)
		value_label.text = "%d%%" % Settings.text_blur
		needs_reload = true
		_refresh_fonts()
		Settings.save_data()
	)


func _refresh_fonts() -> void:
	for node in find_children("*", "Control", true, false):
		if node is Label or node is Button:
			node.add_theme_font_override("font", Art.crisp_font())


func _open_controls() -> void:
	var panel = preload("res://controls_panel.gd").new()
	add_child(panel)


func _button(text: String, pos: Vector2, size: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = size
	b.size = size
	b.add_theme_font_override("font", Art.crisp_font())
	b.add_theme_font_size_override("font_size", _fs(9))
	b.add_theme_color_override("font_color", Color8(190, 184, 200))
	b.add_theme_color_override("font_focus_color", Color8(255, 240, 200))
	b.add_theme_stylebox_override("normal", _style(Color8(18, 16, 24), Color8(48, 42, 58)))
	b.add_theme_stylebox_override("focus", _style(Color8(32, 28, 26), Color8(180, 150, 86)))
	b.add_theme_stylebox_override("hover", _style(Color8(28, 24, 30), Color8(110, 92, 62)))
	add_child(b)
	return b


func _style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.content_margin_left = 5
	sb.content_margin_right = 5
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	return sb


func _on_off(value: bool) -> String:
	return "ВКЛ" if value else "ВЫКЛ"


func _toggle_sound() -> void:
	Settings.sound_on = not Settings.sound_on
	changed.emit()


func _cycle_volume() -> void:
	Settings.volume = (Settings.volume + 1) % 3


func _cycle_text() -> void:
	Settings.text_scale = (Settings.text_scale + 1) % Settings.TEXT_SCALES.size()
	needs_reload = true


func _cycle_ui() -> void:
	Settings.ui_scale = (Settings.ui_scale + 1) % Settings.UI_SCALES.size()
	needs_reload = true


func _toggle_shake() -> void:
	Settings.shake_on = not Settings.shake_on


func _toggle_grain() -> void:
	Settings.grain_on = not Settings.grain_on


func _toggle_noise() -> void:
	Settings.show_noise = not Settings.show_noise


func _cycle_touch() -> void:
	Settings.touch_mode = (Settings.touch_mode + 1) % 3
	needs_reload = true


func _toggle_vignette() -> void:
	Settings.vignette_on = not Settings.vignette_on


func _toggle_fullscreen() -> void:
	Settings.fullscreen = not Settings.fullscreen
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if Settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)


func _toggle_hints() -> void:
	Settings.hints_on = not Settings.hints_on


func _toggle_timer() -> void:
	Settings.timer_on = not Settings.timer_on


func _toggle_heart() -> void:
	Settings.heartbeat_on = not Settings.heartbeat_on


func _toggle_difficulty() -> void:
	Settings.nightmare = not Settings.nightmare


func _on_reset() -> void:
	if _reset_armed:
		Settings.reset_progress()
		_reset_armed = false
		_reset_btn.text = "СБРОШЕНО"
		Sound.play(self, Sound.bell(), -14.0)
		return
	_reset_armed = true
	_reset_btn.text = "ТОЧНО?"
	Sound.play(self, Sound.blip(), -14.0, 0.6)
	await get_tree().create_timer(3.0).timeout
	if _reset_armed:
		_reset_armed = false
		_reset_btn.text = "СБРОСИТЬ"


func _unhandled_input(event: InputEvent) -> void:
	if InputMap.has_action("menu") and event.is_action_pressed("menu"):
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	closed.emit()
	queue_free()
