extends "res://src/cpu_driver.gd"
const Tables=preload("res://tables.gd")

func safe_distance(v,u,grip,grade):
	# These bounds guarantee 78/3.6 * grip + 9.81 * grade >= 15.
	if reaction<=30 and grip>=.74 and grade>=-.08 and v>=0. and v<Tables.SPEEDS and u>=0. and u<Tables.SPEEDS:
		var group=2*skill+int(style==0)
		var cell=Tables.ROAD+(group*Tables.SPEEDS+int(v))*Tables.SPEEDS+int(u)
		if Tables.data[cell]:
			Tables.ai_hits+=1
			return 2.+v*(HEADWAY[skill]+(.16 if style==0 else 0.))
	return super.safe_distance(v,u,grip,grade)
