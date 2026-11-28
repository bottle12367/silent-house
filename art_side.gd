extends RefCounted

const Base := preload("res://art_h.gd")

const PLAYER_ROWS := [
	"...1111...",
	"..155551..",
	"..155551..",
	"..172271..",
	"..122221..",
	"...1111...",
	".13333331.",
	".13333331.",
	".13333331.",
	"..133331..",
	"..144441..",
	"..144441..",
	"..144441..",
	"..166661..",
]

const PLAYER_PALETTE := {
	"1": Color8(18, 16, 26),
	"2": Color8(226, 190, 150),
	"3": Color8(86, 102, 110),
	"4": Color8(54, 56, 72),
	"5": Color8(110, 80, 60),
	"6": Color8(226, 226, 236),
	"7": Color8(30, 28, 40),
}

const GUARD_ROWS := [
	"....111111....",
	"...11111111...",
	"...11111111...",
	"...12222221...",
	"...12722721...",
	"...12222221...",
	"....111111....",
	"...11111111...",
	"..1111111111..",
	".111111111111.",
	".111113311111.",
	".111113311111.",
	".111111111111.",
	".111111111111.",
	".111111111111.",
	".111111111111.",
	"..1111111111..",
	"..1111111111..",
	"..1111111111..",
	"...11111111...",
	"...11111111...",
	"....111111....",
]

const GUARD_PALETTE := {
	"1": Color8(18, 16, 24),
	"2": Color8(200, 194, 178),
	"3": Color8(150, 44, 44),
	"7": Color8(230, 240, 255),
}

const ENTITY_ROWS := [
	"....111111....",
	"...11111111...",
	"..1111111111..",
	"..1111111111..",
	"..1122112211..",
	"..1111111111..",
	"..1111111111..",
	"..1111111111..",
	"..1111111111..",
	"...11111111...",
	"...11111111...",
	"..1111111111..",
	"..1111111111..",
	".111111111111.",
	".111111111111.",
	"11111111111111",
	"11111111111111",
	".111111111111.",
	"..1111111111..",
	"...11111111...",
]

const ENTITY_PALETTE := {
	"1": Color8(13, 11, 20),
	"2": Color8(196, 208, 220),
}

const NOTE_ROWS := [
	".1111.",
	"1wwww1",
	"1wllw1",
	"1wllw1",
	"1wwww1",
	".1111.",
]

const NOTE_PALETTE := {
	"1": Color8(30, 27, 34),
	"w": Color8(206, 200, 176),
	"l": Color8(90, 84, 74),
}


static func sprite(rows: Array, palette: Dictionary) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Base.texture(rows, palette)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return s


static func player_sprite() -> Sprite2D:
	return sprite(PLAYER_ROWS, PLAYER_PALETTE)


static func guard_sprite() -> Sprite2D:
	return sprite(GUARD_ROWS, GUARD_PALETTE)


static func entity_sprite() -> Sprite2D:
	return sprite(ENTITY_ROWS, ENTITY_PALETTE)


static func note_sprite() -> Sprite2D:
	return sprite(NOTE_ROWS, NOTE_PALETTE)


static func table_texture() -> ImageTexture:
	var img := Image.create_empty(20, 12, false, Image.FORMAT_RGBA8)
	var wood := Color8(112, 82, 52)
	var dark := Color8(56, 39, 24)
	for y in 4:
		for x in 20:
			img.set_pixel(x, y, wood)
	for x in 20:
		img.set_pixel(x, 0, dark)
		img.set_pixel(x, 3, dark)
	for y in range(4, 12):
		img.set_pixel(2, y, wood)
		img.set_pixel(3, y, wood)
		img.set_pixel(16, y, wood)
		img.set_pixel(17, y, wood)
	return ImageTexture.create_from_image(img)


