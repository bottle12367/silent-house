extends Control

signal closed

const Settings := preload("res://settings.gd")
const Art := preload("res://art_h.gd")
const Sound := preload("res://sound.gd")

var _coins: Label
var _buttons := {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.03, 0.98)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var title := Label.new()
	title.text = "МАГАЗИН КЛАССОВ"
	title.position = Vector2(0, 4)
	title.size = Vector2(320, 14)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", Art.crisp_font())
	title.add_theme_font_size_override("font_size", Art.ui_fs(12))
	title.add_theme_color_override("font_color", Color8(235, 228, 210))
	add_child(title)

	_coins = Label.new()
	_coins.position = Vector2(0, 20)
	_coins.size = Vector2(320, 10)
	_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_coins.add_theme_font_override("font", Art.crisp_font())
	_coins.add_theme_font_size_override("font_size", Art.ui_fs(9))
	_coins.add_theme_color_override("font_color", Color8(240, 214, 140))
	add_child(_coins)

	var box := VBoxContainer.new()
	box.position = Vector2(14, 34)
	box.size = Vector2(292, 106)
	box.add_theme_constant_override("separation", 2)
	add_child(box)

	for item in Settings.shop_items():
		var b := Button.new()
		b.custom_minimum_size = Vector2(292, 16)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_override("font", Art.crisp_font())
		b.add_theme_font_size_override("font_size", Art.ui_fs(9))
		b.add_theme_color_override("font_color", Color8(210, 204, 220))
		b.add_theme_color_override("font_focus_color", Color8(255, 240, 200))
		b.pressed.connect(_buy.bind(int(item["id"])))
		box.add_child(b)
		_buttons[int(item["id"])] = b

	var back := Button.new()
	back.text = "НАЗАД"
	back.position = Vector2(110, 146)
	back.size = Vector2(100, 18)
	back.custom_minimum_size = Vector2(100, 18)
	back.add_theme_font_override("font", Art.crisp_font())
	back.add_theme_font_size_override("font_size", Art.ui_fs(9))
	back.pressed.connect(func() -> void: closed.emit())
	add_child(back)

	_refresh()


func _buy(id: int) -> void:
	if Settings.buy_skin(id):
		Sound.play(self, Sound.pickup(), -14.0)
	else:
		Sound.play(self, Sound.blip(), -18.0, 0.5)
	_refresh()


func _refresh() -> void:
	_coins.text = "Монеты: %d" % Settings.coins
	for item in Settings.shop_items():
		var id := int(item["id"])
		var b: Button = _buttons[id]
		var state := ""
		if Settings.skin == id:
			state = " · НАДЕТО"
		elif Settings.owns(id):
			state = " · ЕСТЬ"
		else:
			state = " · %d" % int(item["cost"])
		b.text = "%s%s\n%s" % [item["name"], state, item["desc"]]
