extends RefCounted

const Settings := preload("res://settings.gd")


static func fs(base: int) -> int:
	return maxi(8, int(round(float(base) * Settings.text_mult())))


static func hud_fs(base: int) -> int:
	return maxi(8, int(round(float(base) * Settings.text_mult())))


static func ui_fs(base: int) -> int:
	return maxi(8, int(round(float(base) * Settings.text_mult())))


static func sprite(rows: Array, palette: Dictionary) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture(rows, palette)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return s


static func texture(rows: Array, palette: Dictionary) -> ImageTexture:
	var w: int = (rows[0] as String).length()
	var img := Image.create_empty(w, rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		var row: String = rows[y]
		assert(row.length() == w, "row %d has %d px, expected %d" % [y, row.length(), w])
		for x in w:
			var key := row[x]
			if palette.has(key):
				img.set_pixel(x, y, palette[key])
	return ImageTexture.create_from_image(img)


static func floor_texture(w: int, h: int) -> ImageTexture:
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var base := Color8(46, 42, 54)
	var seam := Color8(34, 31, 42)
	var hi := Color8(56, 51, 66)
	for y in h:
		var band := int(y / 8.0)
		for x in w:
			var c := base
			if y % 8 == 0:
				c = seam
			elif y % 8 == 4:
				c = hi
			if (x + band * 26) % 52 == 0:
				c = seam
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func wall_texture(size: Vector2i) -> ImageTexture:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var body := Color8(30, 27, 38)
	var edge := Color8(66, 58, 80)
	var dark := Color8(22, 19, 28)
	for y in size.y:
		for x in size.x:
			var c := body
			if y < 2:
				c = edge
			elif (x * 5 + y * 11) % 19 == 0:
				c = dark
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func door_texture() -> ImageTexture:
	var img := Image.create_empty(16, 8, false, Image.FORMAT_RGBA8)
	var wood := Color8(74, 54, 40)
	var dark := Color8(40, 28, 22)
	var brass := Color8(196, 172, 96)
	for y in 8:
		for x in 16:
			var c := wood
			if y == 0 or y == 7 or x == 0 or x == 15:
				c = dark
			elif x == 12 and y == 4:
				c = brass
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func cone_texture(size: int, half_angle: float) -> ImageTexture:
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size, size) * 0.5
	var r := size * 0.5
	for y in size:
		for x in size:
			var d := Vector2(x + 0.5, y + 0.5) - c
			var dist := d.length() / r
			if dist > 1.0:
				continue
			var ang := absf(d.angle())
			if ang > half_angle:
				continue
			var edge := clampf((half_angle - ang) / (half_angle * 0.45), 0.0, 1.0)
			var a := pow(1.0 - dist, 1.4) * edge
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, clampf(a, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


static func radial_texture(size: int) -> ImageTexture:
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size, size) * 0.5
	var r := size * 0.5
	for y in size:
		for x in size:
			var dist := (Vector2(x + 0.5, y + 0.5) - c).length() / r
			if dist > 1.0:
				continue
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, pow(1.0 - dist, 2.0)))
	return ImageTexture.create_from_image(img)


static func vignette_texture(w: int, h: int) -> ImageTexture:
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var c := Vector2(w, h) * 0.5
	var maxd := c.length()
	for y in h:
		for x in w:
			var d := Vector2(x, y).distance_to(c) / maxd
			var a := clampf((d - 0.42) / 0.58, 0.0, 1.0)
			img.set_pixel(x, y, Color(0.0, 0.0, 0.0, a * a * 0.5))
	return ImageTexture.create_from_image(img)


static var _crisp_font: Font
static var _crisp_blur := -1


static func dust_texture() -> ImageTexture:
	var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
	img.set_pixel(0, 0, Color(1, 1, 1, 1))
	return ImageTexture.create_from_image(img)


static func foot_texture() -> ImageTexture:
	var img := Image.create_empty(2, 1, false, Image.FORMAT_RGBA8)
	img.set_pixel(0, 0, Color(0.10, 0.09, 0.12, 0.5))
	img.set_pixel(1, 0, Color(0.10, 0.09, 0.12, 0.5))
	return ImageTexture.create_from_image(img)


static func fog_texture(size: int) -> ImageTexture:
	var img := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size, size) * 0.5
	var r := size * 0.5
	for y in size:
		for x in size:
			var dist := (Vector2(x + 0.5, y + 0.5) - c).length() / r
			if dist > 1.0:
				continue
			img.set_pixel(x, y, Color(0.62, 0.58, 0.8, pow(1.0 - dist, 2.2)))
	return ImageTexture.create_from_image(img)


