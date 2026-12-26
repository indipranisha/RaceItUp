extends Node3D
# Three overlapping, reusable bursts. No per-fragment nodes or physics bodies.
const SIZE=72
var bursts=[]
var last=-100
var cursor=0

func _ready():
	var mesh=QuadMesh.new()
	for i in 3:
		var item=MultiMeshInstance3D.new()
		item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		item.custom_aabb=AABB(Vector3(-5,-2,-4),Vector3(10,6,26))
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=mesh
		mm.instance_count=SIZE
		for k in SIZE: mm.set_instance_transform(k,Transform3D.IDENTITY)
		item.multimesh=mm
		var material=ShaderMaterial.new()
		material.shader=preload("sparks.gdshader")
		item.material_override=material
		item.visible=false
		add_child(item)
		bursts.append({"item":item,"tick":-100})

func draw_contact(r,body,tier):
	visible=not r.opts.reduced and not r.shield and not r.recovery
	if not visible: return
	transform=body
	if r.elapsed-r.scrape_tick<8 and r.scrape_tick-last>=9:
		var burst=bursts[cursor]
		cursor=(cursor+1)%bursts.size()
		last=r.scrape_tick
		burst.tick=last
		var mat=burst.item.material_override
		mat.set_shader_parameter("source",r.scrape_point)
		mat.set_shader_parameter("slip",r.scrape_speed)
		mat.set_shader_parameter("seed",float(last%233))
	for b in bursts:
		var elapsed=r.elapsed-b.tick
		b.item.visible=elapsed>=0 and elapsed<31
		if b.item.visible:
			b.item.multimesh.visible_instance_count=[0,18,42,SIZE][tier]
			b.item.material_override.set_shader_parameter("age",(elapsed+.65)/60.)