static func chair_texture() -> ImageTexture:
	var img := Image.create_empty(8, 12, false, Image.FORMAT_RGBA8)
	var wood := Color8(104, 76, 48)
	for y in 8:
		img.set_pixel(1, y, wood)
		img.set_pixel(2, y, wood)
	for y in range(6, 9):
		for x in range(1, 7):
			img.set_pixel(x, y, wood)
	for y in range(9, 12):
		img.set_pixel(1, y, wood)
		img.set_pixel(6, y, wood)
	return ImageTexture.create_from_image(img)


static func shelf_texture() -> ImageTexture:
	var img := Image.create_empty(14, 28, false, Image.FORMAT_RGBA8)
	var frame := Color8(54, 40, 28)
	var shelf := Color8(78, 58, 40)
	var back := Color8(24, 18, 14)
	for y in 28:
		for x in 14:
			var c := back
			if x < 2 or x > 11 or y < 2 or y > 25:
				c = frame
			elif y == 9 or y == 17:
				c = shelf
			img.set_pixel(x, y, c)
	for row in 3:
		var base_y := 2 + row * 8
		for x in range(2, 12):
			var bh := 4 + (x + row) % 3
			for i in bh:
				img.set_pixel(x, base_y + 6 - i, Color8(120, 70, 60) if (x + row) % 2 == 0 else Color8(70, 100, 130))
	return ImageTexture.create_from_image(img)


static func rug_texture() -> ImageTexture:
	var img := Image.create_empty(32, 4, false, Image.FORMAT_RGBA8)
	var edge := Color8(128, 44, 44)
	var body := Color8(88, 32, 38)
	var gold := Color8(190, 156, 82)
	for y in 4:
		for x in 32:
			var c := body
			if y == 0 or y == 3 or x == 0 or x == 31:
				c = edge
			elif x % 5 == 0:
				c = gold
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func door_texture() -> ImageTexture:
	var img := Image.create_empty(16, 24, false, Image.FORMAT_RGBA8)
	var wood := Color8(74, 54, 40)
	var dark := Color8(40, 28, 22)
	var brass := Color8(196, 172, 96)
	for y in 24:
		for x in 16:
			var c := wood
			if x == 0 or x == 15 or y == 0 or y == 23:
				c = dark
			elif y == 10 or y == 11:
				c = dark
			img.set_pixel(x, y, c)
	img.set_pixel(12, 14, brass)
	img.set_pixel(12, 15, brass)
	return ImageTexture.create_from_image(img)


static func elevator_texture() -> ImageTexture:
	var img := Image.create_empty(20, 26, false, Image.FORMAT_RGBA8)
	var steel := Color8(96, 100, 112)
	var dark := Color8(40, 42, 52)
	var lamp := Color8(220, 200, 120)
	for y in 26:
		for x in 20:
			var c := steel
			if x < 2 or x > 17 or y < 2 or y > 23:
				c = dark
			elif x == 9 or x == 10:
				c = dark
			img.set_pixel(x, y, c)
	for x in range(4, 16):
		img.set_pixel(x, 3, lamp)
	return ImageTexture.create_from_image(img)


static func fuse_texture() -> ImageTexture:
	var img := Image.create_empty(10, 12, false, Image.FORMAT_RGBA8)
	var metal := Color8(110, 114, 124)
	var dark := Color8(50, 52, 62)
	var red := Color8(220, 70, 60)
	for y in 12:
		for x in 10:
			var c := metal
			if x == 0 or x == 9 or y == 0 or y == 11:
				c = dark
			img.set_pixel(x, y, c)
	for y in range(4, 9):
		img.set_pixel(4, y, dark)
		img.set_pixel(5, y, dark)
	img.set_pixel(7, 3, red)
	return ImageTexture.create_from_image(img)


