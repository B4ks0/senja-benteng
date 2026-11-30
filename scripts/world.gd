extends Node2D
const SAVE := "user://kerajaan_batu.json"
var health := 6
var coins := 0
var crystals := 0
var upgraded := false
var won := false
var paused := false
var collected: Array = []
var defeated: Array = []
var toast_time := 0.0
var autosave := 0.0
var touch_actions: Dictionary = {}
@onready var player = $Player
@onready var hud: Label = $UI/Root/Top/Stats
@onready var quest: Label = $UI/Root/Top/Quest
@onready var region: Label = $UI/Root/Region
@onready var toast: Label = $UI/Root/Toast
@onready var menu: PanelContainer = $UI/Root/Menu
@onready var menu_title: Label = $UI/Root/Menu/Column/Title
@onready var menu_text: Label = $UI/Root/Menu/Column/Text
@onready var resume_button: Button = $UI/Root/Menu/Column/Resume

func _ready() -> void:
	$UI/Root/Attack.pressed.connect(player.attack)
	$UI/Root/Interact.pressed.connect(interact)
	$UI/Root/Pause.pressed.connect(toggle_pause)
	$UI/Root/MapButton.pressed.connect(toggle_map)
	resume_button.pressed.connect(toggle_pause)
	$UI/Root/Menu/Column/Restart.pressed.connect(new_game)
	load_game()
	update_gate()
	update_hud()
	if won:
		show_victory()
	else:
		notify("Temui Tetua di desa. Panah: jalan • SERANG: pedang • AKSI: bicara/peti • PETA: lokasi", 9.0)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not event.pressed:
			touch_actions.erase(event.index)
			return
		if $UI/Root/MapPanel.visible:
			toggle_map()
			get_viewport().set_input_as_handled()
			return
		if menu.visible:
			if resume_button.visible and resume_button.get_global_rect().has_point(event.position):
				toggle_pause()
			elif $UI/Root/Menu/Column/Restart.get_global_rect().has_point(event.position):
				new_game()
			get_viewport().set_input_as_handled()
			return
		for control_name in ["Up", "Down", "Left", "Right", "Attack", "Interact", "Pause", "MapButton"]:
			var control: Control = get_node("UI/Root/" + control_name)
			if not control.get_global_rect().has_point(event.position): continue
			match control_name:
				"Attack": player.attack()
				"Interact": interact()
				"Pause": toggle_pause()
				"MapButton": toggle_map()
				_: touch_actions[event.index] = control_name
			get_viewport().set_input_as_handled()
			return
	elif event is InputEventScreenDrag and touch_actions.has(event.index):
		touch_actions[event.index] = ""
		for control_name in ["Up", "Down", "Left", "Right"]:
			if get_node("UI/Root/" + control_name).get_global_rect().has_point(event.position):
				touch_actions[event.index] = control_name
		get_viewport().set_input_as_handled()

func touch_direction() -> Vector2:
	var active: Array = touch_actions.values()
	for control_name in ["Up", "Down", "Left", "Right"]:
		get_node("UI/Root/" + control_name).modulate = Color(1.3, 1.2, 0.8) if active.has(control_name) else Color.WHITE
	return Vector2(float($UI/Root/Right.is_pressed() or active.has("Right")) - float($UI/Root/Left.is_pressed() or active.has("Left")), float($UI/Root/Down.is_pressed() or active.has("Down")) - float($UI/Root/Up.is_pressed() or active.has("Up")))

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E: interact()
		elif event.keycode == KEY_M: toggle_map()
		elif event.keycode == KEY_ESCAPE:
			if $UI/Root/MapPanel.visible: toggle_map()
			else: toggle_pause()

func _physics_process(delta: float) -> void:
	if paused or won: return
	toast_time -= delta
	toast.visible = toast_time > 0
	autosave += delta
	if autosave >= 12.0:
		autosave = 0
		save_game()
	var p: Vector2 = player.position
	if p.x > 1700 and p.y < 900: region.text = "BENTENG RAJA ABU"
	elif p.x > 1450 and p.y > 1000: region.text = "HUTAN LUMUT"
	elif p.y < 850 and p.x < 1200: region.text = "RERUNTUHAN UTARA"
	elif p.x > 1200: region.text = "TEPI SUNGAI"
	else: region.text = "DESA BATUHIJAU"
	for item in $Items.get_children():
		if item.get_meta("kind") in ["crystal", "coin", "heart"] and player.position.distance_to(item.position) < 40.0:
			collect(item)

func update_hud() -> void:
	hud.text = "HP %d/6    EMAS %d    KRISTAL %d/3    %s" % [health, coins, crystals, "PEDANG +" if upgraded else "PEDANG BESI"]
	if won:
		quest.text = "MISI SELESAI: Kerajaan bebas dari Raja Abu!"
		return
	quest.text = "MISI: Cari 3 kristal: reruntuhan, hutan, kuil timur." if crystals < 3 else "MISI: Gerbang terbuka! Kalahkan Raja Abu di kastel utara-timur."

func notify(message: String, duration: float = 4.5) -> void:
	toast.text = message
	toast_time = duration
	toast.show()

