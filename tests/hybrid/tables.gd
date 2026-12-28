extends RefCounted
# Indexed by vehicle, longitudinal cell and lateral cell, then driver type,
# follower and lead speed. Populated before starting any accelerated race.
const MODELS=9
const ROAD=MODELS*800*64
const SPEEDS=84
const SIZE=ROAD+6*SPEEDS*SPEEDS
const FILE="res://decisions.bin"
static var data=PackedInt32Array()

static func load_file():
	data=FileAccess.get_file_as_bytes(FILE).to_int32_array()
	return data.size()==SIZE

static var road_hits:int=0
static var ai_hits:int=0
