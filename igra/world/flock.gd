class_name Flock
extends Thing
## Celo jato odjednom: skupi se oko nje, vrti se i uzme sve novcice, pa se razbezi kad Petar udari veslom po vodi.

const N := 26

var state := "come"             # come, spin, run
var _birds: Array[Dictionary] = []
var _time := 0.0


func _init(at: Vector2) -> void:
	position = at
	always = true
	z_index = 34
	for i in N:
		var a := i * TAU / N
		_birds.append({"at": Vector2(cos(a), -absf(sin(a)) - 0.2) * randf_range(380, 520), "a": a, "r": Vector2(randf_range(48, 104), randf_range(24, 58)), "v": Vector2.ZERO, "k": randf()})


func scatter() -> void:
	state = "run"
	for b in _birds:
		b.v = Vector2(randf_range(-1, 1), randf_range(-1.0, -0.35)).normalized() * randf_range(280, 460)
	get_tree().create_timer(2.4, false).timeout.connect(func() -> void: gone = true)


func tick(delta: float) -> void:
	_time += delta
	if state != "run":
		position = level.player.position + Vector2(0, -44)
	for b in _birds:
		if state == "run":
			b.at += b.v * delta
		else:
			b.a += delta * (3.6 + b.k)
			var to: Vector2 = Vector2(cos(b.a), sin(b.a)) * b.r
			b.at = (b.at as Vector2).lerp(to, 1.0 - exp(-2.6 * delta))
	queue_redraw()


func _draw() -> void:
	for b in _birds:
		var left: bool = b.v.x < 0.0 if state == "run" else sin(b.a) > 0.0
		strip(Pigeon.PIC, 44, [4, 5, 6, 5][int(_time * 16.0 + b.k * 4.0) % 4], (b.at as Vector2).round() - Vector2(22, 18), left)
