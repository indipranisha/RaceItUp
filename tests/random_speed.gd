extends SceneTree
const Profile=preload("res://src/profile.gd")
const Run=preload("res://src/run.gd")
var failures=0

func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func _initialize(): exercise.call_deferred()

func speed_menu(game):
	for item in game.ui.get_children():
		if item is OptionButton and item.item_count==3 and item.get_item_text(0)=="90 km/h":
			return item
	return null

func exercise():
	var path="user://random-speed-%d.json"%Time.get_ticks_usec()
	var old=Profile.new(path)
	old.data.options.erase("random_speed")
	old.data.options.mute=true
	check(old.save(),"save an older profile")
	var game=load("res://main.tscn").instantiate()
	game.profile=Profile.new(path)
	check(game.profile.data.options.random_speed==90,"default for older saves")
	root.add_child(game)
	game.smoke=true
	game.set_physics_process(false)
	game.tier=4
	for speed in [120,150,90]:
		game.settings()
		var menu=speed_menu(game)
		if not menu:
			printerr("Missing Random Free Roam speed selector")
			quit(1)
			return
		var index=[90,120,150].find(speed)
		check(not menu.disabled and menu.get_item_text(index)=="%d km/h"%speed,"speed choice")
		menu.select(index)
		menu.item_selected.emit(index)
		game.settings_back()
		check(Profile.new(path).data.options.random_speed==speed,"saved speed %d"%speed)
		game.random_roam()
		# Finish the preview frame before skipping the timed shuffle.
		RenderingServer.force_draw(false)
		game.shuffle.elapsed=game.shuffle.END
		game.shuffle.animate()
		var ride=game.run
		check(ride.random_drive and ride.level==index and ride.start==0,"random launch")
		ride.traffic.clear()
		for tick in 600: ride.step(true,false,0,false,false)
		check(ride.speed==speed,"clear road speed %d"%speed)
		game.pause()
		game.settings()
		check(speed_menu(game).disabled,"speed fixed during drive")
		game.settings_back()
		game.leave(game.start)
		check(game.run.level==index,"restart keeps speed")
		game.leave(game.home)
		check(game.tier==4 and game.opts.limit==Run.FULL_SPEED,"normal settings preserved")
		await process_frame
	game.opts.limit=65
	game.random_roam()
	RenderingServer.force_draw(false)
	game.shuffle.chosen.emit(0,0,0,0)
	game.run.traffic.clear()
	for tick in 600: game.run.step(true,false,0,false,true)
	check(game.run.speed==65,"Maximum speed still caps Nitrox")
	game.leave(game.home)
	game.mode=true
	game.start()
	check(game.run.level==4 and not game.run.random_drive,"ordinary Free Roam keeps its own level")
	game.leave(game.home)
	for suffix in ["",".bak"]: DirAccess.remove_absolute(path+suffix)
	print("Random Free Roam speed failures ",failures)
	if failures: quit(1)
	else: game.finish_shutdown()