static func key_texture() -> ImageTexture:
	var img := Image.create_empty(8, 5, false, Image.FORMAT_RGBA8)
	var gold := Color8(214, 180, 80)
	for p in [Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(3, 1), Vector2i(0, 2), Vector2i(3, 2), Vector2i(1, 3), Vector2i(2, 3), Vector2i(4, 2), Vector2i(5, 2), Vector2i(6, 2), Vector2i(6, 1), Vector2i(7, 2)]:
		img.set_pixel(p.x, p.y, gold)
	return ImageTexture.create_from_image(img)


static func radio_texture() -> ImageTexture:
	var img := Image.create_empty(12, 8, false, Image.FORMAT_RGBA8)
	var wood := Color8(92, 64, 40)
	var dark := Color8(46, 32, 22)
	var speaker := Color8(60, 56, 50)
	var knob := Color8(200, 190, 150)
	for y in 8:
		for x in 12:
			var c := wood
			if x == 0 or x == 11 or y == 0 or y == 7:
				c = dark
			img.set_pixel(x, y, c)
	for y in range(2, 6):
		for x in range(2, 7):
			img.set_pixel(x, y, speaker)
	img.set_pixel(9, 2, knob)
	img.set_pixel(10, 2, knob)
	return ImageTexture.create_from_image(img)


static func journal_texture() -> ImageTexture:
	var img := Image.create_empty(8, 10, false, Image.FORMAT_RGBA8)
	var paper := Color8(206, 200, 176)
	var ink := Color8(90, 84, 74)
	var cover := Color8(30, 27, 34)
	for y in 10:
		for x in 8:
			var c := paper
			if x == 0 or x == 7 or y == 0 or y == 9:
				c = cover
			img.set_pixel(x, y, c)
	for y in [2, 4, 6]:
		for x in range(2, 6):
			img.set_pixel(x, y, ink)
	return ImageTexture.create_from_image(img)


static func panel_texture() -> ImageTexture:
	var img := Image.create_empty(10, 12, false, Image.FORMAT_RGBA8)
	var metal := Color8(120, 124, 134)
	var dark := Color8(54, 56, 66)
	var green := Color8(120, 210, 120)
	for y in 12:
		for x in 10:
			var c := metal
			if x == 0 or x == 9 or y == 0 or y == 11:
				c = dark
			img.set_pixel(x, y, c)
	img.set_pixel(3, 3, green)
	img.set_pixel(6, 3, dark)
	img.set_pixel(3, 6, dark)
	img.set_pixel(6, 6, dark)
	return ImageTexture.create_from_image(img)


static func stair_texture() -> ImageTexture:
	var img := Image.create_empty(24, 5, false, Image.FORMAT_RGBA8)
	var wood := Color8(118, 88, 56)
	var dark := Color8(62, 44, 28)
	for y in 5:
		for x in 24:
			var c := wood
			if y == 0 or y == 4:
				c = dark
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func rail_texture() -> ImageTexture:
	var img := Image.create_empty(56, 56, false, Image.FORMAT_RGBA8)
	var wood := Color8(96, 70, 46)
	for i in 50:
		img.set_pixel(3 + i, 51 - i, wood)
		img.set_pixel(4 + i, 51 - i, wood)
	for x in [3, 20, 37, 53]:
		var top: int = 51 - (x - 3)
		for j in 12:
			if top + j < 56:
				img.set_pixel(x, top + j, wood)
	return ImageTexture.create_from_image(img)


static func sofa_texture() -> ImageTexture:
	var img := Image.create_empty(30, 16, false, Image.FORMAT_RGBA8)
	var body := Color8(72, 58, 78)
	var dark := Color8(38, 30, 44)
	var cushion := Color8(92, 76, 98)
	for y in 16:
		for x in 30:
			var c := body
			if x == 0 or x == 29 or y == 0 or y == 15:
				c = dark
			elif y < 6:
				c = cushion
			img.set_pixel(x, y, c)
	for y in range(6, 16):
		img.set_pixel(0, y, dark)
		img.set_pixel(29, y, dark)
	return ImageTexture.create_from_image(img)


