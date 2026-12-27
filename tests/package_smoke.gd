extends SceneTree
func _initialize():
	check_start.call_deferred()

func press(game,key):
	var event=InputEventKey.new()
	event.keycode=key
	event.pressed=true
	game._input(event)

func wordmark_visible(game):
	var logo
	var version
	var expected="V "+str(ProjectSettings.get_setting("application/config/version"))
	for item in game.ui.get_children():
		if item is TextureRect and item.texture and item.texture.resource_path=="res://assets/wordmark.png":
			logo=item
		if item is Label and item.text==expected:
			version=item
	if not logo or not version or not logo.is_visible_in_tree() or not version.is_visible_in_tree():
		return false
	var rect=logo.get_rect()
	var center=version.get_rect().get_center()
	return (rect.size.x>=140 and absf(rect.get_center().x-640.)<1.
		and absf(center.x-(rect.position.x+rect.size.x*0.786))<2.
		and center.y>rect.position.y+rect.size.y*0.79 and center.y<=rect.end.y)

func check_start():
	print("Smoke path ",OS.get_user_data_dir())
	if not OS.has_environment("RACEITUP_QA_HOME") or not OS.get_user_data_dir().begins_with(OS.get_environment("RACEITUP_QA_HOME")+"/") or "qa-home" not in OS.get_user_data_dir():
		quit(2)
		return
	var game=load("res://main.tscn").instantiate()
	game.profile=load("res://src/profile.gd").new("user://qa-profile.json")
	root.add_child(game)
	# Keep desktop keystrokes and focus changes out of the scripted drive.
	game.smoke=true
	game.set_process_input(false)
	await create_timer(0.6).timeout
	if not wordmark_visible(game):
		printerr("Missing or misplaced RaceItUp home logo or version")
		quit(1)
		return
	game.settings()
	for button in game.ui.get_children():
		if button is Button and button.text=="About":
			button.pressed.emit()
			break
	var links=["https://raceitup.prateekdubey.in","Developer website","GitHub"]
	for item in game.ui.get_children():
		if item is RichTextLabel:
			printerr("Unexpected scrolling text on About")
			quit(1)
			return
		if item is Button and item.is_visible_in_tree() and not item.disabled and item.pressed.has_connections():
			links.erase(item.text)
	if game.page!="about" or not links.is_empty() or not wordmark_visible(game):
		printerr("About screen is incomplete")
		quit(1)
		return
	game.back.call()
	if game.page!="settings":
		quit(1)
		return
	print("Home and About logos, version, three links and Back verified")
	game.home()
	game.opts.view=0
	game.drive_menu()
	game.start()
	game.run.start=0
	game.run.world=7000
	press(game,KEY_W)
	for i in 240: await physics_frame
	var ok=not game.run.boost and is_equal_approx(game.run.speed,90.0)
	print(ProjectSettings.get_setting("application/config/version")," driving at ",game.run.speed," km/h")
	press(game,KEY_SHIFT)
	for i in 18: await physics_frame
	print("Shift+W speed ", game.run.speed, " km/h ")
	ok=ok and game.run.boost and game.run.speed>90 and game.run.speed<110
	for i in 82: await physics_frame
	print("Full Nitrox ",game.run.speed," km/h")
	ok=ok and is_equal_approx(game.run.speed,150.0) and game.run.finish_m==2000
	ok=ok and game.hud.time.text.ends_with("/ 2.00 km")
	press(game,KEY_V)
	await create_timer(0.25).timeout
	print("Cockpit ", game.world.cockpit.visible)
	if not ok or not game.world.cockpit.visible:
		quit(1)
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://road.png")
	for view in [2,3,4,0]:
		press(game,KEY_V)
		await process_frame
		await RenderingServer.frame_post_draw
		if game.drive_view!=view or game.world.car.shell.visible!=(view in [0,4]):
			printerr("Camera cycle failed at ",view)
			quit(1)
			return
		if view==4:
			game.profile.save()
			if game.Profile.new("user://qa-profile.json").data.options.view!=4:
				printerr("Far Chase did not survive profile reload")
				quit(1)
				return
	print("Five cameras and Far Chase profile reload verified")
	game.shutdown()
