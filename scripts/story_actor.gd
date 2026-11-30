extends Node2D

const INK := Color("#252236")
const GOLD := Color("#ffd581")
const SKIN := Color("#e9b58e")
const NAMES := ["Aki Sura", "Putri Larasati", "Jatmika", "Banyu", "Nyi Ratri", "Bayang Surya"]
const TUNICS := ["#668b76", "#a24d73", "#506d9a", "#e29454", "#567f8b", "#52446e"]

var role := 0
var target_x := 0.0
var look_at_x := 0.0
var speaking := false
var nearby := false
var age := 0.0
var walking := false
var facing := -1.0

func _process(delta: float) -> void:
	age += delta
	walking = absf(position.x - target_x) > 0.5
	if walking:
		facing = signf(target_x - position.x)
		position.x = move_toward(position.x, target_x, 55.0 * delta)
	elif absf(look_at_x - global_position.x) > 3.0:
		facing = signf(look_at_x - global_position.x)
	queue_redraw()

func _draw() -> void:
	var bob := roundf(sin(age * (17.0 if walking else 3.0)))
	var stride := roundf(sin(age * 17.0) * 3.0) if walking else 0.0
	var child := role == 3
	var tunic := Color(TUNICS[role])
	var skin := Color("#9a8aae") if role == 5 else SKIN
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.25, 0.18))
	draw_circle(Vector2.ZERO, 10.0, Color(0.05, 0.04, 0.11, 0.55))
	draw_set_transform(Vector2(0, -1 if child else -2), 0.0, Vector2(facing, 0.8 if child else 1.0))
	draw_rect(Rect2(-7, -7 + stride, 6, 7), INK)
	draw_rect(Rect2(2, -7 - stride, 6, 7), INK)
	draw_set_transform(Vector2(0, bob - (1 if child else 2)), 0.0, Vector2(facing, 0.8 if child else 1.0))
	if role == 1 or role == 4:
		draw_colored_polygon(PackedVector2Array([Vector2(-9,-32),Vector2(3,-32),Vector2(8,-12),Vector2(-12,-9)]), INK)
	if role == 1:
		draw_colored_polygon(PackedVector2Array([Vector2(-8,-21),Vector2(8,-21),Vector2(13,-3),Vector2(-12,-3)]), tunic)
		draw_line(Vector2(-10,-6),Vector2(11,-6),GOLD,2)
		draw_line(Vector2(-4,-19),Vector2(6,-7),Color("#f09d9c"),3)
	else:
		draw_rect(Rect2(-8,-21,16,16),tunic)
		draw_rect(Rect2(-8,-9,16,3),GOLD.darkened(0.28))
	draw_rect(Rect2(-6,-32,12,12),skin)
	draw_rect(Rect2(-8,-34,16,5),INK)
	draw_rect(Rect2(-8,-31,4,7),INK)
	draw_rect(Rect2(3,-27,3,1 if fmod(age,4.0) < 0.14 else 2),INK)
	if speaking:
		draw_rect(Rect2(4,-23,3,1 + int(sin(age * 21.0) > 0.0)),INK)
	if role == 1:
		draw_colored_polygon(PackedVector2Array([Vector2(-8,-34),Vector2(-8,-39),Vector2(-4,-36),Vector2(0,-41),Vector2(4,-36),Vector2(8,-39),Vector2(8,-34)]),GOLD)
		draw_rect(Rect2(-1,-37,2,2),Color("#c45472"))
	elif role == 0:
		draw_rect(Rect2(-4,-23,9,4),Color("#e8ddd2"))
		draw_rect(Rect2(12,-23,2,23),Color("#bc865c"))
	elif role == 2 or role == 4:
		draw_rect(Rect2(-9,-31,18,3),tunic.lightened(0.45))
	elif role == 3:
		draw_rect(Rect2(-9,-34,18,4),Color("#cf6e49"))
	var arm := roundf(sin(age * (10.0 if speaking else 17.0)) * (3.0 if walking or speaking else 0.0))
	draw_line(Vector2(7,-19),Vector2(11,-11 + arm),tunic.lightened(0.18),4)
	draw_rect(Rect2(10,-12 + arm,4,4),skin)
	if role == 0 or role == 1 or role == 4:
		var light := 0.22 + sin(age * 7.0) * 0.06
		draw_circle(Vector2(15,-9 + arm),8,Color(1,0.66,0.27,light))
		draw_rect(Rect2(12,-13 + arm,6,8),INK)
		draw_rect(Rect2(13,-12 + arm,4,5),GOLD)
	if nearby:
		draw_set_transform(Vector2(0,-48 + sin(age * 5.0) * 2.0))
		draw_colored_polygon(PackedVector2Array([Vector2(-4,-2),Vector2(4,-2),Vector2(0,3)]),GOLD)
