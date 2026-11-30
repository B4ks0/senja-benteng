extends Node
## Online logistic regression, trained only AFTER a forward crossing resolves.
const VERSION := "online-logistic-v1"
const FILE := "user://senja_ml.json"
const EVENTS := "user://senja_events.jsonl"
const PRIOR := [1.1, -0.9, -0.4, 0.2, 1.1]
const TARGET := 0.75
const WARMUP := 8
const RATE := 0.12
var weights: Array = PRIOR.duplicate()
var samples := 0
var successes := 0
var recent := 0.5
var loss_sum := 0.0
var brier_sum := 0.0
var participant := ""
var epoch_id := ""
var session := ""
var io_status := ""
var adaptive := true
var recording := true

func _ready() -> void:
	participant = "P-" + str(Time.get_unix_time_from_system()).replace(".", "-")
	epoch_id = participant + "-M1"
	load_model()
	recording = bool(Save.data.record_research)
func features(gap: float, rise: float, width: float, history: float = -1.0) -> Array:
	return [1.0, clampf((gap-50.0)/22.0,-1.5,1.5), clampf(rise/32.0,-1,1), clampf((width-90.0)/90.0,-1,1), 2.0*(recent if history < 0 else history)-1.0]
func predict(x: Array) -> float:
	var score := 0.0
	for i in range(5): score += float(weights[i])*float(x[i])
	return 1.0/(1.0+exp(-clampf(score,-20,20)))
func observe(x: Array, success: bool, context: Dictionary) -> Dictionary:
	var before := predict(x)
	var y := 1.0 if success else 0.0
	var loss := -(y*log(maxf(before,0.000001))+(1-y)*log(maxf(1-before,0.000001)))
	var old := weights.duplicate()
	for i in range(5):
		var regularizer := 0.001*float(weights[i]) if i > 0 else 0.0
		weights[i] = clampf(float(weights[i])-RATE*((before-y)*float(x[i])+regularizer),-6,6)
	samples += 1
	successes += int(success)
	recent = 0.85*recent+0.15*y
	loss_sum += loss
	brier_sum += pow(before-y,2)
	var row := context.duplicate(true)
	row.merge({"features":x,"success":int(success),"p_before":before,"loss":loss,"brier":pow(before-y,2),"n_after":samples,"weights_before":old,"weights_after":weights.duplicate(),"recent_after":recent},true)
	log_event("attempt",row)
	save_model()
	return row
func choose_gap(current: float, rise: float, width: float) -> Dictionary:
	if not adaptive or samples < WARMUP:
		return {"gap":current,"prediction":predict(features(current,rise,width)),"reason":"fixed" if not adaptive else "warmup"}
	var chosen := current
	var error := INF
	# Small bounded adjustments; never change speed/jump power or current platform.
	for candidate in range(32,73,2):
		if absf(float(candidate)-current)>4.01: continue
		var p := predict(features(candidate,rise,width))
		var objective := absf(p-TARGET)+0.002*absf(float(candidate)-current)
		if objective < error:
			error = objective
			chosen = float(candidate)
	return {"gap":chosen,"prediction":predict(features(chosen,rise,width)),"reason":"model_target"}
func begin_session(level: int, is_adaptive: bool, resumed_id: String = "") -> void:
	adaptive = is_adaptive
	session = resumed_id if not resumed_id.is_empty() else participant+"-"+str(Time.get_ticks_usec())
	log_event("resume" if not resumed_id.is_empty() else "session_start",{"level":level,"seed":level*983,"weights":weights.duplicate(),"samples":samples,"target":TARGET,"warmup":WARMUP})
func log_event(kind: String, data: Dictionary) -> void:
	if not recording: return
	var row := data.duplicate(true)
	row.merge({"event":kind,"model":VERSION,"epoch":epoch_id,"participant":participant,"session":session,"condition":"adaptive" if adaptive else "fixed","unix_time":Time.get_unix_time_from_system()},true)
	var file := FileAccess.open(EVENTS,FileAccess.READ_WRITE if FileAccess.file_exists(EVENTS) else FileAccess.WRITE)
	if file == null:
		io_status = "Log lokal gagal ditulis"
		return
	file.seek_end()
	file.store_line(JSON.stringify(row))
	file.close()
