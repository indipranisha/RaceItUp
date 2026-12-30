extends SceneTree
const World=preload("res://src/world.gd")
func _initialize():
	var world=World.new()
	for child in [world.cam,world.blur,world.sun,world.ads]: world.add_child(child)
	for i in World.BLOCKS:
		var piece=Node3D.new()
		world.add_child(piece)
		world.track.append(piece)
	var times=[]
	var sum=0.
	for run in 7:
		var begin=Time.get_ticks_usec()
		for i in 12000:
			var idx=i if i<6000 else 12000-i
			world.load_sections(idx)
			sum+=world.section_shapes[World.BEHIND].origin.x
		times.append(Time.get_ticks_usec()-begin)
	times.sort()
	print("WINDOW ",times[3]," ",sum)
	world.free()
	quit()
