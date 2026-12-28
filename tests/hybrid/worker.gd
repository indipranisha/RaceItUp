extends "res://competition_balance.gd"
const Tables=preload("res://tables.gd")

func _initialize():
	var args=OS.get_cmdline_user_args()
	var hybrid=args[6]=="hybrid"
	if hybrid and not Tables.load_file():
		printerr("Missing or incomplete GPU decisions")
		quit(1)
		return
	# A pipe read blocks until the requested byte count or EOF. The coordinator
	# writes a single ten-digit decimal shard index when a worker is free.
	while true:
		var token=OS.read_buffer_from_stdin(10).get_string_from_ascii()
		if token.is_empty(): break
		if token.length()!=10 or not token.is_valid_int():
			quit(1)
			return
		args[0]=token
		run_batch(args)
		print("COMPLETE ",token)
	if hybrid: print("HITS ",Tables.road_hits," ",Tables.ai_hits)
	quit()
