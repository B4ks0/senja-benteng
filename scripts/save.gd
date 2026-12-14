extends Node
const FILE := "user://senja_profile.json"
const LEVEL_COUNT := 12
const AVATARS := ["Satria Fajar", "Wira Rimba", "Sekar Senja", "Jaga Bara"]
const COLORS := [Color("719aa5"),Color("8ea86a"),Color("aa80bd"),Color("d17b64")]
const LEVELS := ["Gapura Senja", "Titian Bambu", "Lembah Beringin", "Gardu Rimba", "Jejak Rembulan", "Pelataran Bata", "Tebing Bara", "Benteng Tanah Merah", "Puncak Kabut", "Jalan Pelita", "Menara Pusaka", "Mahkota Nusantara"]
var data: Dictionary = {"name":"", "avatar":0, "unlocked":1, "results":{}, "run":{}, "large_controls":false, "show_hints":true, "adaptive_mode":true, "record_research":true, "meteor_challenge":true}
var selected := 1
var continuing := false
var status := ""
func _ready() -> void:
	load_profile()
func load_profile() -> void:
	if not FileAccess.file_exists(FILE): return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if not parsed is Dictionary:
		status = "Save tidak terbaca. Profil baru siap dibuat."
		return
	for key in data.keys():
		if parsed.has(key) and typeof(parsed[key]) == typeof(data[key]): data[key] = parsed[key]
	# JSON numbers are floats.
	data.avatar = clampi(int(parsed.get("avatar",0)),0,3)
	data.unlocked = clampi(int(parsed.get("unlocked",1)),1,LEVEL_COUNT)
	data.name = str(data.name).strip_edges().left(18)
func save_profile() -> bool:
	var temp := FILE + ".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file == null:
		status = "Penyimpanan gagal. Periksa ruang penyimpanan perangkat."
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	var result := DirAccess.rename_absolute(temp,FILE)
	status = "Progres tersimpan" if result == OK else "Penyimpanan gagal"
	return result == OK
func start_level(number: int, resume: bool = false) -> void:
	selected = clampi(number,1,int(data.unlocked))
	continuing = resume
	if not resume:
		data.run = {}
		save_profile()
	get_tree().change_scene_to_file("res://scenes/world.tscn")
func record_result(number: int, stars: int, coins: int, seconds: float, deaths: int) -> void:
	var key := str(number)
	var previous: Dictionary = data.results.get(key,{})
	data.results[key] = {"stars":maxi(stars,int(previous.get("stars",0))),"coins":maxi(coins,int(previous.get("coins",0))),"time":minf(seconds,float(previous.get("time",999999))),"deaths":mini(deaths,int(previous.get("deaths",999999)))}
	data.unlocked = mini(LEVEL_COUNT,maxi(int(data.unlocked),number+1))
	data.run = {}
	save_profile()
func total_stars() -> int:
	var result := 0
	for entry in data.results.values(): result += int(entry.get("stars",0))
	return result