func save_model() -> void:
	var file := FileAccess.open(FILE+".tmp",FileAccess.WRITE)
	if file == null:
		io_status = "Model gagal disimpan"
		return
	file.store_string(JSON.stringify({"version":VERSION,"weights":weights,"samples":samples,"successes":successes,"recent":recent,"loss_sum":loss_sum,"brier_sum":brier_sum,"participant":participant,"epoch":epoch_id}))
	file.close()
	if DirAccess.rename_absolute(FILE+".tmp",FILE) != OK: io_status = "Model gagal disimpan"
func load_model() -> void:
	if not FileAccess.file_exists(FILE): return
	var data = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if not data is Dictionary or data.get("version","") != VERSION: return
	var w = data.get("weights",[])
	if not w is Array or w.size()!=5: return
	for value in w:
		if not (value is float or value is int) or not is_finite(float(value)) or absf(float(value))>6: return
	weights = w.duplicate()
	samples = maxi(0,int(data.get("samples",0)))
	successes = clampi(int(data.get("successes",0)),0,samples)
	recent = clampf(float(data.get("recent",0.5)),0,1)
	loss_sum = maxf(0,float(data.get("loss_sum",0)))
	brier_sum = maxf(0,float(data.get("brier_sum",0)))
	participant = str(data.get("participant",participant))
	epoch_id = str(data.get("epoch",epoch_id))
func reset_model() -> void:
	log_event("model_reset",{"old_samples":samples})
	weights = PRIOR.duplicate()
	samples = 0
	successes = 0
	recent = 0.5
	loss_sum = 0
	brier_sum = 0
	epoch_id = participant+"-M"+str(Time.get_ticks_usec())
	save_model()
func summary() -> String:
	return "Model lokal: %d percobaan berlabel\nBerhasil %d • Gagal %d\nRata-rata log-loss sebelum update: %.3f\nBrier sebelum update: %.3f\n%s" % [samples,successes,samples-successes,loss_sum/maxi(samples,1),brier_sum/maxi(samples,1),"Kalibrasi awal (8 percobaan)" if samples<WARMUP else "Model siap menyesuaikan rintangan"]
func export_data() -> String:
	var path := "res://research_exports"
	if DirAccess.make_dir_recursive_absolute(path) != OK:
		path = "user://research_exports"
		DirAccess.make_dir_recursive_absolute(path)
	var stem := path+"/senja_"+str(Time.get_unix_time_from_system()).replace(".","_")
	var csv := FileAccess.open(stem+"_attempts.csv",FileAccess.WRITE)
	if csv == null: return "Ekspor gagal: folder tidak dapat ditulis."
	csv.store_csv_line(PackedStringArray(["participant","session","attempt_id","epoch","condition","level","source","target","gap","rise","width","success","p_before","loss","brier","duration","jumps","n_after","features","weights_before","weights_after"]))
	if FileAccess.file_exists(EVENTS):
		var source := FileAccess.open(EVENTS,FileAccess.READ)
		while source.get_position()<source.get_length():
			var row = JSON.parse_string(source.get_line())
			if not row is Dictionary or row.get("event","")!="attempt": continue
			var fields := PackedStringArray()
			for key in ["participant","session","attempt_id","epoch","condition","level","source","target","gap","rise","width","success","p_before","loss","brier","duration","jumps","n_after","features","weights_before","weights_after"]:
				fields.append(JSON.stringify(row.get(key)) if row.get(key) is Array else str(row.get(key,"")))
			csv.store_csv_line(fields)
		DirAccess.copy_absolute(EVENTS,stem+"_events.jsonl")
	csv.close()
	save_model()
	DirAccess.copy_absolute(FILE,stem+"_model.json")
	return "Ekspor tersimpan: "+ProjectSettings.globalize_path(stem)+"_*"
