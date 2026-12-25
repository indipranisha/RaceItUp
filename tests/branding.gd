extends SceneTree
# Render each model from both ends, with saved custom art and as traffic.
const World=preload("res://src/world.gd")
const Car=preload("res://src/car.gd")
var failures=0

func _initialize():
	render.call_deferred()

func check(result,desc):
	if not result:
		printerr("FAIL ",desc)
		failures+=1

func render():
	root.size=Vector2i(920,580)
	var world=World.new()
	root.add_child(world)
	var shots="--snapshots" in OS.get_cmdline_user_args()
	for model in 5:
		var d=Car.design(model)
		d.brand="RED CLUB"
		d.logo="initials"
		d.vinyl["Rear bumper"]=[{"symbol":"99","color":"#ff0000","scale":0.9}]
		world.garage(d)
		world.cam.position=Vector3(0,1.17,Car.Spec.LENGTH[model]+4.2)
		world.cam.look_at(Vector3(0,Car.Spec.HEIGHT[model]*0.46,0))
		for cheap in [false,true]:
			if cheap:
				world.car.free()
				world.car=Car.new()
				world.stage.add_child(world.car)
				world.car.build(d,true)
			var car=world.car
			var label=car.get_node("RearPlate/Inscription")
			check(label.text=="CITZ. OF INDIA","literal bumper inscription")
			check(car.lacquer.get_shader_parameter("brand_logo")==preload("res://assets/progressive-prateek.png"),"fixed emblem")
			check(label.global_position.y<car.height*0.42,"on bumper")
			for side in ["rear","front","side"]:
				car.rotation.y={"rear":0.0,"front":PI,"side":PI/2}[side]
				if not shots: continue
				for frame in 3: await RenderingServer.frame_post_draw
				var prefix="traffic" if cheap else "player"
				var path="res://../.tools/%s-%d-%s.png"%[prefix,model,side]
				check(root.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))==OK,"save shot")
	print("BRANDING 10 vehicles, ",failures," failures")
	quit(1 if failures else 0)
