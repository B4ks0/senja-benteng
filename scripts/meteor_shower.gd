extends Node2D
## Tantangan Hujan Meteor.
## Mulai level 3, batu langit jatuh ke platform di depan pemain antara
## Gardu Singgah pertama (blok 4) dan pelataran terakhir (blok 17).
## Setiap meteor didahului tanda merah di tanah, jadi pemain selalu sempat menghindar.
## Semua gerak dihitung di step(), sehingga meteor ikut berhenti saat permainan dijeda.

const FIRST_LEVEL := 3
const ZONE_START := 4
const ZONE_END := 16
const HIT_RADIUS := 16.0
const FLIGHT_HIT_RADIUS := 15.0
const GRACE_AFTER_HIT := 2.2

var game: Node2D
var level := 1
var active := false
var interval := 2.6
var warn_time := 1.0
var twin_chance := 0.0
var cooldown := 2.0
var meteors: Array[Dictionary] = []
var bursts: Array[Dictionary] = []
var dodged := 0
var hits := 0
var in_zone := false
var announced := false
var shake := 0.0
var rng := RandomNumberGenerator.new()

func setup(owner_game: Node2D, number: int, enabled: bool) -> void:
	game = owner_game
	level = number
	active = enabled and level >= FIRST_LEVEL
	var t := clampf(float(level - FIRST_LEVEL) / float(12 - FIRST_LEVEL), 0.0, 1.0)
	interval = lerpf(2.6, 1.3, t)
	warn_time = lerpf(1.05, 0.72, t)
	twin_chance = 0.0 if level < 7 else lerpf(0.2, 0.45, t)
	z_index = 3
	rng.randomize()

func step(delta: float) -> void:
	update_bursts(delta)
	update_shake(delta)
	if not active: return
	var player: CharacterBody2D = game.player
	var blocks: Array = game.get_node("World").get_children()
	var zone_left: float = (blocks[ZONE_START] as Node2D).position.x
	var last: Node2D = blocks[ZONE_END]
	var zone_right: float = last.position.x + float(last.get_meta("size").x)
	in_zone = player.position.x >= zone_left and player.position.x <= zone_right
	if in_zone and not announced:
		announced = true
		game.meteor_zone_entered()
	update_meteors(delta, player)
	if not in_zone: return
	cooldown -= delta
	if cooldown <= 0.0:
		cooldown = interval * rng.randf_range(0.8, 1.2)
		var first_x := spawn_near(player, 0.0)
		if not is_nan(first_x) and rng.randf() < twin_chance:
			# Meteor kembar: memaksa pemain memilih maju atau mundur.
			spawn_at(first_x + (52.0 if rng.randf() < 0.5 else -52.0), 0.18)

func spawn_near(player: CharacterBody2D, delay: float) -> float:
	var lead := player.velocity.x * warn_time * rng.randf_range(0.55, 1.0)
	for _attempt in range(4):
		var x := player.position.x + lead + rng.randf_range(-38.0, 38.0)
		if spawn_at(x, delay): return x
	return NAN

func spawn_at(target_x: float, delay: float) -> bool:
	var blocks: Array = game.get_node("World").get_children()
	for index in range(ZONE_START, ZONE_END + 1):
		var block: Node2D = blocks[index]
		var width := float(block.get_meta("size").x)
		if target_x < block.position.x - 4.0 or target_x > block.position.x + width + 4.0: continue
		var impact := Vector2(clampf(target_x, block.position.x + 8.0, block.position.x + width - 8.0), block.position.y)
		for other in meteors:
			if absf(other.impact.x - impact.x) < 22.0: return false
		launch(impact, delay)
		return true
	return false

func launch(impact: Vector2, delay: float) -> void:
	var start := impact + Vector2(rng.randf_range(80.0, 150.0), -270.0)
	var marker := Node2D.new()
	marker.position = impact
	var glow := Polygon2D.new()
	glow.polygon = ellipse(17.0, 4.0, 14)
	glow.color = Color("#ff5a3c")
	marker.add_child(glow)
	var ring := Polygon2D.new()
	ring.polygon = ellipse(9.0, 2.0, 12)
	ring.color = Color("#ffd27a")
	marker.add_child(ring)
	var mark := Label.new()
	mark.text = "!"
	mark.position = Vector2(-4, -27)
	mark.add_theme_font_size_override("font_size", 15)
	mark.add_theme_color_override("font_color", Color("#ff6a3d"))
	mark.add_theme_color_override("font_shadow_color", Color("#1b1420"))
	mark.add_theme_constant_override("shadow_offset_y", 1)
	marker.add_child(mark)
	add_child(marker)
	var rock := Node2D.new()
	rock.position = start
	var trail := Line2D.new()
	var dir := (impact - start).normalized()
	trail.points = PackedVector2Array([Vector2.ZERO, -dir * 38.0])
	trail.width = 9.0
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([Color(1.0, 0.62, 0.25, 0.95), Color(1.0, 0.3, 0.2, 0.0)])
	trail.gradient = gradient
	trail.begin_cap_mode = Line2D.LINE_CAP_ROUND
	rock.add_child(trail)
	var halo := Polygon2D.new()
	halo.polygon = ellipse(10.0, 10.0, 12)
	halo.color = Color(1.0, 0.55, 0.2, 0.35)
	rock.add_child(halo)
	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([Vector2(-6,-3), Vector2(-2,-7), Vector2(4,-6), Vector2(7,-1), Vector2(5,5), Vector2(-1,7), Vector2(-6,4)])
	core.color = Color("#6b3b2a")
	rock.add_child(core)
	var hot := Polygon2D.new()
	hot.polygon = PackedVector2Array([Vector2(-2,-3), Vector2(3,-3), Vector2(4,1), Vector2(0,3), Vector2(-3,1)])
	hot.color = Color("#ffb347")
	rock.add_child(hot)
	rock.visible = false
	add_child(rock)
	meteors.append({"marker": marker, "rock": rock, "start": start, "impact": impact, "age": -delay, "spin": rng.randf_range(-9.0, 9.0)})

