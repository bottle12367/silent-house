extends CanvasLayer

const Art := preload("res://art_h.gd")
const Settings := preload("res://settings.gd")
const Sound := preload("res://sound.gd")

var resume_button: Button
var restart_button: Button
var sound_button: Button
var menu_button: Button
var title_label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 30
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.01, 0.02, 0.92)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var title := Label.new()
	title.text = "ПАУЗА"
	title.position = Vector2(0, 20)
	title.size = Vector2(320, 18)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", Art.crisp_font())
	title.add_theme_font_size_override("font_size", Art.ui_fs(14))
	title.add_theme_color_override("font_color", Color8(235, 228, 210))
	add_child(title)
	title_label = title

	var box := VBoxContainer.new()
	box.position = Vector2(90, 40)
	box.add_theme_constant_override("separation", 2)
	add_child(box)

	resume_button = _button(box, "ПРОДОЛЖИТЬ")
	restart_button = _button(box, "ЗАНОВО")
	sound_button = _button(box, "ЗВУК: ВКЛ")
	menu_button = _button(box, "В МЕНЮ")

	resume_button.pressed.connect(close)
	restart_button.pressed.connect(_restart)
	sound_button.pressed.connect(_toggle_sound)
	menu_button.pressed.connect(_to_menu)

	resume_button.focus_neighbor_bottom = resume_button.get_path_to(restart_button)
	restart_button.focus_neighbor_top = restart_button.get_path_to(resume_button)
	restart_button.focus_neighbor_bottom = restart_button.get_path_to(sound_button)
	sound_button.focus_neighbor_top = sound_button.get_path_to(restart_button)
	sound_button.focus_neighbor_bottom = sound_button.get_path_to(menu_button)
	menu_button.focus_neighbor_top = menu_button.get_path_to(sound_button)

	_update_sound()


func _button(parent: Node, text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(140, 24)
	b.add_theme_font_override("font", Art.crisp_font())
	b.add_theme_font_size_override("font_size", Art.ui_fs(10))
	b.add_theme_color_override("font_color", Color8(200, 194, 208))
	b.add_theme_color_override("font_focus_color", Color8(255, 240, 200))
	b.add_theme_color_override("font_hover_color", Color8(255, 240, 200))
	b.add_theme_stylebox_override("normal", _style(Color8(20, 18, 26), Color8(52, 46, 62)))
	b.add_theme_stylebox_override("hover", _style(Color8(34, 28, 36), Color8(120, 100, 70)))
	b.add_theme_stylebox_override("focus", _style(Color8(38, 32, 30), Color8(190, 160, 90)))
	b.add_theme_stylebox_override("pressed", _style(Color8(48, 38, 30), Color8(220, 190, 110)))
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


func open() -> void:
	if visible:
		return
	visible = true
	if title_label:
		var parent := get_parent()
		var map := "ИГРА"
		var seconds := 0.0
		if parent:
			if parent.get("map_name") != null:
				map = str(parent.get("map_name"))
			if parent.get("run_time") != null:
				seconds = float(parent.get("run_time"))
		title_label.text = "ПАУЗА · %s · %s" % [map, Settings.format_time(seconds)]
	get_tree().paused = true
	resume_button.grab_focus()
	Sound.play(self, Sound.blip(), -20.0)


func close() -> void:
	visible = false
	get_tree().paused = false


func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")


func _toggle_sound() -> void:
	Settings.sound_on = not Settings.sound_on
	_update_sound()
	Sound.play(self, Sound.blip(), -16.0)
	if get_parent().has_method("apply_sound_setting"):
		get_parent().apply_sound_setting()


func _update_sound() -> void:
	sound_button.text = "ЗВУК: ВКЛ" if Settings.sound_on else "ЗВУК: ВЫКЛ"


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("menu"):
		close()
		get_viewport().set_input_as_handled()