static func plant_texture() -> ImageTexture:
	var img := Image.create_empty(12, 18, false, Image.FORMAT_RGBA8)
	var pot := Color8(120, 74, 52)
	var pot_dark := Color8(74, 44, 30)
	var leaf := Color8(70, 130, 70)
	var leaf_dark := Color8(40, 90, 48)
	for y in range(12, 18):
		for x in range(2, 10):
			img.set_pixel(x, y, pot_dark if x < 3 else pot)
	for p in [Vector2i(5, 0), Vector2i(6, 0), Vector2i(4, 1), Vector2i(7, 1), Vector2i(2, 3), Vector2i(9, 3), Vector2i(3, 5), Vector2i(8, 5), Vector2i(1, 7), Vector2i(10, 7), Vector2i(4, 9), Vector2i(7, 9), Vector2i(5, 11), Vector2i(6, 11)]:
		img.set_pixel(p.x, p.y, leaf)
	for p in [Vector2i(5, 2), Vector2i(4, 4), Vector2i(7, 4), Vector2i(3, 6), Vector2i(8, 6), Vector2i(2, 8), Vector2i(9, 8), Vector2i(5, 10), Vector2i(6, 8)]:
		img.set_pixel(p.x, p.y, leaf_dark)
	return ImageTexture.create_from_image(img)


static func stool_texture() -> ImageTexture:
	var img := Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
	var wood := Color8(104, 76, 48)
	for x in 8:
		img.set_pixel(x, 1, wood)
		img.set_pixel(x, 2, wood)
	for y in range(3, 8):
		img.set_pixel(1, y, wood)
		img.set_pixel(6, y, wood)
	return ImageTexture.create_from_image(img)


static func desk_texture() -> ImageTexture:
	var img := Image.create_empty(30, 12, false, Image.FORMAT_RGBA8)
	var wood := Color8(104, 76, 50)
	var dark := Color8(54, 36, 22)
	var top := Color8(126, 94, 60)
	for y in 12:
		for x in 30:
			var c := wood
			if y < 4:
				c = top
			if x < 2 or x > 27 or y == 3 or y == 11:
				c = dark
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func suitcase_texture() -> ImageTexture:
	var img := Image.create_empty(12, 9, false, Image.FORMAT_RGBA8)
	var body := Color8(96, 64, 40)
	var dark := Color8(48, 30, 20)
	var brass := Color8(196, 172, 96)
	for y in 9:
		for x in 12:
			var c := body
			if x == 0 or x == 11 or y == 0 or y == 8:
				c = dark
			img.set_pixel(x, y, c)
	for x in range(4, 8):
		img.set_pixel(x, 0, dark)
	img.set_pixel(3, 4, brass)
	img.set_pixel(8, 4, brass)
	return ImageTexture.create_from_image(img)


static func hotel_door_texture() -> ImageTexture:
	var img := Image.create_empty(12, 22, false, Image.FORMAT_RGBA8)
	var wood := Color8(66, 48, 38)
	var dark := Color8(38, 26, 20)
	var brass := Color8(196, 172, 96)
	for y in 22:
		for x in 12:
			var c := wood
			if x == 0 or x == 11 or y == 0 or y == 21:
				c = dark
			img.set_pixel(x, y, c)
	for x in range(3, 7):
		img.set_pixel(x, 5, brass)
	img.set_pixel(9, 12, brass)
	return ImageTexture.create_from_image(img)


