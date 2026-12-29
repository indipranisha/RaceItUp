extends SceneTree
# Check rendered pixels as well as the fixed-tick phase. Use --disable-render-loop.
var failures=0

func _initialize(): exercise.call_deferred()

func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func capture(game,ticks):
	game.run.shield=ticks
	game.update_hud(0.)
	for frame in 2:
		await process_frame
		RenderingServer.force_draw(false)
	return root.get_texture().get_image()

func changed(a,b,rect):
	var count=0
	for y in range(rect.position.y,rect.end.y,3):
		for x in range(rect.position.x,rect.end.x,3):
			if absf(a.get_pixel(x,y).r-b.get_pixel(x,y).r)>.075: count+=1
	return count

func exercise():
	var home=OS.get_environment("RACEITUP_QA_HOME")
	var local="qa-home" in home and OS.get_user_data_dir().begins_with(home+"/")
	var allowed=OS.get_environment("RACEITUP_TEST_DATA").replace("\\","/").to_lower()
	var hosted=OS.get_environment("RUNNER_ENVIRONMENT")=="github-hosted" and OS.get_environment("GITHUB_ACTIONS")=="true" and allowed==load("res://src/install_paths.gd").data_dir().to_lower()
	if not local and not hosted:
		quit(2)
		return
	root.size=Vector2i(1280,720)
	var game=load("res://main.tscn").instantiate()
	game.profile=load("res://src/profile.gd").new("user://shield-test.json")
	root.add_child(game)
	game.smoke=true
	game.set_physics_process(false)
	game.set_process(false)
	game.set_process_input(false)
	game.opts.mute=true
	game.opts.graphics=1
	game.opts.hints=false
	game.opts.view=0
	game.data.slot=8
	game.tier=4
	game.mode=false
	game.route=0
	game.start()
	var r=game.run
	r.start=0
	r.elapsed=900
	r.world=9000
	r.distance=435.
	r.base=137.
	r.speed=137.
	var rival=r.traffic[0]
	rival.x=r.x
	rival.v=-26.
	rival.d=r.Spec.LENGTH[r.model]+r.Spec.LENGTH[rival.model]+.1
	r.step(true,false,0,false,false)
	check(r.health==0 and r.recovery==240,"impact")
	for t in 240: r.step(false,false,0,false,false)
	check(r.health==100 and r.shield==300,"protected respawn")
	for view in 5:
		game.drive_view=view
		var body=Rect2i(441,345,390,210) if view in [0,4] else Rect2i(210,585,860,90)
		for reduced in [true,false]:
			r.opts.reduced=reduced
			var a=await capture(game,300)
			var b=await capture(game,285) # Inside the first 100 ms blink.
			var off=await capture(game,0)
			check(changed(a,off,Rect2i(1066,112,186,56))>220,"shield HUD view %d"%view)
			if view in [0,4] or view==2:
				var delta=changed(a,b,body)
				check(delta<40 if reduced else delta>120,"body view %d reduced %s changed %d"%[view,reduced,delta])
			if not reduced: b.save_png("user://shield-%d.png"%view)
	print("Respawn graphics failures ",failures)
	if failures: quit(1)
	else: game.shutdown()
