extends SceneTree
# Only use in the disposable copy made by the desktop workflow.
func _initialize():
	var folder=load("res://src/install_paths.gd").data_dir()
	var allow=OS.get_environment("RACEITUP_TEST_DATA").replace("\\","/")
	if allow.is_empty() or folder.to_lower()!=allow.to_lower() or OS.has_feature("editor"):
		printerr("Refusing to change data outside the test installation: ",folder)
		quit(2)
		return
	var path=folder.path_join("profile.json")
	var first="--first" in OS.get_cmdline_user_args()
	var expected=OS.get_environment("PREVIOUS" if first else "CANDIDATE")
	if expected and ProjectSettings.get_setting("application/config/version")!=expected:
		quit(6)
		return
	if first==FileAccess.file_exists(path):
		printerr("Unexpected profile state on launch")
		quit(3)
		return
	var p=load("res://src/profile.gd").new()
	if first:
		p.data.stamps=[0,2,4]
		p.data.options.music=17
		p.data.cars[0].name="TEST"
		p.data.records={"demo":{"score":{"value":110,"hits":0,"metres":60,"car":"SUV","date":"QA"}}}
		if not p.save():
			quit(4)
			return
	var valid=p.data.stamps==[0,2,4] and p.data.options.music==17 and p.data.cars[0].name=="TEST" and p.data.records.get("demo",{}).get("score",{}).get("value")==110
	var drive=load("res://src/run.gd").new(p.data.options,4,0,true,0,42)
	drive.start=0
	for tick in 120: drive.step(true,false,0.0,false,true)
	valid=valid and drive.speed>40 and drive.boost
	if not first:
		# The first install may be an older release. The replacement must
		# contain all changes even when the two builds have the same version.
		var dash=load("res://src/dashboard.gd").new()
		var updater=load("res://src/updater.gd").new()
		var combined=drive.has_method("damage") and dash.has_method("health_meter") and updater.has_method("mac_request")
		if OS.get_name()=="macOS" and updater.has_method("agent_path"):
			combined=combined and updater.AGENT_NAME=="RaceItUp Update Agent" and FileAccess.file_exists(updater.agent_path())
		var wordmark=load("res://assets/wordmark.png")
		combined=combined and wordmark is Texture2D and wordmark.get_width()>0
		var car=load("res://src/car.gd")
		combined=combined and dash.has_method("route_map") and car.HORNS[car.design(8).horn]=="Creta Signature"
		dash.free()
		updater.http.free()
		updater.free()
		if not combined:
			printerr("Incomplete build. Expected car damage, health meter, map, Creta horn and updated downloader.")
			quit(8)
			return
		# Check the raw PNG as loaded by the engine before scene import.
		var logo_path=ProjectSettings.get_setting("application/boot_splash/image","")
		var logo=Image.new()
		if logo_path!="res://assets/boot.png" or logo.load_png_from_buffer(FileAccess.get_file_as_bytes(logo_path))!=OK:
			printerr("Missing packaged boot logo")
			quit(7)
			return
		var ink=logo.get_used_rect()
		valid=valid and ProjectSettings.get_setting("application/boot_splash/show_image",true)
		valid=valid and ProjectSettings.get_setting("application/boot_splash/bg_color").a==0
		valid=valid and logo.get_pixel(0,0).a==0 and ink.get_center().distance_to(logo.get_size()/2)<=2
		valid=valid and ink.size.x>logo.get_width()*.38 and ink.size.x<logo.get_width()*.46
		# The version occupies the previously transparent strip below the U.
		var label=logo.get_region(Rect2i(1510,784,156,35)).get_used_rect()
		valid=valid and label.size.x>70 and label.size.y>10 and abs(label.get_center().x-78)<6
		print("Installed transparent RaceItUp splash ",ink.size," with version ",label.size)
		# Verify the installed candidate reads the previous unrestricted setting.
		drive.traffic.clear()
		for tick in 320: drive.step(true,false,0.0,false,false)
		valid=valid and is_equal_approx(drive.speed,210.0)
		for tick in 90: drive.step(true,false,0.0,false,true)
		valid=valid and is_equal_approx(drive.speed,270.0) and drive.gear==6
		print("Installed Level 5 Nitrox speed ",drive.speed)
	print("Desktop save and drive probe: ",valid)
	quit(0 if valid else 5)
