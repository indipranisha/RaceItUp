extends "res://src/handling.gd"
const Tables=preload("res://tables.gd")
var last_uniform=-1

func sample(r):
	# World Tour uses polar coordinates. Edges, bumps and the wet/dry
	# transition require the original per-wheel sample, even in hybrid mode.
	if r.tour or r.x< -8. or r.x>=8.:
		last_uniform=-1
		return super.sample(r)
	var cell=(id*800+posmod(floori(r.distance*4.),800))*64+floori(r.x*4.)+32
	var surface=Tables.data[cell]
	var rainy=r.route>=2 and r.route<=5
	if surface==0 or (rainy and surface==3):
		last_uniform=-1
		return super.sample(r)
	Tables.road_hits+=1
	grade=cos(r.distance/48.)*ELEVATION[r.route]/48.
	curvature=curve_rate(r.distance,r.route)
	camber=clampf(-curvature*3.8,-.009,.009)
	var damp=int(rainy and surface==2)
	wet=float(damp)
	var friction:float=GRIP[ASPHALT]*(1.-.24*wet)
	# Only sample() changes the contact material. Suspension still changes
	# wheel loads on every step. Sum them in the original order.
	if damp!=last_uniform:
		for w in wheels:
			w.surface=ASPHALT
			w.bump=0.
			w.friction=friction
		last_uniform=damp
	var total:float=0.
	for w in wheels:
		total+=friction*clampf(w.load,.06,.46)
	grip=clampf(total,.52,1.)
	sampled=true