func update_meteors(delta: float, player: CharacterBody2D) -> void:
	var body_center := player.position + Vector2(0, -12)
	for meteor in meteors.duplicate():
		meteor.age += delta
		var marker: Node2D = meteor.marker
		var rock: Node2D = meteor.rock
		var p := clampf(meteor.age / warn_time, 0.0, 1.0)
		marker.visible = meteor.age >= 0.0
		marker.modulate.a = 0.45 + 0.55 * absf(sin(meteor.age * (9.0 + p * 14.0)))
		marker.scale = Vector2.ONE * (0.6 + 0.5 * p)
		rock.visible = meteor.age >= 0.0
		rock.position = meteor.start.lerp(meteor.impact, pow(p, 1.6))
		rock.get_child(2).rotation += meteor.spin * delta
		if p > 0.45 and rock.position.distance_to(body_center) < FLIGHT_HIT_RADIUS:
			finish(meteor, true)
			game.meteor_hit()
			return
		if p >= 1.0:
			var standing_close: bool = absf(player.position.x - meteor.impact.x) < HIT_RADIUS and player.position.y > meteor.impact.y - 26.0 and player.position.y < meteor.impact.y + 8.0
			finish(meteor, standing_close)
			if standing_close:
				game.meteor_hit()
				return
			dodged += 1

func finish(meteor: Dictionary, hit: bool) -> void:
	meteors.erase(meteor)
	(meteor.marker as Node2D).queue_free()
	(meteor.rock as Node2D).queue_free()
	explode(meteor.impact if not hit else (meteor.rock as Node2D).position)
	shake = maxf(shake, 0.32 if hit else 0.2)

func explode(at: Vector2) -> void:
	var ring := Polygon2D.new()
	ring.polygon = ellipse(16.0, 9.0, 16)
	ring.color = Color(1.0, 0.72, 0.35, 0.9)
	ring.position = at
	add_child(ring)
	bursts.append({"node": ring, "kind": "ring", "age": 0.0, "life": 0.36})
	var scorch := Polygon2D.new()
	scorch.polygon = ellipse(13.0, 2.5, 12)
	scorch.color = Color(0.12, 0.07, 0.08, 0.6)
	scorch.position = at + Vector2(0, 1)
	add_child(scorch)
	bursts.append({"node": scorch, "kind": "fade", "age": 0.0, "life": 2.2})
	for index in range(7):
		var chip := Polygon2D.new()
		var size := rng.randf_range(1.5, 3.0)
		chip.polygon = PackedVector2Array([Vector2(-size,-size), Vector2(size,-size), Vector2(size,size), Vector2(-size,size)])
		chip.color = Color("#ffb347") if index % 2 == 0 else Color("#7a4a35")
		chip.position = at + Vector2(0, -2)
		add_child(chip)
		bursts.append({"node": chip, "kind": "chip", "age": 0.0, "life": rng.randf_range(0.45, 0.7), "velocity": Vector2(rng.randf_range(-95.0, 95.0), rng.randf_range(-170.0, -70.0))})

func update_bursts(delta: float) -> void:
	for burst in bursts.duplicate():
		burst.age += delta
		var node: Node2D = burst.node
		var k: float = burst.age / burst.life
		if k >= 1.0:
			bursts.erase(burst)
			node.queue_free()
			continue
		match burst.kind:
			"ring":
				node.scale = Vector2.ONE * lerpf(0.3, 1.8, k)
				node.modulate.a = 1.0 - k
			"fade":
				node.modulate.a = 1.0 - k * k
			"chip":
				var velocity: Vector2 = burst.velocity
				velocity.y += 520.0 * delta
				burst.velocity = velocity
				node.position += velocity * delta
				node.modulate.a = 1.0 - k

func update_shake(delta: float) -> void:
	var camera: Camera2D = game.get_node("Player/Camera2D")
	if shake <= 0.0:
		camera.offset = Vector2.ZERO
		return
	shake = maxf(0.0, shake - delta)
	camera.offset = Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * shake * 9.0

## Bersihkan semua meteor yang sedang jatuh (dipakai saat pemain kembali ke checkpoint).
func clear_all(grace: float = GRACE_AFTER_HIT) -> void:
	for meteor in meteors:
		(meteor.marker as Node2D).queue_free()
		(meteor.rock as Node2D).queue_free()
	meteors.clear()
	cooldown = maxf(cooldown, grace)

func ellipse(rx: float, ry: float, points: int) -> PackedVector2Array:
	var result := PackedVector2Array()
	for index in range(points):
		var angle := TAU * index / points
		result.append(Vector2(cos(angle) * rx, sin(angle) * ry))
	return result
