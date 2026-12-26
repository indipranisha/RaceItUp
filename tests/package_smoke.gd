extends SceneTree
func _initialize():
	check_start.call_deferred()
func check_start():
	print("Smoke path ",OS.get_user_data_dir())
	if not OS.has_environment("RACEITUP_QA_HOME") or not OS.get_user_data_dir().begins_with(OS.get_environment("RACEITUP_QA_HOME")+"/") or "qa-home" not in OS.get_user_data_dir():
		quit(2)
		return
	var game=load("res://main.tscn").instantiate()
	game.profile=load("res://src/profile.gd").new("user://qa-profile.json")
	root.add_child(game)
	await create_timer(0.6).timeout
	game.settings()
	for button in game.ui.get_children():
		if button is Button and button.text=="About & credits":
			button.pressed.emit()
			break
	var found_site=false
	for button in game.ui.get_children():
		if button is Button and button.text=="https://raceitup.prateekdubey.in":
			found_site=button.is_visible_in_tree() and not button.disabled and button.pressed.has_connections()
	if game.page!="credits" or not found_site:
		printerr("The About screen is missing the website button")
		quit(1)
		return
	print("About screen website button verified")
	game.home()
	game.opts.view=0
	game.drive_menu()
	game.start()
	game.run.start=0
	game.run.world=7000
	game.send_key(KEY_W,true)
	await create_timer(1.3).timeout
	print("0.5.1 driving at ",game.run.speed," km/h")
	game.send_key(KEY_SHIFT,true)
	await create_timer(0.3).timeout
	print("Shift+W speed ", game.run.speed, " km/h ")
	var ok=game.run.boost and game.run.speed==42
	game.send_key(KEY_V,true)
	await create_timer(0.25).timeout
	print("Cockpit ", game.world.cockpit.visible)
	if not ok or not game.world.cockpit.visible:
		quit(1)
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://road.png")
	game.shutdown()
