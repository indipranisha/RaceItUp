extends RefCounted
const S=preload("shapes.gd")
const FLAVOURS=["#f04173","#ff8a31","#ffd535","#38d89c","#51cfff","#9955dd"]
const MILK="#fffbe6"
const PLUM="#513373"
const GRASS="#8cdb67"

# Each 20 m section is batched once and then reused by the road streamer.
static func build(o,index,road):
	var mesh=PlaneMesh.new()
	mesh.size=Vector2(16.2,20.004)
	S.add(o,mesh,Vector3.ZERO,road)
	S.box(o,Vector3(0,-.6,0),Vector3(100,1,20.01),GRASS)
	for side in [-1,1]:
		var color=FLAVOURS[posmod(index+side,6)]
		for i in 5:
			S.box(o,Vector3(8.25*side,.26,i*4-8),Vector3(.54,.64,4),MILK if (index+i)%2 else "#ef4168")
		var hill=Vector3(side*(28+index%3*5),-2,0)
		S.oval(o,hill,Vector3(13,9+index%5,12),"#40be91" if index%2 else "#60cc77")
		for j in 3:
			var p=Vector3(side*(11.8+posmod(index+j,3)*1.5),0,6*j-7)
			var h=3.3+posmod(index+side*j,4)*.88
			var candy=FLAVOURS[posmod(index*3+j+side,6)]
			S.cyl(o,p+Vector3.UP*h*.5,.18,h,MILK,-1,10)
			if posmod(j+index,3)==0:
				S.cyl(o,p+Vector3.UP*h,1.6,.48,candy,-1,24,Vector3(PI/2,0,0))
				for radius in [.43,1.12]:
					var ring=TorusMesh.new()
					ring.outer_radius=radius+.13
					ring.inner_radius=radius-.13
					ring.rings=24
					ring.ring_segments=6
					S.add(o,ring,p+Vector3(0,h,.24),MILK,Vector3(PI/2,0,0))
			else:
				S.oval(o,p+Vector3.UP*h,Vector3(1.47,1.88,1.47),candy)
				S.oval(o,p+Vector3(.45,h+.76,1.17),Vector3(.31,.46,.16),MILK)
		if index%3==1:
			var p=Vector3(19.0*side,0,-4)
			S.cyl(o,p+Vector3.UP*3,3.6,6,MILK,3.95,16)
			S.cyl(o,p+Vector3.UP*6.45,4.5,1.1,color,-1,16)
			S.oval(o,p+Vector3.UP*6.7,Vector3(4.2,2.8,4.2),color)
			S.oval(o,p+Vector3.UP*9.6,Vector3.ONE*.88,"#ef2852")
			for i in 10:
				var a=i*TAU/10
				S.box(o,p+Vector3(sin(a)*3.83,3.7,cos(a)*3.83),Vector3(1.09,2,.2),PLUM,Vector3(0,a,0))
		if index%4==0:
			var p=Vector3(19*side,14.5+index%6,-3)
			S.oval(o,p,Vector3(3.3,4,3.3),color)
			S.cyl(o,p-Vector3.UP*3.8,.79,2,FLAVOURS[2],2.42,12)
			S.box(o,p-Vector3.UP*5.6,Vector3(1.63,1.2,1.63),PLUM)
	if index%6==1:
		for c in 6:
			var radius=9.4+.43*c
			for j in 20:
				var a=(j+.5)*PI/20
				S.box(o,Vector3(radius*cos(a),radius*sin(a)-.11,0),Vector3(.46,radius*.165,1.18),FLAVOURS[5-c],Vector3(0,0,a))
		for side in [-1,1]:
			for i in 4: S.oval(o,Vector3(side*(10.5+i),1+(i%2),.3),Vector3(2.1,2,1.5),MILK)
	S.batch(o)
