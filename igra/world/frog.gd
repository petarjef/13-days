class_name Frog
extends Foe
## Zaba: sedi, zakrekece, pa skoci ka Jovani. Skokom na glavu se sredi.

const PIC := preload("res://assets/day09/frog.png")
const SIT := 1.15
const AIR := 0.55

var from := 0.0
var to := 0.0
var _y := 0.0
var _clock := 0.0
var _x0 := 0.0
var _x1 := 0.0
var _flip := false


func _init(x: float, y: float, a: float, b: float, phase := 0.0) -> void:
	super(x, y)
	_y = y
	from = a
	to = b
	wide = 28.0
	tall = 24.0
	_clock = phase
	_x0 = x
	_x1 = x


func airborne() -> bool:
	return _clock > SIT


func move(delta: float) -> void:
	var was := airborne()
	var p := level.player
	_clock += delta
	if _clock > SIT - 0.35 and _clock - delta <= SIT - 0.35 and absf(p.position.x - position.x) < 320.0:
		Sound.play("croak", 0.4)
	if airborne() and not was:
		var way := signf(p.position.x - position.x) if absf(p.position.x - position.x) < 330.0 else (1.0 if position.x < (from + to) / 2 else -1.0)
		_x0 = position.x
		_x1 = clampf(_x0 + way * 74.0, from, to)
		_flip = _x1 < _x0
		if absf(p.position.x - position.x) < 320.0:
			Sound.play("hop", 0.3)
	if airborne():
		var k := (_clock - SIT) / AIR
		position = Vector2(lerpf(_x0, _x1, minf(k, 1.0)), _y - 4.0 * 46.0 * k * (1.0 - k))
		if k >= 1.0:
			_clock = 0.0
			position.y = _y


func stomped() -> void:
	super()
	position.y = _y
	Sound.play("splash", 0.4)


func _draw() -> void:
	var f := 3 if beaten > 0.0 else 2 if airborne() else 1 if _clock > SIT - 0.35 else 0
	strip(PIC, 44, f, Vector2(-22, -37), _flip, Color(1, 1, 1, clampf(beaten / 0.3, 0.0, 1.0) if beaten > 0.0 else 1.0))
