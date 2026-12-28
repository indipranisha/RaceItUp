extends SceneTree
# Run in an isolated native installation, without --headless. This checks
# actual FMOD channels, including every music voice and the driving loops.
var failures=0

func _initialize():
	exercise.call_deferred()

func check(condition,label):
	if not condition:
		failures+=1
		printerr("FAIL ",label)

func check_frames(route):
	root.size=Vector2i(960,540)
	var world=load("res://src/world.gd").new()
	root.add_child(world)
	world.configure(1)
	var mirror=SubViewport.new()
	mirror.size=Vector2i(256,72)
	root.add_child(mirror)
	var settings=load("res://src/profile.gd").DEFAULTS.duplicate()
	settings.graphics=1
	var drive=load("res://src/run.gd").new(settings,2,route,true,9000,22)
	drive.start=0
	world.driving(load("res://src/car.gd").design(0),drive,mirror)
	var frames=[]
	for view in 5:
		for i in 4:
			drive.step(true,false,0,false,false)
			world.draw_race(drive,view,1.0/60)
			if RenderingServer.render_loop_enabled:
				await RenderingServer.frame_post_draw
			else:
				await process_frame
				RenderingServer.force_draw(false)
		var img=root.get_texture().get_image()
		if img==null or img.is_empty():
			check(false,"missing render")
			break
		img.resize(32,18,Image.INTERPOLATE_BILINEAR)
		var colors={}
		for y in 18:
			for x in 32: colors[img.get_pixel(x,y).to_rgba32()]=true
		check(colors.size()>20,"empty camera view")
		var signature=hash(img.get_data())
		check(not frames.has(signature),"unchanged camera")
		frames.append(signature)
	print("Native views ",frames.size()," on ",RenderingServer.get_video_adapter_name()," route ",drive.MAPS[route])
	mirror.free()
	world.free()

func exercise():
	var allow=OS.get_environment("RACEITUP_TEST_DATA").replace("\\","/")
	var folder=load("res://src/install_paths.gd").data_dir()
	if allow.is_empty() or folder.to_lower()!=allow.to_lower() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	var course=7 if "--park" in OS.get_cmdline_user_args() else 0
	await check_frames(course)
	await check_frames(6)
	var sound=load("res://src/sound.gd").new()
	root.add_child(sound)
	var opts=load("res://src/profile.gd").DEFAULTS.duplicate()
	opts.music=15
	opts.sound=18
	sound.setup(opts,[])
	if sound.backend!="FMOD":
		printerr("Native FMOD mixer unavailable")
		quit(3)
		return
	var r=load("res://src/run.gd").new(opts,4,course,true,0,22)
	r.start=0
	r.traffic.clear()
	for i in 150: r.step(true,false,0,false,true)
	sound.drive(r)
	await create_timer(.15).timeout
	for loop in [sound.engine,sound.load_motor,sound.rush,sound.road_noise,sound.ambience]:
		check(loop.playing and loop.channel.is_playing() and loop.channel.get_volume()>0,"active drive channel")
	check(is_equal_approx(sound.engine.channel.get_pitch(),sound.engine.pitch_scale),"motor pitch")
	var intro=sound.ambience
	r.route=1
	sound.drive(r)
	check(sound.outgoing==intro and sound.bed_mix<1. and sound.outgoing.volume_db> -80.,"continuous ambience transition")
	for route in [6,7,1,3,6,7]:
		r.route=route
		sound.drive(r)
		await create_timer(.04).timeout
		var bed={6:"candy",7:"park",1:"meadow",3:"town"}[route]
		check(sound.ambience.stream==sound.bank[bed] and sound.ambience.channel.is_playing(),"FMOD ambience "+bed)
		sound.paused=true
		sound.drive(r)
		await create_timer(.025).timeout
		check(sound.ambience.channel.get_volume()==0 and sound.outgoing.channel.get_volume()==0,"pause "+bed)
		sound.paused=false
		# The game advances both sides of the crossfade on every render
		# tick. With rendering disabled a single tick can last only 4 us.
		var resumed=Time.get_ticks_usec()
		while Time.get_ticks_usec()-resumed<25000:
			sound.drive(r)
			await process_frame
		sound.drive(r)
		check(sound.ambience.channel.get_volume()>0,"resume "+bed)
	for id in sound.SONGS.size():
		# Probe the second section immediately, including the layered backbeat.
		sound.note(id,64,.55)
		sound.note(id,66,.55)
		sound.note(id,67,.55)
		var lead=sound.bank["lead"+str(int(id/4.0))]
		var live=false
		for voice in sound.get_children():
			if voice.stream==lead and voice.playing and voice.channel.is_playing():
				live=true
		check(live,"FMOD lead for track "+str(id))
		await create_timer(.16).timeout
	for key in ["kick","snare","hat","clap","bass","chop"]:
		check(sound.loaded.has(sound.cache.path_join(key+".wav")),key+" loaded")
	sound.skip()
	await create_timer(.5).timeout
	check(sound.blend>0 and sound.blend<3 and sound.fading_track!=sound.track,"crossfade")
	opts.mute=true
	await process_frame
	await process_frame
	check(sound.engine.channel.get_volume()==0,"mute")
	opts.mute=false
	await process_frame
	await process_frame
	check(sound.engine.channel.get_volume()>0,"unmute")
	check(sound.backend=="FMOD","no fallback")
	var car=load("res://src/car.gd")
	var horn=car.design(8).horn
	check(car.HORNS[horn]=="Creta Signature" and sound.HORNS[horn]=="creta","Creta default horn and FMOD cue")
	for cue in ["engage","upshift","downshift","lane","stop","hard_stop","scrape","bump"]+sound.HORNS:
		if cue in sound.HORNS: sound.horn(sound.HORNS.find(cue))
		else: sound.fx(cue,3)
		var kind={"lane":"stripe","stop":"stripe","hard_stop":"tire","bump":"bumper"}.get(cue,"shift" if cue in ["engage","upshift","downshift"] else cue)
		await create_timer(.035).timeout
		var active=false
		for voice in sound.get_children():
			if voice.stream==sound.bank[kind] and voice.playing and voice.channel.is_playing():
				active=true
		check(active and sound.backend=="FMOD","FMOD "+cue)
		await create_timer(.28).timeout
	sound.horn(1)
	sound.fx("hit")
	sound.shutdown()
	await sound.drain()
	check(sound.get_child_count()==0 and sound.loaded.is_empty(),"clean shutdown")
	print("Native mixer ",sound.backend," tracks ",sound.SONGS.size()," failures ",failures)
	quit(int(failures>0))
