class_name Fx
extends Node2D
## Cestice: prasina, iskre, dim, mastilo. Kvadratici, kao u meniju.

var _bits: Array[Dictionary] = []


func _init() -> void:
	z_index = 45


func tick(delta: float) -> void:
	if _bits.is_empty():
		return
	for b in _bits:
		b.life -= delta
		b.vel.y += b.g * delta
		b.pos += b.vel * delta
	_bits = _bits.filter(func(b: Dictionary) -> bool: return b.life > 0.0)
	queue_redraw()


func burst(at: Vector2, count: int, color: Color, speed := 60.0, g := 160.0, size := 2, life := 0.5) -> void:
	for i in count:
		var a := randf_range(-PI, 0.0)
		_bits.append({"pos": at + Vector2(randf_range(-4, 4), randf_range(-3, 1)), "vel": Vector2.from_angle(a) * speed * randf_range(0.4, 1.0),
			"life": life * randf_range(0.6, 1.2), "color": color, "g": g, "size": size})


## Prasina sa obe strane stopala.
func dust(at: Vector2, count := 6) -> void:
	for i in count:
		var s := 1.0 if i % 2 else -1.0
		_bits.append({"pos": at + Vector2(s * randf_range(2, 8), -1), "vel": Vector2(s * randf_range(14, 46), randf_range(-26, -6)),
			"life": randf_range(0.18, 0.36), "color": Color("e6dfd2"), "g": 40.0, "size": 2})


func smoke(at: Vector2, color := Color("6b6675")) -> void:
	_bits.append({"pos": at + Vector2(randf_range(-5, 5), 0), "vel": Vector2(randf_range(-9, 9), randf_range(-46, -26)),
		"life": randf_range(0.6, 1.2), "color": color, "g": -12.0, "size": randi_range(3, 6)})


func _draw() -> void:
	for b in _bits:
		var s: int = b.size if b.life > 0.18 else maxi(b.size - 1, 1)
		draw_rect(Rect2((b.pos as Vector2).round() - Vector2(s / 2, s / 2), Vector2(s, s)), b.color)
