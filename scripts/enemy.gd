extends CharacterBody2D
@export var boss := false
var hp := 3
var home := Vector2.ZERO
var cooldown := 0.0
var stun := 0.0
var step := 0.0
@onready var game = get_tree().get_first_node_in_group("game")
@onready var visual: Node2D = $Visual
@onready var health_bar: Polygon2D = $HealthBar

func _ready() -> void:
	home = position
	hp = 14 if boss else 3

func _physics_process(delta: float) -> void:
	if game == null or game.paused or game.won or hp <= 0: return
	cooldown = maxf(0, cooldown - delta)
	stun = maxf(0, stun - delta)
	step += delta
	visual.modulate = Color(1.0, 0.5, 0.5) if stun > 0 else Color.WHITE
	if stun > 0:
		velocity = velocity.move_toward(Vector2.ZERO, 700 * delta)
	else:
		var offset: Vector2 = game.player.position - position
		var chasing: bool = offset.length() < (390.0 if boss else 280.0)
		var target: Vector2 = game.player.position if chasing else home + Vector2(sin(step), cos(step * 0.7)) * 42.0
		velocity = (target - position).normalized() * (95.0 if boss else 76.0)
		if chasing and offset.length() < (51.0 if boss else 36.0) and cooldown <= 0:
			game.player.hurt(2 if boss else 1, position)
			cooldown = 1.0
	move_and_slide()
	visual.position.y = sin(step * 6.0) * 2.5
	health_bar.scale.x = float(hp) / (14.0 if boss else 3.0)

func take_hit(damage: int, push: Vector2) -> void:
	if hp <= 0: return
	hp -= damage
	stun = 0.2
	velocity = push * 230.0
	if hp <= 0:
		remove_from_group("enemies")
		game.enemy_defeated(name, boss)
		queue_free()
