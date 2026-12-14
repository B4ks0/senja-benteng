extends Node2D
const Story = preload("res://scripts/story.gd")
const StoryActor = preload("res://scripts/story_actor.gd")
const MeteorShower = preload("res://scripts/meteor_shower.gd")
var meteor_shower: MeteorShower
var story_intro_pending := true
var actors: Array[Node2D] = []
var active_actor: Node2D
var talk_button: Button
var ending := false
var farewells_heard: Array = []
var overlay_tween: Tween
var player_motion_time := 0.0
var atmosphere_time := 0.0
var moving_clouds: Array[Node2D] = []
var moving_flags: Array[Node2D] = []
var lantern_flames: Array[Node2D] = []
var rescued_larasati := false
var touches: Dictionary = {}
var jumps := 0
var coins := 0
var checkpoint := Vector2(60,200)
var complete := false
var jump_held := false
var time := 0.0
var paused := false
var deaths := 0
var elapsed := 0.0
var level := 1
var picked: Array = []
var checkpoint_index := 0
var total_coins := 17
var finish_x := 2640.0
var overlay: PanelContainer
var overlay_column: VBoxContainer
var checkpoint_points: Array[Vector2] = []
var auto_save_timer := 0.0
var ml_attempt: Dictionary = {}
var ml_last_floor := 0
var ml_seen_right := 480.0
var ml_last_message := ""
var ml_indicator: Label
var ml_ready := false
@onready var player: CharacterBody2D = $Player
func _ready() -> void:
	Input.emulate_mouse_from_touch = false
	level = Save.selected
	configure_level()
	meteor_shower = MeteorShower.new()
	add_child(meteor_shower)
	meteor_shower.setup(self, level, bool(Save.data.meteor_challenge))
	build_overlay()
	build_story_encounter()
	prepare_atmosphere()
	setup_ml()
	for block in $World.get_children():
		var body := StaticBody2D.new()
		var collider := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		var size: Vector2 = block.get_meta("size")
		shape.size = size
		collider.shape = shape
		collider.position = size / 2
		body.add_child(collider)
		block.add_child(body)
	$UI/Jump.pressed.connect(jump)
	$Player/Art/Armor.color = Save.COLORS[int(Save.data.avatar)]
	$Player/Art/Cape.color = Save.COLORS[int(Save.data.avatar)].darkened(0.25)
	$UI/Title.text = "%02d  %s" % [level,Save.LEVELS[level-1]]
	$UI/Title.add_theme_font_size_override("font_size",13)
	$UI/Hint.visible = bool(Save.data.show_hints)
	$UI/Hint.text = "%s • Lompat ganda • Gapura Senja" % Save.data.name
	if bool(Save.data.large_controls):
		for control in [$UI/Left,$UI/Right,$UI/Jump]:
			control.offset_top -= 12
	if Save.continuing:
		restore_run()
	Save.continuing = false
	update_status()
	log_layout("loaded_layout")
	if story_intro_pending:
		show_chapter_intro()
	save_run()
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		use_story_action()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if not complete and not story_intro_pending and active_actor == null:
			if paused: resume_game()
			else: pause_game()
		return
	if event is InputEventScreenTouch:
		if not event.pressed:
			touches.erase(event.index)
			return
		if overlay.visible:
			# Modal buttons use Godot's native GUI press/release handling.
			return
		if talk_button.visible and talk_button.get_global_rect().has_point(event.position):
			use_story_action()
			get_viewport().set_input_as_handled()
			return
		if $UI/Pause.get_global_rect().has_point(event.position):
			pause_game()
			get_viewport().set_input_as_handled()
			return
		for control in [$UI/Left,$UI/Right,$UI/Jump]:
			if control.get_global_rect().has_point(event.position):
				if control == $UI/Jump: jump()
				else: touches[event.index] = -1 if control == $UI/Left else 1
				get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and touches.has(event.index):
		touches[event.index] = -1 if $UI/Left.get_global_rect().has_point(event.position) else (1 if $UI/Right.get_global_rect().has_point(event.position) else 0)
