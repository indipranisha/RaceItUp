extends SceneTree
const Sound=preload("res://src/sound.gd")
const Run=preload("res://src/run.gd")
const Profile=preload("res://src/profile.gd")
func _initialize():
	exercise.call_deferred()
func exercise():
	if not ProjectSettings.load_resource_pack("/fleet.pck",false): quit(2)
	var sound=Sound.new()
	root.add_child(sound)
	var opts=Profile.DEFAULTS.duplicate()
	opts.music=0
	opts.sound=100
	opts.mute=false
	sound.setup(opts,[])
	for i in Sound.MOTORS.size():
		var r=Run.new(opts,0,0,true,0,42,i)
		r.start=0
		r.throttle=true
		r.gear=2
		for rpm in [1550,3700]:
			r.rpm=rpm
			sound.mix_motor(r,0.)
			await create_timer(.32).timeout
			JavaScriptBridge.eval("window.engineProbe.phase='car_%d_%d'"%[i,rpm],true)
			await create_timer(1.06).timeout
			JavaScriptBridge.eval("window.engineProbe.phase='change'",true)
	sound.silence_motor()
	await create_timer(.4).timeout
	JavaScriptBridge.eval("window.engineProbe.phase='quiet'",true)
	await create_timer(.70).timeout
	JavaScriptBridge.eval("window.engineProbe.done=true",true)