func interact() -> void:
	if paused or won: return
	for npc in $Villagers.get_children():
		if player.position.distance_to(npc.position) < 95.0:
			match str(npc.name):
				"Elder": notify("TETUA: Ambil tiga kristal di reruntuhan utara, hutan tenggara, dan kuil timur. Buka benteng, kalahkan Raja Abu!", 8)
				"Healer":
					health = 6
					notify("TABIB: Lukamu pulih. Kembali ke desa kapan pun kamu butuh pertolongan.")
				"Smith":
					if upgraded: notify("PANDAI BESI: Pedangmu sudah diperkuat. Raja Abu menunggumu!")
					elif coins >= 5:
						coins -= 5
						upgraded = true
						notify("PANDAI BESI: Pedang diperkuat! Serangan kini dua kali lebih kuat.")
					else: notify("PANDAI BESI: Bawa 5 emas dari peti atau monster untuk memperkuat pedangmu.")
			update_hud()
			save_game()
			return
	for item in $Items.get_children():
		if item.get_meta("kind") == "chest" and player.position.distance_to(item.position) < 80:
			collect(item)
			return
	if player.position.distance_to(Vector2(2208, 875)) < 140 and crystals < 3:
		notify("GERBANG TERKUNCI: Butuh tiga kristal untuk membuka segel.")
	else:
		notify("Dekati warga atau peti lalu tekan AKSI. Kristal dan emas diambil dengan menyentuhnya.")

func collect(item: Node2D) -> void:
	if collected.has(str(item.name)): return
	collected.append(str(item.name))
	match str(item.get_meta("kind")):
		"crystal":
			crystals += 1
			notify("Kristal ditemukan! %d/3. %s" % [crystals, "Segel gerbang benteng terbuka!" if crystals == 3 else "Terus jelajahi kerajaan."])
			update_gate()
		"chest":
			coins += 5
			notify("Peti dibuka: +5 emas! Temui pandai besi untuk memperkuat pedang.")
		"coin": coins += 1
		"heart":
			health = mini(health + 2, 6)
			notify("Ramuan: +2 HP")
	item.hide()
	item.queue_free()
	update_hud()
	save_game()

func update_gate() -> void:
	$CastleGate.visible = crystals < 3
	$CastleGate/CollisionShape2D.set_deferred("disabled", crystals >= 3)

func enemy_defeated(enemy_name: String, is_boss: bool) -> void:
	defeated.append(str(enemy_name))
	coins += 2 if not is_boss else 20
	if is_boss:
		won = true
		show_victory()
	else: notify("Monster dikalahkan! +2 emas", 1.6)
	update_hud()
	save_game()

func respawn() -> void:
	health = 6
	coins = maxi(coins - 2, 0)
	player.position = Vector2(480, 1390)
	player.velocity = Vector2.ZERO
	player.invincible = 2.0
	$Player/Camera2D.reset_smoothing()
	notify("Diselamatkan tabib! Kembali ke desa, kehilangan 2 emas. Kristal tetap aman.", 6)
	update_hud()
	save_game()

func toggle_map() -> void:
	if won or menu.visible: return
	touch_actions.clear()
	$UI/Root/MapPanel.visible = not $UI/Root/MapPanel.visible
	paused = $UI/Root/MapPanel.visible
	$UI/Root/MapPanel/MapWorld/PlayerMarker.position = player.position
	save_game()

func toggle_pause() -> void:
	if won: return
	touch_actions.clear()
	paused = not paused
	menu.visible = paused
	menu_title.text = "KERAJAAN BATU"
	menu_text.text = "Perjalanan tersimpan otomatis.\nKumpulkan kristal, perkuat pedang, bebaskan kerajaan."
	resume_button.visible = true
	save_game()

func show_victory() -> void:
	touch_actions.clear()
	menu.show()
	menu_title.text = "KERAJAAN BEBAS!"
	menu_text.text = "Raja Abu tumbang. Tiga kristal memulihkan kerajaan.\nKamu pulang sebagai pahlawan. Emas: %d" % coins
	resume_button.hide()

func save_game() -> void:
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"health":health,"coins":coins,"crystals":crystals,"upgraded":upgraded,"won":won,"collected":collected,"defeated":defeated,"x":player.position.x,"y":player.position.y}))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE): return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not parsed is Dictionary: return
	var data: Dictionary = parsed
	health = clampi(int(data.get("health", 6)), 1, 6)
	coins = int(data.get("coins", 0))
	crystals = clampi(int(data.get("crystals", 0)), 0, 3)
	upgraded = bool(data.get("upgraded", false))
	won = bool(data.get("won", false))
	collected = data.get("collected", [])
	defeated = data.get("defeated", [])
	player.position = Vector2(float(data.get("x",480)),float(data.get("y",1390))).clamp(Vector2(45,45),Vector2(2835,1875))
	for item in $Items.get_children():
		if collected.has(str(item.name)):
			item.hide()
			item.queue_free()
	for enemy in $Enemies.get_children():
		if defeated.has(str(enemy.name)):
			enemy.remove_from_group("enemies")
			enemy.hide()
			enemy.queue_free()

func new_game() -> void:
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(SAVE)
	get_tree().reload_current_scene()