static func window_texture() -> ImageTexture:
	var img := Image.create_empty(22, 20, false, Image.FORMAT_RGBA8)
	var frame := Color8(86, 64, 46)
	var dark := Color8(46, 34, 24)
	var sky := Color8(26, 32, 48)
	var glass := Color8(38, 46, 66)
	var hint := Color8(56, 66, 88)
	for y in 20:
		for x in 22:
			var c := frame
			if x > 1 and x < 20 and y > 1 and y < 18:
				c = glass
			img.set_pixel(x, y, c)
	for y in range(2, 18):
		for x in range(2, 20):
			if (x + y) % 9 == 0:
				img.set_pixel(x, y, hint)
	for x in 22:
		img.set_pixel(x, 0, dark)
		img.set_pixel(x, 19, dark)
	for y in 20:
		img.set_pixel(0, y, dark)
		img.set_pixel(21, y, dark)
	for y in range(2, 18):
		img.set_pixel(10, y, frame)
		img.set_pixel(11, y, frame)
	for x in range(2, 20):
		img.set_pixel(x, 9, frame)
		img.set_pixel(x, 10, frame)
	img.set_pixel(14, 3, sky)
	return ImageTexture.create_from_image(img)


static func cat_texture() -> ImageTexture:
	var img := Image.create_empty(10, 7, false, Image.FORMAT_RGBA8)
	var body := Color8(18, 16, 24)
	var eye := Color8(210, 200, 120)
	for y in 7:
		for x in 10:
			img.set_pixel(x, y, Color(0, 0, 0, 0))
	for x in range(2, 8):
		img.set_pixel(x, 2, body)
		img.set_pixel(x, 3, body)
		img.set_pixel(x, 4, body)
	img.set_pixel(1, 3, body)
	img.set_pixel(8, 3, body)
	img.set_pixel(7, 1, body)
	img.set_pixel(8, 1, body)
	img.set_pixel(2, 5, body)
	img.set_pixel(6, 5, body)
	img.set_pixel(1, 0, body)
	img.set_pixel(2, 0, body)
	img.set_pixel(1, 1, body)
	img.set_pixel(8, 4, eye)
	return ImageTexture.create_from_image(img)


static func pendulum_texture() -> ImageTexture:
	var img := Image.create_empty(3, 14, false, Image.FORMAT_RGBA8)
	var rod := Color8(150, 126, 78)
	var bob := Color8(196, 168, 96)
	for y in 12:
		img.set_pixel(1, y, rod)
	for x in 3:
		for y in range(11, 14):
			img.set_pixel(x, y, bob)
	return ImageTexture.create_from_image(img)


static func box_texture() -> ImageTexture:
	var img := Image.create_empty(22, 16, false, Image.FORMAT_RGBA8)
	var card := Color8(148, 110, 64)
	var dark := Color8(92, 64, 34)
	var tape := Color8(196, 180, 128)
	for y in 16:
		for x in 22:
			var c := card
			if x == 0 or x == 21 or y == 0 or y == 15:
				c = dark
			elif y == 5:
				c = dark
			elif x == 10 or x == 11:
				c = tape
			img.set_pixel(x, y, c)
	img.set_pixel(3, 2, dark)
	img.set_pixel(18, 2, dark)
	return ImageTexture.create_from_image(img)


static func wardrobe_texture() -> ImageTexture:
	var img := Image.create_empty(16, 30, false, Image.FORMAT_RGBA8)
	var wood := Color8(78, 56, 40)
	var dark := Color8(38, 26, 20)
	var brass := Color8(196, 172, 96)
	for y in 30:
		for x in 16:
			var c := wood
			if x == 0 or x == 15 or y == 0 or y == 29:
				c = dark
			elif x == 7 or x == 8:
				c = dark
			img.set_pixel(x, y, c)
	for y in 6:
		img.set_pixel(2, 4 + y * 4, dark)
		img.set_pixel(13, 4 + y * 4, dark)
	img.set_pixel(6, 15, brass)
	img.set_pixel(9, 15, brass)
	return ImageTexture.create_from_image(img)


static func battery_texture() -> ImageTexture:
	var img := Image.create_empty(4, 7, false, Image.FORMAT_RGBA8)
	var body := Color8(84, 150, 96)
	var tip := Color8(196, 190, 170)
	var dark := Color8(34, 60, 42)
	for y in 7:
		for x in 4:
			img.set_pixel(x, y, body)
	img.set_pixel(0, 1, dark)
	img.set_pixel(3, 1, dark)
	img.set_pixel(1, 0, tip)
	img.set_pixel(2, 0, tip)
	img.set_pixel(1, 3, tip)
	img.set_pixel(2, 3, tip)
	return ImageTexture.create_from_image(img)


