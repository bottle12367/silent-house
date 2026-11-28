extends Control

signal closed

const Settings := preload("res://settings.gd")
const SideArt := preload("res://art_side.gd")
const Art := preload("res://art_h.gd")

const DEFS := {
	"left": {"text": "<", "action": "left"},
	"right": {"text": ">", "action": "right"},
	"jump": {"text": "^", "action": "jump"},
	
	
	"crouch": {"text": "▼", "action": "crouch"},
	"light": {"text": "F", "action": "light"},
	"interact": {"text": "E", "action": "interact"},
}

var _buttons := {}
var _slider: HSlider


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS

	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.03, 0.05, 0.97)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var title := Label.new()
	title.text = "УПРАВЛЕНИЕ"
	title.position = Vector2(0, 4)
	title.size = Vector2(320, 14)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", Art.crisp_font())
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color8(235, 228, 210))
	add_child(title)

	var hint := Label.new()
	hint.text = "Тяни кнопки пальцем или мышью"
	hint.position = Vector2(0, 20)
	hint.size = Vector2(320, 10)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_override("font", Art.crisp_font())
	hint.add_theme_font_size_override("font_size", 8)
	hint.add_theme_color_override("font_color", Color8(150, 146, 160))
	add_child(hint)

	for id in DEFS:
		var b := Button.new()
		b.text = DEFS[id]["text"]
		if id == "light":
			b.text = ""
			b.icon = SideArt.flashlight_texture()
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_override("font", Art.crisp_font())
		b.add_theme_font_size_override("font_size", 10)
		b.add_theme_stylebox_override("normal", _pad(Color(0.08, 0.08, 0.12, 0.78)))
		b.add_theme_stylebox_override("hover", _pad(Color(0.16, 0.14, 0.20, 0.88)))
		b.add_theme_stylebox_override("pressed", _pad(Color(0.24, 0.20, 0.16, 0.92)))
		b.size = _size()
		b.position = Settings.touch_pos.get(id, Vector2(40, 140))
		b.gui_input.connect(_drag.bind(b))
		add_child(b)
		_buttons[id] = b

	var size_label := Label.new()
	size_label.text = "РАЗМЕР"
	size_label.position = Vector2(12, 164)
	size_label.add_theme_font_override("font", Art.crisp_font())
	size_label.add_theme_font_size_override("font_size", 8)
	size_label.add_theme_color_override("font_color", Color8(196, 190, 206))
	add_child(size_label)

	_slider = HSlider.new()
	_slider.min_value = 0.7
	_slider.max_value = 2.0
	_slider.step = 0.05
	_slider.value = Settings.touch_scale
	_slider.position = Vector2(64, 162)
	_slider.size = Vector2(130, 12)
	_slider.value_changed.connect(_on_size)
	add_child(_slider)

	var back := Button.new()
	back.text = "ГОТОВО"
	back.position = Vector2(242, 158)
	back.custom_minimum_size = Vector2(68, 16)
	back.size = Vector2(68, 16)
	back.add_theme_font_override("font", Art.crisp_font())
	back.add_theme_font_size_override("font_size", 9)
	back.pressed.connect(_finish)
	add_child(back)


func _pad(bg: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = Color(0.62, 0.56, 0.48, 0.85)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	return sb


func _size() -> Vector2:
	var s: float = 26.0 * float(Settings.touch_scale)
	return Vector2(s, s)


func _on_size(value: float) -> void:
	Settings.touch_scale = value
	for id in _buttons:
		var b: Button = _buttons[id]
		b.size = _size()
		b.position = b.position.clamp(Vector2.ZERO, Vector2(320, 180) - b.size)


func _drag(event: InputEvent, b: Button) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		b.position = (b.position + event.relative).clamp(Vector2.ZERO, Vector2(320, 180) - b.size)
	elif event is InputEventScreenDrag:
		b.position = (b.position + event.relative).clamp(Vector2.ZERO, Vector2(320, 180) - b.size)


func _finish() -> void:
	for id in _buttons:
		Settings.touch_pos[id] = (_buttons[id] as Button).position
	Settings.save_data()
	closed.emit()
	queue_free()
