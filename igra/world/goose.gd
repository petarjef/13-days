class_name Goose
extends Foe
## Guska. Seta po svom delu staze, a kad joj neko pridje, zasikti pa se zaleti. Skok na glavu je smiri.

const PIC := preload("res://assets/day04/goose.png")
const RUN := 185.0

var from := 0.0
var to := 0.0
var dir := -1.0
var state := "walk"
var _clock := 0.0
var _time := 0.0


func _init(x: float, a: float, b: float, y := Level.BASE) -> void:
	super(x, y)
	from = a
	to = b
	wide = 38.0
	tall = 38.0
	soft = 16.0


func move(delta: float) -> void:
	_time += delta
	_clock -= delta
	var p := level.player
	var d := p.position - position
	match state:
		"walk":
			_step(42.0, delta)
			if _clock <= 0.0 and absf(d.x) < 175.0 and absf(d.y) < 60.0 and p.control:
				state = "hiss"
				_clock = 0.5
				dir = signf(d.x)
				Sound.play("goose", 0.9)
		"hiss":
			if _clock <= 0.0:
				state = "run"
				_clock = 1.5
		"run":
			if randf() < 0.25:
				level.fx.dust(position, 1)
			if _step(RUN, delta) or _clock <= 0.0:
				state = "walk"
				_clock = 1.1


## Vrati true kad stigne do kraja svog dela.
func _step(v: float, delta: float) -> bool:
	position.x += dir * v * delta
	if position.x < from or position.x > to:
		position.x = clampf(position.x, from, to)
		dir = -dir
		return true
	return false


func _draw() -> void:
	var f := int(_time * 5.0) % 2
	var at := Vector2(-32, -54)
	if beaten > 0.0:
		f = 5
	elif state == "hiss":
		f = 2
		at.x += int(_time * 30.0) % 2
	elif state == "run":
		f = 3 + int(_time * 12.0) % 2
	strip(PIC, 64, f, at, dir < 0.0)