func jump() -> void:
	if complete or paused: return
	if jumps < 2:
		player.velocity.y = -270.0
		jumps += 1
func prepare_atmosphere() -> void:
	for part in $Backdrop.get_children():
		if str(part.name).begins_with("Cloud"):
			moving_clouds.append(part)
	for part in $Details.get_children():
		var part_name := str(part.name)
		if part_name.begins_with("Fire"): lantern_flames.append(part)
		if part_name.begins_with("BannerBlock") or part_name.begins_with("BannerStripe"):
			moving_flags.append(part)
	for block in $World.get_children():
		var flag := block.get_node_or_null("UmbulSenja") as Node2D
		if flag != null: moving_flags.append(flag)
	for flag in moving_flags:
		set_polygon_pivot(flag, Vector2(0.0, 0.0))
	for flame in lantern_flames:
		set_polygon_pivot(flame, Vector2(0.5, 1.0))

func set_polygon_pivot(shape: Polygon2D, ratio: Vector2) -> void:
	var bounds := Rect2(shape.polygon[0], Vector2.ZERO)
	for point in shape.polygon:
		bounds = bounds.expand(point)
	var pivot := bounds.position + bounds.size * ratio
	shape.position += pivot
	shape.offset -= pivot

func _process(delta: float) -> void:
	atmosphere_time += delta
	for index in range(moving_clouds.size()):
		moving_clouds[index].position.x = sin(atmosphere_time * 0.27 + floorf(index / 2.0)) * 12.0
	for flag in moving_flags:
		flag.skew = sin(atmosphere_time * 4.0) * 0.07
	for flame in lantern_flames:
		var flicker := sin(atmosphere_time * 12.0 + flame.get_index())
		flame.modulate.a = 0.84 + flicker * 0.14
		flame.scale.y = 1.0 + flicker * 0.09

func _physics_process(delta: float) -> void:
	if paused or complete: return
	if not ending:
		elapsed += delta
	auto_save_timer += delta
	if auto_save_timer > 10:
		auto_save_timer = 0
		save_run()
	time += delta
	for i in range(3):
		get_node("Backdrop/Ridge" + str(i)).position.x = -fmod(player.position.x * (0.015 + i * 0.02), 80.0)
	var held := Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_UP)
	if held and not jump_held: jump()
	jump_held = held
	if complete: return
	var direction := 0.0
	for value in touches.values(): direction += float(value)
	if Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A) or $UI/Left.is_pressed(): direction -= 1
	if Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D) or $UI/Right.is_pressed(): direction += 1
	player.velocity.x = clampf(direction,-1,1)*125
	player.velocity.y = minf(player.velocity.y + 720*delta,450)
	player.move_and_slide()
	if ending:
		var last: Node2D = $World.get_child(-1)
		player.position.x = clampf(player.position.x,last.position.x + 12, last.position.x + float(last.get_meta("size").x) - 12)
	else:
		ml_step()
	update_actor_prompt()
	player.position.x = maxf(player.position.x,9)
	if player.is_on_floor():
		jumps = 0
		for index in range(checkpoint_points.size()):
			if player.position.distance_to(checkpoint_points[index]) < 50 and index > checkpoint_index:
				checkpoint_index = index
				checkpoint = checkpoint_points[index]
				save_run()
				$UI/Hint.text = "GARDU SINGGAH • TERSIMPAN"
	animate_player(delta, direction)
	if ending: return
	if player.position.y > 360:
		resolve_attempt(false,"fall")
		respawn_at_checkpoint()
	meteor_shower.step(delta)
	for coin in $Coins.get_children():
		coin.rotation = sin(time*3)*0.12
		if player.position.distance_to(coin.position+Vector2(0,13)) < 22:
			picked.append(str(coin.name))
			coin.queue_free()
			$Coins.remove_child(coin)
			coins += 1
			update_status()
			save_run()
	if player.position.x > finish_x:
		if level == 11 and not rescued_larasati:
			player.position.x = finish_x
			$UI/Hint.show()
			$UI/Hint.text = "BANTU PUTRI LARASATI • Kembali sedikit dan ajak dia bicara."
		elif level == Save.LEVEL_COUNT:
			open_ending()
		else:
			finish_level()

