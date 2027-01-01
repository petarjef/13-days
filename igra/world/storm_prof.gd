class_name StormProf
extends Thing
## Profesor kao olujni oblak. Na pocetku samo duva, a na kraju je juri s leva: ko mu dodje pod lice, gotov je.

const PIC := preload("res://assets/day08/prof.png")
const CLOUD := preload("res://assets/day08/bolt_cloud.png")

var state := "hide"             # hide, talk, blow, leave, chase, stop, leak
var speed := 176.0
var gap := 400.0                # najdalje koliko sme da zaostane za njom
var edge := 0.0                 # dokle je oluja stigla
var size := 1.0
var _time := 0.0
var _rumble := 0.0
var _hit := 0.0


func _init() -> void:
	always = true
	z_index = 29


func show_at(at: Vector2) -> void:
	position = at
	state = "talk"


func start(x: float) -> void:
	state = "chase"
	edge = x
	position = Vector2(x - 100.0, level.player.position.y - 40.0)


func tick(delta: float) -> void:
	_time += delta
	queue_redraw()
	var p := level.player
	match state:
		"leave":
			position += Vector2(260, -170) * delta
			size = maxf(size - delta * 0.3, 0.3)
			if position.y < level.view.position.y - 260.0:
				state = "hide"
		"chase":
			edge = maxf(edge + speed * delta, p.position.x - gap)
			position.x = edge - 84.0
			position.y = lerpf(position.y, p.position.y - 30.0, 1.0 - exp(-2.2 * delta))
			_rumble -= delta
			if _rumble <= 0.0:
				_rumble = 1.5
				var near := clampf(1.0 - (p.position.x - edge) / 420.0, 0.1, 0.8)
				Sound.play("thunder", near)
				level.shake(1.0 + near * 2.0, 0.25)
				_hit = 0.3
			_hit -= delta
		"leak":
			if Engine.get_physics_frames() % 2 == 0:
				level.fx.burst(position + Vector2(randf_range(-80, 80), 70), 2, Color("9fc4ea"), 20.0, 520.0, 3, 1.1)


func touch(p: Jovana) -> void:
	if state == "chase" and p.position.x < edge - 6.0:
		level.lose()


func _draw() -> void:
	if state == "hide":
		return
	if state in ["chase", "stop", "leak"]:          # zid od oblaka iza njega
		var v := level.view
		var x := edge - 150.0 - position.x
		var from := v.position.x - 140.0 - position.x
		if x > from:
			draw_rect(Rect2(from, v.position.y - position.y, x - from, v.size.y), Color("353257"))
		for i in 9:
			var y := fposmod(i * 52.0 + _time * 14.0, 468.0) + v.position.y - position.y - 50.0
			strip(CLOUD, 128, 1 if _hit > 0.0 and i % 3 == int(_time * 9.0) % 3 else 0, Vector2(roundf(x - 76.0 + sin(_time * 2.0 + i * 1.7) * 10.0), roundf(y)))
	var f := 1 if state == "blow" or state == "chase" and fmod(_time, 2.4) > 1.5 else 2 if state == "leak" else 0
	draw_set_transform(Vector2(0, roundf(sin(_time * 3.0) * 4.0)), 0.0, Vector2(size, size))
	strip(PIC, 232, f, Vector2(-116, -100))
	draw_set_transform(Vector2.ZERO)