static func crisp_font() -> Font:
	var blur: int = clampi(int(Settings.text_blur), 0, 100)
	if _crisp_font != null and _crisp_blur == blur:
		return _crisp_font
	_crisp_blur = blur
	var base: Font = ThemeDB.fallback_font
	var dup := base.duplicate() as FontFile
	if dup != null:
		if blur <= 0:
			dup.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
			dup.hinting = TextServer.HINTING_NORMAL
			dup.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		else:
			dup.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
			dup.hinting = TextServer.HINTING_NORMAL
			dup.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		_crisp_font = dup
	else:
		_crisp_font = base
	return _crisp_font


static func rug_texture() -> ImageTexture:
	var img := Image.create_empty(26, 16, false, Image.FORMAT_RGBA8)
	var edge := Color8(128, 44, 44)
	var body := Color8(88, 32, 38)
	var gold := Color8(190, 156, 82)
	for y in 16:
		for x in 26:
			var c := body
			if x == 0 or y == 0 or x == 25 or y == 15:
				c = edge
			elif (x + y) % 7 == 0:
				c = gold
			img.set_pixel(x, y, c)
	for x in range(3, 23):
		img.set_pixel(x, 2, edge)
		img.set_pixel(x, 13, edge)
	for y in range(3, 13):
		img.set_pixel(2, y, edge)
		img.set_pixel(23, y, edge)
	return ImageTexture.create_from_image(img)


static func table_texture() -> ImageTexture:
	var img := Image.create_empty(20, 12, false, Image.FORMAT_RGBA8)
	var wood := Color8(112, 82, 52)
	var dark := Color8(56, 39, 24)
	var top := Color8(132, 100, 66)
	var plate := Color8(198, 192, 178)
	for y in 12:
		for x in 20:
			var c := wood
			if x == 0 or y == 0 or x == 19 or y == 11:
				c = dark
			elif y < 4:
				c = top
			img.set_pixel(x, y, c)
	for y in range(4, 7):
		for x in range(7, 13):
			img.set_pixel(x, y, plate)
	return ImageTexture.create_from_image(img)


static func chair_texture() -> ImageTexture:
	var img := Image.create_empty(8, 10, false, Image.FORMAT_RGBA8)
	var wood := Color8(104, 76, 48)
	var dark := Color8(52, 36, 22)
	for y in 10:
		for x in 8:
			var c := Color(0, 0, 0, 0)
			if y < 3:
				c = wood
			elif y >= 4 and y <= 6:
				c = wood
			if y >= 7 and (x == 1 or x == 6):
				c = wood
			if (y == 3 or y == 7) and x > 0 and x < 7:
				c = dark
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func bookshelf_texture() -> ImageTexture:
	var img := Image.create_empty(18, 22, false, Image.FORMAT_RGBA8)
	var frame := Color8(54, 40, 28)
	var shelf := Color8(78, 58, 40)
	var back := Color8(26, 20, 16)
	var books := [Color8(146, 62, 58), Color8(66, 104, 140), Color8(168, 140, 66), Color8(86, 132, 88)]
	for y in 22:
		for x in 18:
			var c := back
			if x == 0 or x == 17 or y == 0 or y == 21:
				c = frame
			elif y == 7 or y == 14:
				c = shelf
			img.set_pixel(x, y, c)
	for row in 3:
		var base_y: int = 1 + row * 7
		for x in range(1, 17):
			var bh: int = 4 + (x * 7 + row * 3) % 3
			for i in bh:
				img.set_pixel(x, base_y + 5 - i, books[(x + row * 2) % 4])
	return ImageTexture.create_from_image(img)


static func painting_texture() -> ImageTexture:
	var img := Image.create_empty(14, 11, false, Image.FORMAT_RGBA8)
	var frame := Color8(150, 118, 56)
	var canvas := Color8(28, 38, 34)
	var ghost := Color8(148, 158, 148)
	for y in 11:
		for x in 14:
			var c := frame
			if x > 1 and x < 12 and y > 1 and y < 9:
				c = canvas
			img.set_pixel(x, y, c)
	for y in range(3, 8):
		for x in range(5, 9):
			img.set_pixel(x, y, ghost)
	return ImageTexture.create_from_image(img)


static func mirror_texture() -> ImageTexture:
	var img := Image.create_empty(10, 16, false, Image.FORMAT_RGBA8)
	var frame := Color8(118, 124, 138)
	var glass := Color8(64, 84, 104)
	var shine := Color8(148, 174, 194)
	for y in 16:
		for x in 10:
			var c := glass
			if x == 0 or x == 9 or y == 0 or y == 15:
				c = frame
			img.set_pixel(x, y, c)
	for i in 8:
		img.set_pixel(2 + i, 3 + i, shine)
	return ImageTexture.create_from_image(img)


