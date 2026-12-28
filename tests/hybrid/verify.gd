extends SceneTree
# Compare decisions at cell boundaries, including negative distances at the
# start, mixed surfaces and gaps close to a braking decision.
const Tables=preload("res://tables.gd")
const Road=preload("res://src/handling.gd")
const FastRoad=preload("res://road.gd")
const Driver=preload("res://src/cpu_driver.gd")
const FastDriver=preload("res://driver.gd")

func check_road():
	var r={"tour":null,"x":0.,"route":0,"distance":0.}
	for id in Tables.MODELS:
		var a=Road.new(id)
		var b=FastRoad.new(id)
		for i in 2048:
			r.route=[0,1,2,3,4,6,7][i%7]
			r.x=(posmod(37*i+id,64)-32)*.25+[0.,.249999,.125][i%3]
			r.distance=(posmod(43*i+id,800)-80)*.25+[0.,.249999,.125][i%3]
			for j in 4:
				var load_value=posmod(19*i+31*j,100)*.005
				a.wheels[j].load=load_value
				b.wheels[j].load=load_value
			a.sample(r)
			b.sample(r)
			if a.grip!=b.grip or a.wet!=b.wet or a.grade!=b.grade or a.camber!=b.camber or a.curvature!=b.curvature:
				printerr("Road mismatch ",id," ",r)
				return false
			for j in 4:
				var w=a.wheels[j]
				var y=b.wheels[j]
				if w.friction!=y.friction or w.bump!=y.bump or w.surface!=y.surface:
					printerr("Wheel mismatch ",id," ",j," ",r)
					return false
	return true

func check_driver():
	for skill in 3:
		for style in [0,1]:
			var a=Driver.new(1,skill,style,0)
			var b=FastDriver.new(1,skill,style,0)
			# The highest reaction and lowest allowed grip and slope give
			# the longest braking reserve. Check each bin at its worst end.
			a.reaction=30
			b.reaction=30
			for i in Tables.SPEEDS:
				for j in Tables.SPEEDS:
					var v=i+.999999
					if a.safe_distance(v,j,.74,-.08)!=b.safe_distance(v,j,.74,-.08):
						printerr("Braking mismatch ",skill," ",style," ",v," ",j)
						return false
	return true

func verify():
	if not Tables.load_file(): return false
	var counts=[0,0,0,0]
	for i in Tables.SIZE:
		var entry=Tables.data[i]
		if entry<0 or entry>(3 if i<Tables.ROAD else 1): return false
		counts[entry]+=1
	for n in counts:
		if n==0: return false
	var fast=Tables.data.slice(Tables.ROAD).count(1)
	if fast==0 or fast==Tables.SIZE-Tables.ROAD: return false
	if not check_road() or not check_driver(): return false
	print("VERIFIED road_bins=",Tables.SIZE-counts[0]-fast," ai_bins=",fast)
	return true

func _initialize():
	quit(0 if verify() else 1)