func respawn_at_checkpoint() -> void:
	deaths += 1
	player.position = checkpoint
	player.velocity = Vector2.ZERO
	jumps = 0
	ml_last_floor = [0,4,11][checkpoint_index]
	meteor_shower.clear_all()
	$Player/Camera2D.reset_smoothing()
	save_run()

func meteor_zone_entered() -> void:
	$UI/Hint.show()
	$UI/Hint.text = "HUJAN METEOR • Awas tanda merah di tanah, menghindarlah!"

func meteor_hit() -> void:
	if complete or ending: return
	# Tabrakan meteor bukan kegagalan melompat: percobaan DDA disensor, tidak dihitung gagal.
	cancel_attempt("meteor_hit")
	meteor_shower.hits += 1
	AdaptiveML.log_event("meteor_hit",{"level":level,"x":player.position.x,"hits":meteor_shower.hits,"dodged":meteor_shower.dodged,"elapsed":elapsed})
	$UI/Hint.show()
	$UI/Hint.text = "TERSAMBAR METEOR • Kembali ke Gardu Singgah"
	respawn_at_checkpoint()

func animate_player(delta: float, direction: float) -> void:
	player_motion_time += delta
	var art: Node2D = $Player/Art
	var grounded := player.is_on_floor()
	var moving := absf(direction) > 0.1
	if moving: art.scale.x = signf(direction)
	var stride := sin(player_motion_time * 19.0) * 3.0 if grounded and moving else 0.0
	art.get_node("BootL").position = Vector2(stride, -maxf(0.0, stride))
	art.get_node("BootR").position = Vector2(-stride, -maxf(0.0, -stride))
	art.rotation = lerpf(art.rotation, 0.0 if grounded else clampf(player.velocity.y / 1400.0,-0.16,0.16), minf(delta * 12.0,1.0))
	art.get_node("Cape").skew = sin(player_motion_time * (15.0 if moving else 4.0)) * (0.22 if moving else 0.09)
	art.get_node("Sword").rotation = stride * 0.028
	art.get_node("Guard").rotation = stride * 0.028
	art.position.y = sin(player_motion_time * 19.0) if grounded and moving else sin(player_motion_time * 4.0) * 0.5

func configure_level() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = level * 983
	var cursor := 0.0
	var blocks := $World.get_children()
	checkpoint_points.append(Vector2(60,200))
	var previous_y := 225.0
	for index in range(blocks.size()):
		var block: Node2D = blocks[index]
		var original := block.position
		var size: Vector2 = block.get_meta("size")
		var y := 225.0 if index == 0 else clampf(previous_y + rng.randi_range(-28,32),125,225)
		block.position = Vector2(cursor,y)
		previous_y = y
		var offset := block.position - original
		for detail in $Details.get_children():
			if str(detail.name).ends_with("Block"+str(index)): detail.position += offset
		if index > 0:
			$Coins.get_child(index-1).position = Vector2(cursor+size.x/2,y-34)
		if index == 4 or index == 11: checkpoint_points.append(Vector2(cursor+size.x/2,y))
		if index == blocks.size()-1:
			$Castle.position = Vector2(cursor+size.x-200,y)
			finish_x = cursor+size.x-145
			$Player/Camera2D.limit_right = int(cursor+size.x+30)
		cursor += size.x + rng.randi_range(30+level,48+level*2)
	var theme := (level-1)/2
	var tints := [Color("ffffff"),Color("bfddbf"),Color("d3b9e9"),Color("f5b59c"),Color("b9ddf4"),Color("e9c9e7")]
	$World.modulate = tints[theme]
	$Backdrop/Ridge0.modulate = tints[theme]
	$Backdrop/Ridge1.modulate = tints[theme]
	$Details.modulate = tints[theme]

