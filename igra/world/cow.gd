class_name Cow
extends Thing
## Plisana kravica vezana za balon. Kad joj Jovana pridje, vetar je odnese zadatom putanjom.
## Ko je stigne pre kraja, uhvati je. Ako odleti, posle malo se vrati na pocetak.

signal caught
signal took_off
signal lost
signal returned

const PIC := preload("res://assets/day08/cow.png")
const BALLOON := preload("res://assets/day08/balloon.png")

var path: Array[Vector2] = []
var speed := 142.0
var state := "tied"             # tied, fly, away, back, done
var _leg := 0
var _time := 0.0
var _wait := 0.0
var _burst := 0.0               # prvi nalet vetra je odnese brzo, pa uspori


func _init(points: Array[Vector2]) -> void:
	path = points
	position = path[0]
	always = true
	z_index = 29


func tick(delta: float) -> void:
	_time += delta
	queue_redraw()
	var p := level.player
	match state:
		"tied":
			if p.control and p.position.distance_to(path[0] + Vector2(0, 40)) < 92.0:
				state = "fly"
				_leg = 1
				_burst = 1.0
				Sound.play("moo", 0.8)
				Sound.play("gust", 0.6)
				took_off.emit()
		"fly":
			_burst = maxf(_burst - delta * 0.7, 0.0)
			var go := (speed + 260.0 * _burst) * delta
			while go > 0.0 and _leg < path.size():
				var d := position.distance_to(path[_leg])
				if d <= go:
					position = path[_leg]
					go -= d
					_leg += 1
				else:
					position = position.move_toward(path[_leg], go)
					go = 0.0
			if _leg >= path.size():
				state = "away"
				_wait = 2.2
				Sound.play("moo", 0.3)
				lost.emit()
		"away":
			_wait -= delta
			position.y -= 90.0 * delta
			if _wait <= 0.0:
				state = "back"
				position = path[0] + Vector2(0, -260)
		"back":                                     # vetar je vrati odozgo
			position.y = minf(position.y + 120.0 * delta, path[0].y)
			if position.y >= path[0].y and p.position.distance_to(path[0]) > 150.0:
				state = "tied"
				returned.emit()


func touch(p: Jovana) -> void:
	if state == "fly" and Rect2(position + Vector2(-22, -52), Vector2(44, 76)).intersects(p.rect()):
		state = "done"
		gone = true
		Sound.play("moo")
		caught.emit()


func _draw() -> void:
	var sway := roundf(sin(_time * 2.2) * 3.0)
	var b := Vector2(-17 + sway, -66 + roundf(sin(_time * 1.5) * 2.0))
	draw_line(b + Vector2(17, 40), Vector2(0, -14), Color("fdeab0"), 1.0)
	draw_texture(BALLOON, b)
	draw_texture(PIC, Vector2(-19, -20))
	if state == "tied":                             # konac do kreveta
		draw_line(Vector2(-6, 18), Vector2(-22, 62), Color("fdeab0"), 1.0)
