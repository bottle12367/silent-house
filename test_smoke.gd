extends SceneTree

const Sound := preload("res://sound.gd")
const Settings := preload("res://settings.gd")
const Art := preload("res://art_h.gd")

var fails := 0
var total := 0


func _initialize() -> void:
	_watchdog()
	_run()


func _watchdog() -> void:
	await create_timer(60.0).timeout
	print("WATCHDOG TIMEOUT")
	quit(2)


func _run() -> void:
	Settings.ui_scale = Settings.UI_SCALES.size() - 1
	check(Settings.format_time(75.0) == "01:15", "time formatting works")
	check(Settings.achievements.size() == 9, "nine achievements defined")
	await _test_menu()
	await _test_house()
	await _test_hotel()
	print("SMOKE RESULT: %d/%d passed" % [total - fails, total])
	quit(1 if fails > 0 else 0)


func _test_menu() -> void:
	var menu: Node = (load("res://menu.tscn") as PackedScene).instantiate()
	root.add_child(menu)
	await physics_frame
	await physics_frame
	check(menu.house_button != null and menu.hotel_button != null, "menu offers house and hotel")
	check(menu.achievements_panel != null, "menu has achievements panel")
	menu._open_settings()
	await process_frame
	check(menu.settings_panel != null, "settings panel opens")
	if menu.settings_panel != null:
		var sharp := Art.crisp_font() as FontFile
		check(sharp != null and sharp.hinting == TextServer.HINTING_NORMAL, "text uses sharp hinting")
		var buttons: Array = menu.settings_panel.find_children("*", "Button", true, false)
		var save_btn: Button = null
		for n in buttons:
			if (n as Button).text == "СОХРАНИТЬ":
				save_btn = n
		check(save_btn != null, "settings has save button")
		if save_btn != null:
			save_btn.pressed.emit()
			check(save_btn.text == "СОХРАНЕНО", "save button confirms")
		menu.settings_panel._close()
	await process_frame
	menu._open_achievements()
	check(menu.achievements_label.text.contains("Спрятался"), "achievements mention new goals")
	await process_frame
	check(menu.ach_scroll != null and menu.help_scroll != null, "panels have scroll")
	var scroll_ev := InputEventKey.new()
	scroll_ev.keycode = KEY_DOWN
	scroll_ev.pressed = true
	menu._unhandled_input(scroll_ev)
	check(menu.ach_scroll.scroll_vertical > 0, "achievements scroll by keys")
	menu._close_achievements()
	menu._open_help()
	await process_frame
	check(menu.help_scroll != null, "help panel has scroll")
	menu._close_help()
	menu._open_shop()
	check(menu.has_node("ShopPanel"), "shop opens")
	menu.get_node("ShopPanel").queue_free()
	root.remove_child(menu)
	menu.free()
	Settings.ui_scale = Settings.UI_SCALES.size() - 1


func _test_house() -> void:
	var house: Node = (load("res://house.tscn") as PackedScene).instantiate()
	root.add_child(house)
	for i in 12:
		await physics_frame
	var p = house.player
	check(p != null, "house player exists")
	check(house.pause_layer != null, "pause layer exists")
	check(Sound.blip() != null and Sound.drone() != null, "sound streams generate")
	check(house.timer_label != null and house.stamina_bar != null, "hud shows timer and stamina")
	check(is_equal_approx(house.ui_m, 1.0) and is_equal_approx(house.stamina_w, 40.0), "hud scales with layout")
	check(house.noise_bar != null and house.flash_dot != null, "hud shows noise and flashlight")
	check(house.touch != null and house.touch._buttons.size() == 6, "touch controls exist")
	house.touch.set_editing(true)
	check(house.touch.editing, "touch editing toggles")
	house.touch.set_editing(false)
	Settings.ui_scale = Settings.UI_SCALES.size() - 1
	check(house.secret_note != null, "secret note exists")
	check(InputMap.has_action("run") and InputMap.has_action("crouch"), "run and crouch actions exist")
	check(InputMap.has_action("light"), "flashlight key exists")
	check(house.symbols.size() == 3 and house.battery_items.size() == 2, "house has symbols and batteries")
	check(house.matchbox != null and house.matches == 0, "matches start empty")
	house._toggle_light()
	check(not house.flashlight.enabled, "flashlight toggles off")
	house._toggle_light()
	check(house.flashlight.enabled, "flashlight toggles on")
	house._toggle_hide()
	check(house.hiding and house.player.frozen, "wardrobe hides the player")
	house._toggle_hide()
	check(not house.hiding, "wardrobe releases the player")
	house._toggle_power()
	check(house.power_on and house.power_light.energy > 0.5, "fuse box gives soft light")
	check(Settings.achievements["electrician"], "electrician achievement unlocks")
	house._toggle_power()
	check(not house.power_on and house.power_light.energy == 0.0, "fuse box turns off")
	house._enter_hide("box")
	check(house.hiding and not house.player.crouching, "box hides and blocks crouch")
	check(Settings.achievements["boxed"], "box achievement unlocks")
	house._toggle_hide()
	check(not house.hiding and house.player.modulate.a == 1.0, "box releases the player")
	house._toggle_power()
	house._enter_hide("box")
	check(house.hiding, "box works with light on")
	house._toggle_hide()
	house._toggle_power()
	house.pause_layer.open()
	await process_frame
	check(house.pause_layer.title_label.text.contains("ДОМ"), "pause shows map and time")
	house.pause_layer.close()
	if p == null:
		return

	print("STEP wrap")
	p.position = Vector2(2, 153)
	await physics_frame
	await physics_frame
	check(p.position.x > 300.0, "left wall wraps to the right")

	p.position = Vector2(638, 153)
	await physics_frame
	await physics_frame
	check(p.position.x < 10.0, "right wall wraps to the left")

	var one_way := 0
	for child in house.get_children():
		if child is StaticBody2D:
			for sub in child.get_children():
				if sub is CollisionShape2D and sub.one_way_collision:
					one_way += 1
	check(one_way >= 4, "stairs are one-way platforms")

	print("STEP house note")
	p.position = Vector2(60, 153)
	await press("interact")
	check(house.text_open and house.read_count == 1, "house note opens")
	await press("interact")
	check(not house.text_open, "house note closes")

	check(not house.entity.visible and house.entity_state != 0, "house ghost scheduled")
	house._start_chase()
	check(is_equal_approx(house.state_timer, 4.0), "house chase lasts 4 seconds")
	var consts: Dictionary = house.get_script().get_script_constant_map()
	check(float(consts["CHASE_SPEED"]) <= 60.0, "house ghost is slower")

	print("STEP crouch escape")
	house.entity.position = p.position + Vector2(60, 0)
	p.crouching = true
	p.running = false
	for i in 14:
		house._update_entity(0.1)
	check(house.entity_state != house.EntityState.CHASE, "crouch in chase makes ghost leave")
	check(Settings.achievements["quiet_step"], "quiet step achievement unlocks")
	check(not house.caught, "crouch escape keeps player safe")
	house._set_light(false)
	house._toggle_power()
	house._start_chase()
	house.entity.position = p.position + Vector2(60, 0)
	p.crouching = true
	for i in 14:
		house._update_entity(0.1)
	check(house.entity_state == house.EntityState.CHASE, "light blocks crouch escape")
	house._toggle_power()

	root.remove_child(house)
	house.free()