static func matchbox_texture() -> ImageTexture:
	var img := Image.create_empty(7, 5, false, Image.FORMAT_RGBA8)
	var box := Color8(150, 96, 54)
	var dark := Color8(74, 44, 26)
	var head := Color8(214, 84, 60)
	for y in 5:
		for x in 7:
			img.set_pixel(x, y, box)
	for x in 7:
		img.set_pixel(x, 0, dark)
		img.set_pixel(x, 4, dark)
	img.set_pixel(2, 2, head)
	img.set_pixel(4, 2, head)
	return ImageTexture.create_from_image(img)


static func curtain_texture() -> ImageTexture:
	var img := Image.create_empty(12, 28, false, Image.FORMAT_RGBA8)
	var cloth := Color8(66, 50, 62)
	var shade := Color8(44, 32, 42)
	var high := Color8(88, 66, 80)
	for y in 28:
		for x in 12:
			var c := cloth
			if x % 4 == 0:
				c = shade
			elif x % 4 == 2:
				c = high
			img.set_pixel(x, y, c)
	for x in 12:
		img.set_pixel(x, 3, shade)
	return ImageTexture.create_from_image(img)


static func carpet_texture() -> ImageTexture:
	var img := Image.create_empty(40, 4, false, Image.FORMAT_RGBA8)
	var body := Color8(74, 42, 44)
	var edge := Color8(112, 62, 60)
	var gold := Color8(150, 116, 66)
	for y in 4:
		for x in 40:
			var c := body
			if y == 0 or y == 3:
				c = edge
			elif (x + y) % 8 == 0:
				c = gold
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func armchair_texture() -> ImageTexture:
	var img := Image.create_empty(18, 14, false, Image.FORMAT_RGBA8)
	var body := Color8(84, 62, 66)
	var dark := Color8(44, 32, 36)
	var seat := Color8(104, 78, 82)
	for y in 14:
		for x in 18:
			var c := body
			if x == 0 or x == 17 or y == 0 or y == 13:
				c = dark
			elif y > 5 and y < 11 and x > 2 and x < 15:
				c = seat
			img.set_pixel(x, y, c)
	for y in range(9, 13):
		img.set_pixel(2, y, dark)
		img.set_pixel(15, y, dark)
	return ImageTexture.create_from_image(img)


static func floor_lamp_texture() -> ImageTexture:
	var img := Image.create_empty(8, 26, false, Image.FORMAT_RGBA8)
	var pole := Color8(92, 82, 74)
	var shade := Color8(196, 168, 108)
	var glow := Color8(255, 226, 160)
	for y in range(2, 25):
		img.set_pixel(3, y, pole)
		img.set_pixel(4, y, pole)
	for y in 6:
		for x in range(2, 6):
			img.set_pixel(x, y, shade)
	for y in range(2, 6):
		img.set_pixel(3, y, glow)
		img.set_pixel(4, y, glow)
	img.set_pixel(2, 25, pole)
	img.set_pixel(5, 25, pole)
	return ImageTexture.create_from_image(img)


static func flashlight_texture() -> ImageTexture:
	var img := Image.create_empty(10, 6, false, Image.FORMAT_RGBA8)
	var body := Color8(70, 74, 84)
	var lens := Color8(246, 228, 150)
	for y in 6:
		for x in 10:
			if x < 3:
				img.set_pixel(x, y, body if (y > 0 and y < 5) else Color(0, 0, 0, 0))
	for y in range(1, 5):
		img.set_pixel(8, y, lens)
		img.set_pixel(9, y, lens)
		img.set_pixel(7, y, body)
	return ImageTexture.create_from_image(img)

