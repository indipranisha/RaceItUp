extends SceneTree
# Run on a real renderer with --disable-render-loop and a disposable QA home.
var failures=0
var game

func _initialize(): exercise.call_deferred()

func check(value,label):
	if not value:
		printerr("FAIL ",label)
		failures+=1

func snap(label):
	for i in 2:
		await process_frame
		RenderingServer.force_draw(false)
	root.get_texture().get_image().save_png("user://"+label+".png")

func click(label):
	for item in game.ui.get_children():
		if item is Button and item.text==label and not item.disabled:
			item.pressed.emit()
			return
	check(false,"Missing button "+label)

func enter(index,value):
	var field=game.ui.get_children().filter(func(n): return n is LineEdit)[index]
	field.grab_focus()
	field.text=value
	field.text_changed.emit(field.text)
	field.release_focus()

func exercise():
	var home=OS.get_environment("RACEITUP_QA_HOME")
	var local="qa-home" in home and OS.get_user_data_dir().begins_with(home+"/")
	var allowed=OS.get_environment("RACEITUP_TEST_DATA").replace("\\","/").to_lower()
	var hosted=OS.get_environment("RUNNER_ENVIRONMENT")=="github-hosted" and OS.get_environment("GITHUB_ACTIONS")=="true" and allowed==load("res://src/install_paths.gd").data_dir().to_lower()
	if not local and not hosted:
		quit(2)
		return
	var file="user://identity-"+str(Time.get_ticks_usec())+".json"
	var profile=load("res://src/profile.gd")
	game=load("res://main.tscn").instantiate()
	game.profile=profile.new(file)
	root.add_child(game)
	game.smoke=true
	game.opts.mute=true
	game.data.slot=8
	var g=game.garage
	g.open()
	check(g.TABS==["Car","Paint","Vinyl"],"three garage tabs")
	await snap("car-tab")
	click("Team, name & logo")
	enter(0,"Falcons")
	enter(1,"MIRA")
	click("Use initials")
	check(g.initials.text=="FA","initials")
	enter(0,"Road Rockets")
	check(g.initials.text=="RO","live initials")
	click("Undo")
	check(g.d.brand=="Falcons","undo name")
	click("Redo")
	check(g.d.brand=="Road Rockets","redo name")
	await snap("identity")
	var path=ProjectSettings.globalize_path("user://test-logo.png")
	var img=Image.create(80,60,false,Image.FORMAT_RGBA8)
	img.fill(Color.GOLD)
	img.save_png(path)
	g.import_image(path)
	g.accept_image()
	DirAccess.remove_absolute(path)
	var logo=g.d.logo
	check(logo.length()>80 and g.d.vinyl.is_empty(),"logo independent of stickers")
	click("Vinyl")
	g.select_part(12)
	g.use_art(logo)
	g.add_mark("12")
	click("Car")
	click("Team, name & logo")
	click("Remove logo")
	check(g.d.logo=="" and g.marks().size()==2,"removal keeps vinyl")
	click("Saved art")
	check(game.page=="library","open art library")
	g.use_art(g.saved_art()[0].image)
	check(g.d.logo==logo and g.marks().size()==2,"library to logo with both layers full")
	click("Done")
	click("Continue")
	var saved=profile.new(file).data.cars[8]
	check(saved.brand=="Road Rockets" and saved.name=="MIRA" and saved.logo==logo and saved.vinyl.Roof.size()==2,"offline reload")
	g.open()
	click("Team, name & logo")
	enter(1,"OTHER")
	g.cancel()
	click("Continue")
	check(game.data.cars[8].name=="MIRA","discard only draft")
	print("Garage identity failures ",failures)
	if failures: quit(1)
	else: game.shutdown()
