extends CharacterBody2D
const SPEED := 190.0
var facing := Vector2.DOWN
var attack_time := 0.0
var invincible := 0.0
var walk_time := 0.0
@onready var game = get_tree().get_first_node_in_group("game")
@onready var visual: Node2D = $Visual
@onready var sword: Node2D = $Sword

func _physics_process(delta: float) -> void:
	if game == null or game.paused or game.won:
		return
	attack_time = maxf(0, attack_time - delta)
	invincible = maxf(0, invincible - delta)
	var direction: Vector2 = game.touch_direction()
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): direction.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): direction.x += 1
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): direction.y -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN): direction.y += 1
	direction = direction.limit_length()
	if direction.length() > 0.1:
		facing = direction.normalized()
	velocity = direction * SPEED
	move_and_slide()
	position = position.clamp(Vector2(45, 45), Vector2(2835, 1875))
	walk_time += delta * direction.length() * 12.0
	visual.position.y = sin(walk_time) * 2.0
	visual.modulate.a = 0.4 if invincible > 0 and fmod(invincible, 0.18) > 0.09 else 1.0
	sword.visible = attack_time > 0.23
	sword.rotation = facing.angle() - PI / 2.0
	if Input.is_physical_key_pressed(KEY_SPACE): attack()

func attack() -> void:
	if game.paused or game.won or attack_time > 0:
		return
	attack_time = 0.48
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.hp <= 0: continue
		var offset: Vector2 = enemy.global_position - global_position
		if offset.length() < 110.0 and (offset.length() < 28.0 or facing.dot(offset.normalized()) > 0.1):
			enemy.take_hit(2 if game.upgraded else 1, facing)

func hurt(amount: int, from_position: Vector2) -> void:
	if invincible > 0 or game.won: return
	invincible = 1.2
	game.health -= amount
	velocity = (global_position - from_position).normalized() * 260.0
	move_and_slide()
	game.update_hud()
	if game.health <= 0: game.respawn()
