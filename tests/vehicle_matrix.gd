extends SceneTree
# Render the 15 saved body and tyre combinations in each view at night.
# Exercise full steering and braking without needing any real player's files.
const World=preload("res://src/world.gd")
const Car=preload("res://src/car.gd")
const Run=preload("res://src/run.gd")
const Profile=preload("res://src/profile.gd")
var count=0
var failures=0

func _initialize():
	exercise.call_deferred()

func check(ok,what):
	if not ok:
		printerr("Failed at case ",count," ",what)
		failures+=1

func exercise():
	root.size=Vector2i(960,540)
	var world=World.new()
	root.add_child(world)
	var storage="user://vehicle-qa-"+str(Time.get_ticks_usec())+".json"
	var profile=Profile.new(storage)
	for tyre in 3:
		for body in 5:
			var d=Car.design(body)
			d.tyre=tyre
			d.name="ROAD"
			d.brand="NORTH"
			d.logo="initials"
			d.tint=3
			for part in range(1,Car.PARTS.size()):
				d.parts[Car.PARTS[part]]=Car.PALETTE[part]
			profile.data.cars[body]=d
		profile.save()
		var copy=Profile.new(storage)
		check(not copy.warning and not profile.warning,"profile warning")
		for body in 5:
			var car=copy.data.cars[body]
			check(car.tyre==tyre and car.model==body and car.parts==profile.data.cars[body].parts,"saved parts")
			check(car.logo=="initials" and car.name=="ROAD" and car.tint==3,"saved customization")
			var r=Run.new(Profile.DEFAULTS,4,body,true,26400,123,body)
			r.start=0
			r.distance=64
			r.prev_distance=64
			r.speed=72
			r.base=72
			r.previous_base=73
			r.braking=true
			r.steer=1.0 if tyre!=1 else -1.0
			r.direction=r.steer
			var mirror=SubViewport.new()
			mirror.size=Vector2i(360,96)
			root.add_child(mirror)
			world.driving(car,r,mirror)
			for side in [-1,1]:
				var doors=Car.DOORS[body]
				for half in 2:
					var depth=(doors[half]+doors[half+1])*world.car.length_z*0.5
					var origin=world.car.to_global(Vector3(side*3,world.car.height*0.46,depth))
					var panel=world.car.panel_at(origin,-world.car.global_basis.x*side)
					check(panel==1+int(side>0)+2*half,"door selection %s %s %s"%[body,side,panel])
			for view in 4:
				for frame in 4:
					world.draw_race(r,view,1.0/60)
					await RenderingServer.frame_post_draw
				count+=1
				check(world.cam.current and world.cam.global_transform.is_finite(),"camera pose")
				check(world.cockpit.visible==(view==1) and world.hood.visible==(view==2),"camera layers")
				check(world.car.shell.visible==(view==0) and world.car.wheels.size()==4,"shell and wheels")
				check(world.car.lacquer.get_shader_parameter("brake") and world.car.beams[0].visible,"lights")
				for w in world.car.wheels:
					if w[2]: check(is_equal_approx(w[0].rotation.y,-r.steer*0.28),"wheel steering")
				if "--snapshots" in OS.get_cmdline_user_args():
					root.get_texture().get_image().save_png("user://night-%d-%d-%d.png"%[body,tyre,view])
			mirror.free()
	for suffix in ["",".bak"]:
		if FileAccess.file_exists(storage+suffix): DirAccess.remove_absolute(storage+suffix)
	print("NIGHT MATRIX ",count," combinations, ",failures," failures")
	quit(1 if failures or count!=60 else 0)
