extends SceneTree
const Road=preload("res://src/handling.gd")
const Driver=preload("res://src/cpu_driver.gd")
const Tables=preload("res://tables.gd")

func storage(binding,buffer):
	var u=RDUniform.new()
	u.uniform_type=RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
	u.binding=binding
	u.add_id(buffer)
	return u

func build(rd):
	var src=RDShaderSource.new()
	src.source_compute=FileAccess.get_file_as_string("res://rules.glsl")
	var code=rd.shader_compile_spirv_from_source(src)
	if not code.compile_error_compute.is_empty():
		printerr(code.compile_error_compute)
		return PackedByteArray()
	var shader=rd.shader_create_from_spirv(code)
	if not shader.is_valid(): return PackedByteArray()
	var pipeline=rd.compute_pipeline_create(shader)
	if not pipeline.is_valid():
		rd.free_rid(shader)
		return PackedByteArray()
	var specs=PackedVector4Array()
	for model in Tables.MODELS:
		for wheel in Road.new(model).wheels:
			specs.append(Vector4(wheel.x,wheel.z,0,0))
	for value in Driver.HEADWAY:
		for patient in [false,true]:
			specs.append(Vector4(value+(.16 if patient else 0.),0,0,0))
	var input=rd.storage_buffer_create(specs.size()*16,specs.to_byte_array())
	var output=rd.storage_buffer_create(Tables.SIZE*4)
	var bindings=rd.uniform_set_create([storage(0,input),storage(1,output)],shader,0)
	var params=PackedInt32Array([Tables.ROAD,Tables.SIZE,Tables.SPEEDS,Tables.MODELS])
	var commands=rd.compute_list_begin()
	rd.compute_list_bind_compute_pipeline(commands,pipeline)
	rd.compute_list_bind_uniform_set(commands,bindings,0)
	rd.compute_list_set_push_constant(commands,params.to_byte_array(),16)
	rd.compute_list_dispatch(commands,ceili(Tables.SIZE/64.),1,1)
	rd.compute_list_end()
	rd.submit()
	rd.sync()
	var bytes=rd.buffer_get_data(output)
	for rid in [bindings,input,output,pipeline,shader]: rd.free_rid(rid)
	return bytes

func _initialize():
	if Road.Spec.AXLES.size()!=Tables.MODELS or Driver.HEADWAY.size()!=3:
		printerr("Update hybrid model and difficulty dimensions")
		quit(1)
		return
	var rd=RenderingServer.create_local_rendering_device()
	if rd==null:
		printerr("Compute unavailable")
		quit(2)
		return
	var name=rd.get_device_name()
	print("DEVICE ",name)
	for software in ["llvmpipe","lavapipe","swiftshader","basic render","software rasterizer"]:
		if software in name.to_lower():
			rd.free()
			quit(2)
			return
	var bytes=build(rd)
	rd.free()
	if bytes.size()!=Tables.SIZE*4:
		quit(2)
		return
	var file=FileAccess.open(Tables.FILE,FileAccess.WRITE)
	if not file:
		quit(1)
		return
	file.store_buffer(bytes)
	file.close()
	print("GPU_TABLES ",Tables.ROAD," ",Tables.SIZE-Tables.ROAD)
	quit()
