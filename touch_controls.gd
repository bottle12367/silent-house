extends CanvasLayer

const Settings := preload("res://settings.gd")
const SideArt := preload("res://art_side.gd")

const DEFS := {
	"left": {"text": "<", "action": "left"},
	"right": {"text": ">", "action": "right"},
	"jump": {"text": "^", "action": "jump"},
	
	
	"crouch": {"text": "▼", "action": "crouch"},
	"light": {"text": "F", "action": "light"},
	"interact": {"text": "E", "action": "interact"},
}

var editing := false
var _buttons := {}
var _hint: Label


func _ready() -> void:
	layer = 6
	_build()


func _build() -> void:
	_hint = Label.new()
	_hint.text = "Тяни кнопки · +/− размер · F1 или Esc — сохранить"
	_hint.position = Vector2(0, 2)
	_hint.size = Vector2(320, 10)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 8)
	_hint.add_theme_color_override("font_color", Color8(240, 224, 160))
	_hint.visible = false
	add_child(_hint)
	for id in DEFS:
		var b := Button.new()
		b.text = DEFS[id]["text"]
		if id == "light":
			b.text = ""
			b.icon = SideArt.flashlight_texture()
		b.focus_mode = Control.FOCUS_NONE
		b.modulate = Color(1, 1, 1, 0.6)
		b.add_theme_font_size_override("font_size", 10)
		b.add_theme_stylebox_override("normal", _pad(Color(0.08, 0.08, 0.12, 0.78)))
		b.add_theme_stylebox_override("hover", _pad(Color(0.16, 0.14, 0.20, 0.88)))
		b.add_theme_stylebox_override("pressed", _pad(Color(0.24, 0.20, 0.16, 0.92)))
		b.size = _size()
		b.position = Settings.touch_pos.get(id, Vector2(40, 140))
		b.button_down.connect(_press.bind(DEFS[id]["action"]))
		b.button_up.connect(_release.bind(DEFS[id]["action"]))
		b.gui_input.connect(_drag.bind(b))
		add_child(b)
		_buttons[id] = b
	visible = false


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


func _press(action: String) -> void:
	if editing:
		return
	Input.action_press(action)


func _release(action: String) -> void:
	if editing:
		return
	Input.action_release(action)


func _drag(event: InputEvent, b: Button) -> void:
	if not editing:
		return
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		b.position = (b.position + event.relative).clamp(Vector2.ZERO, Vector2(320, 180) - b.size)
	elif event is InputEventScreenDrag:
		b.position = (b.position + event.relative).clamp(Vector2.ZERO, Vector2(320, 180) - b.size)


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F1:
		set_editing(not editing)
		return
	if not editing:
		return
	if event.keycode == KEY_EQUAL or event.keycode == KEY_KP_ADD:
		_set_scale(Settings.touch_scale + 0.1)
	elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
		_set_scale(Settings.touch_scale - 0.1)
	elif event.keycode == KEY_ESCAPE:
		set_editing(false)


func set_editing(value: bool) -> void:
	editing = value
	visible = value or Settings.touch_enabled()
	_hint.visible = value
	if not value:
		for id in _buttons:
			Settings.touch_pos[id] = (_buttons[id] as Button).position
		Settings.save_data()


func _set_scale(value: float) -> void:
	Settings.touch_scale = clampf(value, 0.7, 2.0)
	for id in _buttons:
		var b: Button = _buttons[id]
		b.size = _size()
		b.position = b.position.clamp(Vector2.ZERO, Vector2(320, 180) - b.size)
