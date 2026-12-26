extends SceneTree
const Updater=preload("res://src/updater.gd")
const Profile=preload("res://src/profile.gd")
var failures=0
var checks=0
func verify(result,label):
	checks+=1
	if not result:
		printerr("FAIL ",label)
		failures+=1

# Complete native transfers against a saved, signed response without network access.
func mac_transfer_checks(dir,bytes):
	var u=Updater.new()
	u.folder=dir
	u.current="0.0.0"
	for status in [0,1]:
		u.state="checking"
		u.feed_file=dir+"/feed.tmp"
		var file=FileAccess.open(u.feed_file,FileAccess.WRITE)
		file.store_buffer(bytes)
		file.close()
		u.transfer_pid=OS.create_process("/bin/sh",["-c","exit "+str(status)])
		verify(u.transfer_pid>0,"start test process")
		if u.transfer_pid<=0: break
		while OS.is_process_running(u.transfer_pid): OS.delay_msec(10)
		u.poll_transfer()
		verify(u.state==("available" if status==0 else "error"),"native transfer exit status")
		verify(u.transfer_pid==0 and not FileAccess.file_exists(dir+"/feed.tmp"),"remove feed")
	u.state="downloading"
	u.download=dir+"/partial"
	var part=FileAccess.open(u.download,FileAccess.WRITE)
	part.store_8(123)
	part.close()
	u.transfer_pid=OS.create_process("/bin/sleep",["5"])
	verify(u.transfer_pid>0 and u.downloaded_bytes()==1,"native transfer progress")
	u.cancel()
	verify(u.state=="available" and u.transfer_pid==0 and not FileAccess.file_exists(u.download),"cancel partial transfer")
	u.http.free()
	u.free()

func _initialize():
	var updater=Updater.new()
	updater.transition("checking")
	updater.received(HTTPRequest.RESULT_CANT_CONNECT,0,[],PackedByteArray())
	verify(updater.state=="error" and updater.failures==1 and updater.retry_after-Time.get_ticks_msec()<=20000,"retry first offline startup")
	updater.transition("checking")
	updater.transition("current")
	verify(updater.failures==0 and updater.retry_after>Time.get_ticks_msec()+290000,"resume ordinary checks after recovery")
	updater.http.free()
	updater.free()
	for a in ["0.4.0","0.9.9","1.0.0","1.25.46"]:
		verify(not Updater.newer(a,a),"no reinstall")
	verify(Updater.newer("0.10.0","0.9.99"),"numeric comparison")
	verify(not Updater.newer("0.3.1","0.4.0"),"no downgrade")
	for bad in ["01.0.2","2.0","0.4.0-beta","latest","../../2","-1.1.1","1.1.13\n",null]:
		verify(not Updater.newer(bad,"0.0.1"),"reject malformed version")
	var test_dir=ProjectSettings.globalize_path("user://qa-"+str(Time.get_ticks_usec()))
	DirAccess.make_dir_recursive_absolute(test_dir)
	var old=test_dir+"/old"
	var new_path=test_dir+"/new"
	var legacy=Profile.new(old)
	legacy.data.slot=3
	legacy.data.options.music=17
	legacy.data.stamps=[0,1]
	legacy.data.cars[3].name="TEST"
	legacy.data.records={"test":{"time":{"value":192,"car":"SUV","metres":32,"hits":0,"date":"test"}}}
	verify(legacy.save(),"seed profile")
	verify(legacy.save(),"backup")
	var output=Profile.new(new_path)
	output.migrate(old)
	verify(FileAccess.get_sha256(old)==FileAccess.get_sha256(new_path),"migration")
	output=Profile.new(new_path)
	verify(output.data.records.test.time.value==192 and output.data.cars[3].name=="TEST" and output.data.options.music==17,"reload")
	var f=FileAccess.open(old,FileAccess.WRITE)
	f.store_string("{")
	f.close()
	DirAccess.remove_absolute(new_path)
	output.migrate(old)
	verify(FileAccess.get_sha256(old+".bak")==FileAccess.get_sha256(new_path),"recover legacy backup")
	var info={"bytes":1,"hash":FileAccess.get_sha256(old)}
	verify(Updater.matches(old,info),"matching file")
	info.hash="0".repeat(64)
	verify(not Updater.matches(old,info),"reject tampered download")
	info.bytes=99
	verify(not Updater.matches(old,info),"reject truncation")
	for file in [old,old+".bak",new_path]: DirAccess.remove_absolute(file)
	for path in OS.get_cmdline_user_args():
		var bytes=FileAccess.get_file_as_bytes(path)
		for os in ["macOS","Windows","Linux"]:
			var signed_asset=Updater.verified(bytes,os)
			verify(signed_asset.get("name")==Updater.PACKAGES[os],"signed "+os)
		if OS.get_name()=="macOS": mac_transfer_checks(test_dir,bytes)
		var env=JSON.parse_string(bytes.get_string_from_utf8())
		env.body+=" "
		verify(Updater.verified(JSON.stringify(env).to_utf8_buffer(),"macOS").is_empty(),"tampered feed")
	DirAccess.remove_absolute(test_dir)
	print("UPDATES ",checks," checks, ",failures," failures")
	quit(int(failures>0))
