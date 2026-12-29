extends SceneTree
# Continuous rendered drive. No fixed FPS or accelerated clock. Use a disposable
# checkout with the editor and RACEITUP_QA_HOME containing "qa-home".
var game
var duration=3600
var started=0
var last_frame=0
var last_report=0
var frames=0
var mirrors=0
var views={}
var frame_ms=[]
var next_crash=45
var repairs=0
var reversing=false
var previous_clock=0
var wraps=0
var low=INF
var high=0.
var worst_join=0.
var last_segment=-99999
var failures=0
var finishing=false

func _initialize():
	boot.call_deferred()

func boot():
	if not OS.has_feature("editor") or not RenderingServer.render_loop_enabled or DisplayServer.get_name()=="headless" or not "qa-home" in OS.get_environment("RACEITUP_QA_HOME"):
		printerr("Use the editor with a display and isolated QA directory")
		quit(2)
		return
	var width=1280
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seconds="): duration=clampi(int(arg.get_slice("=",1)),60,7200)
		if arg.begins_with("--width="): width=clampi(int(arg.get_slice("=",1)),640,1920)
	root.size=Vector2i(width,width*9/16)
	game=load("res://main.tscn").instantiate()
	game.profile=load("res://src/profile.gd").new("user://drive-%d.json"%Time.get_ticks_usec())
	root.add_child(game)
	game.smoke=true
	game.opts.graphics=0
	game.opts.mirror=true
	game.opts.mute=false
	game.opts.sound=5
	game.opts.music=4
	game.data.slot=8
	game.data.clock=26400
	game.tier=4
	game.route=7
	game.mode=true
	game.start()
	game.run.start=0
	previous_clock=game.run.world
	await RenderingServer.frame_post_draw
	print("REALTIME ",OS.get_name()," ",RenderingServer.get_video_adapter_name()," ",root.size," audio ",game.sound.backend)
	started=Time.get_ticks_usec()
	last_frame=started
	last_report=started

func _physics_process(_delta):
	if not started or finishing: return false
	var r=game.run
	var elapsed=(Time.get_ticks_usec()-started)*.000001
	game.drive_view=int(elapsed/minf(60.,duration/5.))%5
	var back=fmod(elapsed,90.)>77.
	var steer=sin(elapsed*.8)
	game.keys.clear()
	game.keys[KEY_S if back else KEY_W]=true
	if not back and fmod(elapsed,30.)<6.: game.keys[KEY_SHIFT]=true
	if absf(steer)>.85: game.keys[KEY_D if steer>0 else KEY_A]=true
	if elapsed>=next_crash and not r.recovery and not r.shield:
		r.crash()
		next_crash+=120
	if r.recovery==1: repairs+=1
	if r.speed<0: reversing=true
	if r.world<previous_clock: wraps+=1
	previous_clock=r.world
	return false

func _process(_dt):
	if not started or finishing: return false
	var now=Time.get_ticks_usec()
	var elapsed=(now-started)*.000001
	frame_ms.append((now-last_frame)*.001)
	last_frame=now
	frames+=1
	views[game.drive_view]=true
	var w=game.world
	if w.quality.mirror_due: mirrors+=1
	if not w.cam.global_transform.is_finite() or not w.rear.global_transform.is_finite() or game.run.speed>270.01 or game.page!="race":
		failures+=1
	if last_segment!=w.track_index:
		last_segment=w.track_index
		for j in range(1,w.section_shapes.size()):
			var a=w.section_shapes[j-1]*Vector3(0,0,-10)
			var b=w.section_shapes[j]*Vector3(0,0,10)
			worst_join=maxf(worst_join,a.distance_to(b))
	if now-last_report>=60000000 or elapsed>=duration:
		var mem=Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.
		if elapsed>300 and mem>0:
			low=minf(low,mem)
			high=maxf(high,mem)
		frame_ms.sort()
		var window=(now-last_report)*.000001
		print("At %.1fs view %d fps %.2f p95 %.2fms mirror %.2fHz static %.1fMiB join %.4fm wraps %d repairs %d"%[elapsed,game.drive_view,frame_ms.size()/window,frame_ms[int(frame_ms.size()*.95)],mirrors/window,mem,worst_join,wraps,repairs])
		last_report=now
		frame_ms.clear()
		mirrors=0
	if elapsed>=duration:
		finishing=true
		if views.size()!=5 or worst_join>.1 or high-low>96. or not game.hud.mirror.visible: failures+=1
		if duration>=3600 and (not reversing or repairs<2 or wraps<2): failures+=1
		print("REALTIME END seconds %.2f frames %d views %d reversed %s cycles %d repairs %d failures %d"%[elapsed,frames,views.size(),reversing,wraps,repairs,failures])
		stop.call_deferred()
	return false

func stop():
	game.page="closing"
	game.sound.shutdown()
	await game.sound.drain()
	quit(int(failures>0))