func _test_hotel() -> void:
	var hotel: Node = (load("res://hotel.tscn") as PackedScene).instantiate()
	root.add_child(hotel)
	for i in 12:
		await physics_frame
	var p = hotel.player
	check(p != null and hotel.tasks.size() == 5, "hotel has player and 5 tasks")
	if p == null:
		return
	check(hotel.guard != null, "hotel guard exists")
	check(hotel.lamps.size() == 5, "hotel lamps flicker")
	check(hotel.alert_label != null, "hotel alert marker exists")
	hotel._toggle_hide()
	check(hotel.hiding and hotel.guard.ignore_timer > 0.0, "desk hides the player")
	hotel._toggle_hide()
	check(not hotel.hiding and hotel.guard.player != null, "desk releases the player")
	var gconsts: Dictionary = hotel.guard.get_script().get_script_constant_map()
	check(float(gconsts["SPEED_CHASE"]) <= 20.0, "porter is slower")
	hotel.guard.frozen = true

	print("STEP elevator")
	p.position = Vector2(32, 161)
	await press("interact")
	var floor_now: int = hotel._floor_of(p.position.y + 7.0)
	check(floor_now == 1, "elevator moves up a floor")
	check(hotel.hud.text.contains("Этаж 2"), "hud shows the floor")

	p.position = Vector2(32, 129)
	await press("down")
	var floor_down: int = hotel._floor_of(p.position.y + 7.0)
	check(floor_down == 0, "elevator moves down a floor")

	print("STEP tasks")
	for i in 4:
		var tpos: Vector2 = hotel.tasks[i]["pos"]
		var fi: int = hotel._floor_of(tpos.y)
		p.position = Vector2(tpos.x, hotel.floor_y(fi) - 7.0)
		p.velocity = Vector2.ZERO
		await press("interact")
	check(hotel.tasks_done == 4, "four hotel tasks done")

	print("STEP guard wall")
	hotel.guard.frozen = false
	hotel.guard.position = Vector2(290, 160)
	hotel.guard.velocity = Vector2.ZERO
	hotel.guard.dir = 1.0
	p.position = Vector2(300, 33)
	p.velocity = Vector2.ZERO
	for i in 180:
		await physics_frame
	check(hotel.guard.position.x <= 307.5 and hotel.guard.position.y > 150.0, "guard cannot pass walls")

	print("STEP last task")
	var last_pos: Vector2 = hotel.tasks[4]["pos"]
	var last_fi: int = hotel._floor_of(last_pos.y)
	p.position = Vector2(last_pos.x, hotel.floor_y(last_fi) - 7.0)
	p.velocity = Vector2.ZERO
	await press("interact")
	for i in 100:
		await physics_frame
	check(hotel.tasks_done == 5 and hotel.ending and hotel.message_label.visible, "hotel ending opens")

	root.remove_child(hotel)
	hotel.free()


func press(action: String) -> void:
	var down := InputEventAction.new()
	down.action = action
	down.pressed = true
	Input.parse_input_event(down)
	await physics_frame
	await physics_frame
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)
	await physics_frame


func check(ok: bool, label: String) -> void:
	total += 1
	if not ok:
		fails += 1
	print(("PASS " if ok else "FAIL ") + label)
