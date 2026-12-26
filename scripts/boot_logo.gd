extends SceneTree
# Sync the desktop assets from the brand kit before importing the project.
# godot --headless --path game --script ../scripts/boot_logo.gd

func _initialize():
	var brand=ProjectSettings.globalize_path("res://../branding/")
	var assets=ProjectSettings.globalize_path("res://assets/")
	var files={"icons/raceitup.svg":"icon.svg","logos/raceitup-on-dark.png":"wordmark.png"}
	for source in files:
		if DirAccess.copy_absolute(brand+source,assets+files[source])!=OK:
			printerr("Cannot copy ",source)
			quit(1)
			return
	var logo=Image.load_from_file(assets+"wordmark.png")
	if not logo or logo.is_empty():
		quit(1)
		return
	logo=logo.get_region(logo.get_used_rect())
	logo.resize(1076,roundi(1076.0*logo.get_height()/logo.get_width()),Image.INTERPOLATE_LANCZOS)
	var splash=Image.create(2560,1440,false,Image.FORMAT_RGBA8)
	splash.blit_rect(logo,Rect2i(Vector2i.ZERO,logo.get_size()),(splash.get_size()-logo.get_size())/2)
	quit(int(splash.save_png(assets+"boot.png")!=OK))