static func clock_texture() -> ImageTexture:
	var img := Image.create_empty(9, 9, false, Image.FORMAT_RGBA8)
	var rim := Color8(96, 74, 44)
	var face := Color8(214, 208, 188)
	var hand := Color8(40, 32, 24)
	for y in 9:
		for x in 9:
			var d := Vector2(x - 4, y - 4).length()
			if d <= 3.6:
				img.set_pixel(x, y, face)
			elif d <= 4.4:
				img.set_pixel(x, y, rim)
	img.set_pixel(4, 2, hand)
	img.set_pixel(4, 3, hand)
	img.set_pixel(4, 4, hand)
	img.set_pixel(5, 4, hand)
	return ImageTexture.create_from_image(img)


static func chest_texture() -> ImageTexture:
	var img := Image.create_empty(14, 10, false, Image.FORMAT_RGBA8)
	var wood := Color8(96, 66, 42)
	var dark := Color8(52, 34, 22)
	var band := Color8(78, 78, 86)
	var lock := Color8(200, 176, 92)
	for y in 10:
		for x in 14:
			var c := wood
			if x == 0 or x == 13 or y == 0 or y == 9:
				c = dark
			img.set_pixel(x, y, c)
	for y in range(2, 4):
		for x in 14:
			img.set_pixel(x, y, band)
	for y in range(6, 8):
		img.set_pixel(6, y, lock)
		img.set_pixel(7, y, lock)
	return ImageTexture.create_from_image(img)


static func candle_texture() -> ImageTexture:
	var img := Image.create_empty(5, 9, false, Image.FORMAT_RGBA8)
	var wax := Color8(214, 206, 186)
	var wax_dark := Color8(172, 162, 142)
	var flame := Color8(255, 180, 70)
	var core := Color8(255, 236, 150)
	for y in range(3, 9):
		for x in range(1, 4):
			img.set_pixel(x, y, wax_dark if x == 3 else wax)
	img.set_pixel(2, 0, core)
	img.set_pixel(1, 1, flame)
	img.set_pixel(2, 1, core)
	img.set_pixel(3, 1, flame)
	img.set_pixel(2, 2, flame)
	return ImageTexture.create_from_image(img)


static func house_icon_texture() -> ImageTexture:
	var img := Image.create_empty(16, 14, false, Image.FORMAT_RGBA8)
	var roof := Color8(126, 66, 58)
	var wall := Color8(78, 62, 50)
	var dark := Color8(36, 30, 26)
	var light := Color8(232, 196, 116)
	for y in 14:
		for x in 16:
			img.set_pixel(x, y, Color(0, 0, 0, 0))
	for i in 4:
		for x in range(2 + i, 14 - i):
			img.set_pixel(x, 1 + i, roof)
	for y in range(5, 13):
		for x in range(3, 13):
			img.set_pixel(x, y, wall)
	img.set_pixel(6, 7, light)
	img.set_pixel(7, 7, light)
	img.set_pixel(6, 8, light)
	img.set_pixel(7, 8, light)
	img.set_pixel(7, 11, light)
	img.set_pixel(7, 12, light)
	img.set_pixel(2, 12, dark)
	img.set_pixel(13, 12, dark)
	return ImageTexture.create_from_image(img)


static func hotel_icon_texture() -> ImageTexture:
	var img := Image.create_empty(16, 14, false, Image.FORMAT_RGBA8)
	var wall := Color8(66, 64, 78)
	var dark := Color8(30, 28, 38)
	var light := Color8(226, 194, 122)
	var dim := Color8(96, 88, 100)
	for y in 14:
		for x in 16:
			img.set_pixel(x, y, Color(0, 0, 0, 0))
	for y in range(1, 13):
		for x in range(4, 12):
			img.set_pixel(x, y, wall)
	for y in [1, 12]:
		for x in range(3, 13):
			img.set_pixel(x, y, dark)
	for y in [2, 5, 8]:
		for x in [5, 6, 9, 10]:
			img.set_pixel(x, y, light if (x + y) % 3 == 0 else dim)
	img.set_pixel(7, 12, light)
	img.set_pixel(8, 12, light)
	return ImageTexture.create_from_image(img)


static func symbol_texture(index: int) -> ImageTexture:
	var shapes := [
		["111", "010", "111"],
		["110", "111", "011"],
		["101", "111", "101"],
	]
	var img := Image.create_empty(5, 5, false, Image.FORMAT_RGBA8)
	var rows: Array = shapes[index % shapes.size()]
	var color := Color8(176, 150, 196)
	for y in 3:
		var row: String = rows[y]
		for x in 3:
			if row[x] == "1":
				img.set_pixel(1 + x, 1 + y, color)
	return ImageTexture.create_from_image(img)