func update_status() -> void:
	$UI/Status.text = "%d/%d" % [coins,total_coins]
	$UI/Status.position.x = 365
	$UI/Status.size.x = 55

func build_overlay() -> void:
	var pause_button := Button.new()
	pause_button.name = "Pause"
	pause_button.text = "II"
	pause_button.position = Vector2(433,5)
	pause_button.size = Vector2(39,32)
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.pressed.connect(pause_game)
	$UI.add_child(pause_button)
	overlay = PanelContainer.new()
	overlay.position = Vector2(65,37)
	overlay.size = Vector2(350,196)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("222b3e")
	style.border_color = Color("c2a177")
	style.set_border_width_all(2)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	overlay.add_theme_stylebox_override("panel",style)
	$UI.add_child(overlay)
	overlay_column = VBoxContainer.new()
	overlay_column.add_theme_constant_override("separation",6)
	overlay.add_child(overlay_column)
	overlay.hide()
func clear_overlay(title: String, description: String, dialogue: bool = false) -> void:
	for child in overlay_column.get_children():
		overlay_column.remove_child(child)
		child.queue_free()
	for text in [title,description]:
		var label := Label.new()
		label.text = text
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",18 if text == title else 12)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 320
		overlay_column.add_child(label)
	overlay.position = Vector2(65, 8 if dialogue else 37)
	overlay.size = Vector2(350, 1 if dialogue else 196)
	if overlay_tween != null: overlay_tween.kill()
	overlay.modulate.a = 0.0
	overlay.show()
	overlay_tween = create_tween()
	overlay_tween.tween_property(overlay, "modulate:a", 1.0, 0.18)
	talk_button.hide()
	Input.emulate_mouse_from_touch = true
	touches.clear()
