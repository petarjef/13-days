class_name Dog
extends Thing
## Pas koji zna put. Sedi i mase repom, laje, otrci do zadate tacke i tamo saceka.

const PIC := preload("res://assets/day01/dog.png")
const W := 64
const SPEED := 260.0            # brzi je od Jovane, pa stigne prvi

signal arrived

var goal := INF
var flip := false
var _time := 0.0
var _bark := 0.0
var _hop := 0.0


func _init(x: float, y := Level.BASE) -> void:
	position = Vector2(x, y)
	z_index = 27
	always = true


func bark(volume := 0.8) -> void:
	_bark = 0.4
	Sound.play("bark", volume)


## Skoci od srece.
func hop() -> void:
	_hop = 0.5


func run_to(x: float) -> void:
	goal = x


func tick(delta: float) -> void:
	_time += delta
	_bark = maxf(_bark - delta, 0.0)
	_hop = maxf(_hop - delta, 0.0)
	if goal != INF:
		flip = goal < position.x
		position.x = move_toward(position.x, goal, SPEED * delta)
		if is_equal_approx(position.x, goal):
			goal = INF
			arrived.emit()
	queue_redraw()


func _draw() -> void:
	var f := int(_time * 7.0) % 2
	var y := 0.0
	if goal != INF:
		f = 3 + int(_time * 13.0) % 4
	elif _hop > 0.0:
		f = 7
		y = -roundf(sin(_hop * TAU) * 14.0)
	elif _bark > 0.0:
		f = 2
	strip(PIC, W, f, Vector2(-34, -50 + y), flip)