func option(text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 29
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size",13)
	button.pressed.connect(action, CONNECT_DEFERRED)
	overlay_column.add_child(button)
func show_chapter_intro() -> void:
	paused = true
	var chapter: Array = Story.CHAPTERS[level - 1]
	clear_overlay(chapter[0], chapter[1])
	option("MULAI BAB", begin_chapter)

func begin_chapter() -> void:
	story_intro_pending = false
	resume_game()
	save_run()

func pause_game() -> void:
	if complete or story_intro_pending or active_actor != null: return
	paused = true
	AdaptiveML.log_event("pause",{"level":level,"elapsed":elapsed})
	save_run()
	clear_overlay("PERJALANAN DIJEDA",Save.status)
	option("LANJUTKAN",resume_game)
	option("ULANG LEVEL",confirm_restart)
	option("SIMPAN & BERANDA",go_home)
func confirm_restart() -> void:
	clear_overlay("ULANG DARI AWAL?","Koin dan checkpoint level ini akan diulang.")
	option("YA, ULANG",func(): Save.start_level(level))
	option("BATAL",pause_game)
func resume_game() -> void:
	paused = false
	Input.emulate_mouse_from_touch = false
	overlay.hide()
	touches.clear()
	jump_held = Input.is_physical_key_pressed(KEY_SPACE)
func finish_level() -> void:
	if complete: return
	complete = true
	var stars := 1
	if coins >= ceili(total_coins/2.0): stars = 2
	if coins == total_coins and deaths <= 2: stars = 3
	AdaptiveML.log_event("level_complete",{"level":level,"stars":stars,"coins":coins,"elapsed":elapsed,"deaths":deaths,"samples":AdaptiveML.samples,"meteor_active":meteor_shower.active,"meteor_hits":meteor_shower.hits,"meteor_dodged":meteor_shower.dodged})
	Save.record_result(level,stars,coins,elapsed,deaths)
	if level == Save.LEVEL_COUNT:
		show_epilogue(0, stars)
	else:
		var chapter: Array = Story.CHAPTERS[level - 1]
		clear_overlay(chapter[0], chapter[2])
		option("LIHAT HASIL", show_results.bind(stars))

func show_epilogue(index: int, stars: int) -> void:
	clear_overlay("EPILOG — FAJAR PERTAMA", Story.EPILOGUE[index])
	if index + 1 < Story.EPILOGUE.size():
		option("LANJUT", show_epilogue.bind(index + 1, stars))
	else:
		option("LIHAT HASIL", show_results.bind(stars))

func show_results(stars: int) -> void:
	var summary := "Keping Surya %d/%d • Waktu %.1fs • Jatuh %d" % [coins,total_coins,elapsed,deaths]
	if meteor_shower.active:
		summary += "\nMeteor dihindari %d • Tersambar %d" % [meteor_shower.dodged,meteor_shower.hits]
	clear_overlay("CERITA TAMAT" if level == Save.LEVEL_COUNT else "LEVEL SELESAI  " + "*".repeat(stars),summary)
	if level < Save.LEVEL_COUNT: option("LEVEL BERIKUTNYA",func(): Save.start_level(level+1))
	option("MAIN LAGI",func(): Save.start_level(level))
	option("BERANDA",go_home)
func build_story_encounter() -> void:
	talk_button = Button.new()
	talk_button.position = Vector2(136, 219)
	talk_button.size = Vector2(208, 38)
	talk_button.focus_mode = Control.FOCUS_NONE
	talk_button.add_theme_font_size_override("font_size",14)
	talk_button.pressed.connect(use_story_action)
	$UI.add_child(talk_button)
	talk_button.hide()
	var block := 0 if level == 1 else (17 if level >= 11 else 4)
	var x := 108.0 if level == 1 else (110.0 if level >= 11 else 46.0)
	add_story_actor(Story.ENCOUNTERS[level - 1], block, x)

func add_story_actor(lines: Array, block: int, x: float, entry_offset: float = 0.0) -> void:
	var actor := StoryActor.new()
	actor.role = lines[0]
	actor.target_x = x
	actor.position = Vector2(x + entry_offset, 0)
	actor.set_meta("lines", lines)
	actor.z_index = 2
	$World.get_child(block).add_child(actor)
	actors.append(actor)

func nearest_actor() -> Node2D:
	var nearest: Node2D
	var distance := 42.0
	for actor in actors:
		if not is_instance_valid(actor): continue
		var current := player.position.distance_to(actor.global_position)
		if current < distance:
			distance = current
			nearest = actor
	return nearest

func update_actor_prompt() -> void:
	var nearest := nearest_actor()
	for actor in actors:
		actor.look_at_x = player.position.x
		actor.nearby = actor == nearest
	var ready_to_close := ending and farewells_heard.size() == Story.FAREWELLS.size()
	talk_button.visible = nearest != null or ready_to_close
	if ready_to_close:
		talk_button.text = "BACA EPILOG  [E]"
	elif nearest != null:
		talk_button.text = "BICARA · %s  [E]" % StoryActor.NAMES[nearest.role]

func use_story_action() -> void:
	if paused or complete: return
	if ending and farewells_heard.size() == Story.FAREWELLS.size():
		finish_level()
		return
	var nearest := nearest_actor()
	if nearest == null: return
	active_actor = nearest
	active_actor.speaking = true
	paused = true
	player.velocity.x = 0
	show_actor_dialogue()

func show_actor_dialogue() -> void:
	var lines: Array = active_actor.get_meta("lines")
	clear_overlay(StoryActor.NAMES[active_actor.role], lines[1], true)
	option(lines[2], show_actor_response.bind(2))
	if level != 11 or rescued_larasati:
		option(lines[4], show_actor_response.bind(4))
	option("PAMIT", close_actor_dialogue)

func show_actor_response(question: int) -> void:
	var lines: Array = active_actor.get_meta("lines")
	clear_overlay(StoryActor.NAMES[active_actor.role], lines[question + 1], true)
	if level == 11 and question == 2 and not rescued_larasati:
		rescued_larasati = true
		active_actor.target_x += 52.0
		$UI/Hint.text = "LARASATI SELAMAT • Lanjutkan ke gerbang bersama pelita."
		save_run()
	if ending and not farewells_heard.has(active_actor.role):
		farewells_heard.append(active_actor.role)
		save_run()
	option("TANYA LAGI", show_actor_dialogue)
	option("PAMIT", close_actor_dialogue)

func close_actor_dialogue() -> void:
	active_actor.speaking = false
	active_actor = null
	resume_game()
	update_actor_prompt()

func open_ending(restored: bool = false) -> void:
	ending = true
	for actor in actors: actor.queue_free()
	actors.clear()
	var positions := [74.0, 175.0, 277.0]
	for index in range(Story.FAREWELLS.size()):
		add_story_actor(Story.FAREWELLS[index], 17, positions[index], 0.0 if restored else 33.0)
	$UI/Hint.show()
	$UI/Hint.text = "PELATARAN FAJAR • Bicaralah dengan Larasati, Jatmika, dan Banyu."
	var dusk_tween := create_tween().set_parallel()
	for part in $Backdrop.get_children():
		if str(part.name).begins_with("Dusk"):
			dusk_tween.tween_property(part, "modulate", Color(0.64, 0.78, 1.36), 2.8)
	for index in range(16):
		var star := Polygon2D.new()
		star.polygon = PackedVector2Array([Vector2(0,-2), Vector2(1,0), Vector2(0,2), Vector2(-1,0)])
		star.color = Color("#ffe3a8")
		star.position = Vector2(18 + (index * 103) % 445, 17 + (index * 37) % 77)
		star.modulate.a = 0.0
		$Backdrop.add_child(star)
		var pulse := create_tween().set_loops()
		pulse.tween_property(star, "modulate:a", 0.85, 0.55 + (index % 5) * 0.13)
		pulse.tween_property(star, "modulate:a", 0.23, 0.70 + (index % 4) * 0.19)
	if restored:
		player.position = ($World.get_child(-1) as Node2D).position + Vector2(205,-1)
		$Player/Camera2D.reset_smoothing()
	else:
		clear_overlay(Story.CHAPTERS[level - 1][0], Story.CHAPTERS[level - 1][2], true)
		paused = true
		option("TEMUI PARA TOKOH", resume_game)
	save_run()

func save_run() -> void:
	if complete: return
	Save.data.run = {"level":level,"story_intro_pending":story_intro_pending,"story_rescued":rescued_larasati,"story_ending":ending,"story_farewells":farewells_heard,"checkpoint":checkpoint_index,"picked":picked,"time":elapsed,"deaths":deaths,"ml_layout":layout_array(),"ml_seen_right":ml_seen_right,"ml_adaptive":AdaptiveML.adaptive,"ml_session":AdaptiveML.session,"meteor_hits":meteor_shower.hits,"meteor_dodged":meteor_shower.dodged}
	Save.save_profile()
func restore_run() -> void:
	var run: Dictionary = Save.data.run
	if int(run.get("level",0)) != level: return
	story_intro_pending = bool(run.get("story_intro_pending", false))
	rescued_larasati = bool(run.get("story_rescued", false))
	restore_layout(run.get("ml_layout",[]))
	ml_seen_right = float(run.get("ml_seen_right",480.0))
	checkpoint_index = clampi(int(run.get("checkpoint",0)),0,checkpoint_points.size()-1)
	checkpoint = checkpoint_points[checkpoint_index]
	ml_last_floor = [0,4,11][checkpoint_index]
	player.position = checkpoint
	picked = run.get("picked",[])
	elapsed = float(run.get("time",0))
	deaths = int(run.get("deaths",0))
	meteor_shower.hits = int(run.get("meteor_hits",0))
	meteor_shower.dodged = int(run.get("meteor_dodged",0))
	for coin in $Coins.get_children():
		if picked.has(str(coin.name)):
			$Coins.remove_child(coin)
			coin.queue_free()
	coins = total_coins-$Coins.get_child_count()
	if level == Save.LEVEL_COUNT and bool(run.get("story_ending", false)):
		farewells_heard = run.get("story_farewells", [])
		open_ending(true)
	$Player/Camera2D.reset_smoothing()
func go_home() -> void:
	cancel_attempt("exit_to_home")
	AdaptiveML.log_event("exit_to_home",{"level":level,"elapsed":elapsed,"deaths":deaths})
	save_run()
	get_tree().change_scene_to_file("res://scenes/home.tscn")
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready():
		save_run()
		if not complete: pause_game()

func setup_ml() -> void:
	AdaptiveML.recording = bool(Save.data.record_research)
	var run: Dictionary = Save.data.run
	var resuming := Save.continuing and int(run.get("level",0)) == level
	var mode := bool(run.get("ml_adaptive",Save.data.adaptive_mode)) if resuming else bool(Save.data.adaptive_mode)
	AdaptiveML.begin_session(level,mode,str(run.get("ml_session","")) if resuming else "")
	ml_indicator = Label.new()
	ml_indicator.position = Vector2(12,48)
	ml_indicator.add_theme_font_size_override("font_size",10)
	ml_indicator.add_theme_color_override("font_color",Color("c0e6c6"))
	ml_indicator.add_theme_color_override("font_shadow_color",Color("172235"))
	ml_indicator.add_theme_constant_override("shadow_offset_y",1)
	ml_indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$UI.add_child(ml_indicator)
	ml_ready = true
	update_ml_indicator()
func update_ml_indicator() -> void:
	if ml_indicator == null: return
	var state := "KALIBRASI %d/8" % AdaptiveML.samples if AdaptiveML.samples < 8 else "BELAJAR • %d percobaan" % AdaptiveML.samples
	ml_indicator.text = ("ADAPTIF | " if AdaptiveML.adaptive else "TETAP | ")+state
func floor_index() -> int:
	if not player.is_on_floor(): return -1
	var blocks := $World.get_children()
	for index in range(blocks.size()):
		var block: Node2D = blocks[index]
		var size: Vector2 = block.get_meta("size")
		if absf(player.position.y-block.position.y)<5 and player.position.x>=block.position.x-7 and player.position.x<=block.position.x+size.x+7:
			return index
	return -1
func ml_step() -> void:
	var right: float = $Player/Camera2D.get_screen_center_position().x+get_viewport_rect().size.x/2.0
	ml_seen_right = maxf(ml_seen_right,maxf(right,player.position.x+300.0))
	var floor_id := floor_index()
	if floor_id >= 0:
		if not ml_attempt.is_empty():
			if floor_id >= int(ml_attempt.target): resolve_attempt(true,"landed")
			else: cancel_attempt("same_or_previous_platform")
		ml_last_floor = floor_id
	elif ml_attempt.is_empty() and player.velocity.x>1.0 and ml_last_floor<17:
		begin_attempt(ml_last_floor)
	if not ml_attempt.is_empty(): ml_attempt.jumps = maxi(int(ml_attempt.jumps),jumps)
func begin_attempt(source: int) -> void:
	var blocks := $World.get_children()
	if source<0 or source>=blocks.size()-1: return
	var from: Node2D = blocks[source]
	var to: Node2D = blocks[source+1]
	var from_size: Vector2 = from.get_meta("size")
	var to_size: Vector2 = to.get_meta("size")
	var gap := to.position.x-from.position.x-from_size.x
	var rise := from.position.y-to.position.y
	var x := AdaptiveML.features(gap,rise,to_size.x)
	ml_attempt = {"attempt_id":AdaptiveML.session+"-A"+str(Time.get_ticks_usec()),"level":level,"source":source,"target":source+1,"gap":gap,"rise":rise,"width":to_size.x,"features":x,"prediction_at_start":AdaptiveML.predict(x),"start":elapsed,"jumps":jumps,"recent_before":AdaptiveML.recent,"n_before":AdaptiveML.samples}
	AdaptiveML.log_event("attempt_start",ml_attempt)
func resolve_attempt(success: bool, reason: String) -> void:
	if ml_attempt.is_empty(): return
	var info := ml_attempt.duplicate(true)
	ml_attempt.clear()
	info.duration = maxf(0,elapsed-float(info.start))
	info.reason = reason
	var x: Array = info.features
	AdaptiveML.observe(x,success,info)
	adapt_unseen(int(info.target))
	update_ml_indicator()
	save_run()
func cancel_attempt(reason: String) -> void:
	if ml_attempt.is_empty(): return
	var info := ml_attempt.duplicate(true)
	info.reason = reason
	info.duration = maxf(0,elapsed-float(info.start))
	AdaptiveML.log_event("attempt_censored",info)
	ml_attempt.clear()
func adapt_unseen(protected_index: int) -> void:
	if not AdaptiveML.adaptive or AdaptiveML.samples<AdaptiveML.WARMUP: return
	var blocks := $World.get_children()
	var changed := 0
	for index in range(maxi(protected_index+1,1),blocks.size()):
		var from: Node2D = blocks[index-1]
		var to: Node2D = blocks[index]
		# Protect the entire preceding platform as well, keeping visible gaps untouched.
		if from.position.x<=ml_seen_right+96: continue
		var from_size: Vector2 = from.get_meta("size")
		var to_size: Vector2 = to.get_meta("size")
		var current := to.position.x-from.position.x-from_size.x
		var choice: Dictionary = AdaptiveML.choose_gap(current,from.position.y-to.position.y,to_size.x)
		var delta := float(choice.gap)-current
		if absf(delta)<0.01: continue
		for moved in range(index,blocks.size()):
			move_block(moved,blocks[moved].position+Vector2(delta,0))
		changed += 1
		AdaptiveML.log_event("adaptation",{"level":level,"target_platform":index,"gap_before":current,"gap_after":choice.gap,"p_after":choice.prediction,"target_success":AdaptiveML.TARGET,"samples":AdaptiveML.samples,"seen_right":ml_seen_right})
	refresh_world_end()
	if changed>0:
		ml_last_message = "Rintangan jauh disesuaikan dengan permainanmu"
		if bool(Save.data.show_hints): $UI/Hint.text = ml_last_message
func move_block(index: int, new_position: Vector2) -> void:
	var block: Node2D = $World.get_child(index)
	var offset := new_position-block.position
	block.position = new_position
	for detail in $Details.get_children():
		if str(detail.name).ends_with("Block"+str(index)): detail.position += offset
	if index>0:
		var coin := $Coins.get_node_or_null("Coin"+str(index-1))
		if coin != null: coin.position += offset
func refresh_world_end() -> void:
	var blocks := $World.get_children()
	checkpoint_points[1] = blocks[4].position+Vector2(float(blocks[4].get_meta("size").x)/2,0)
	checkpoint_points[2] = blocks[11].position+Vector2(float(blocks[11].get_meta("size").x)/2,0)
	checkpoint = checkpoint_points[checkpoint_index]
	var last: Node2D = blocks[-1]
	var width := float(last.get_meta("size").x)
	$Castle.position = last.position+Vector2(width-200,0)
	finish_x = last.position.x+width-145
	$Player/Camera2D.limit_right = int(last.position.x+width+30)
func layout_array() -> Array:
	var result: Array = []
	for block in $World.get_children(): result.append([block.position.x,block.position.y])
	return result
func restore_layout(layout: Array) -> void:
	if layout.size()!=$World.get_child_count(): return
	# Validate the whole layout before changing any node.
	for index in range(layout.size()):
		var point = layout[index]
		if not point is Array or point.size()!=2: return
		if not (point[0] is float or point[0] is int) or not (point[1] is float or point[1] is int): return
		if not is_finite(float(point[0])) or not is_finite(float(point[1])): return
		if float(point[1])<125 or float(point[1])>225: return
		if index>0:
			var size: Vector2 = $World.get_child(index-1).get_meta("size")
			var gap := float(point[0])-float(layout[index-1][0])-size.x
			if gap<30 or gap>72: return
	for index in range(layout.size()): move_block(index,Vector2(float(layout[index][0]),float(layout[index][1])))
	refresh_world_end()
func log_layout(kind: String) -> void:
	AdaptiveML.log_event(kind,{"level":level,"positions":layout_array(),"checkpoint":checkpoint_index})
