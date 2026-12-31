class_name Alarm
extends Foe
## Budilnik: poskoci na svaki otkucaj, a na zvono skoci visoko ka Jovani. Pred zvono cucne i trese se.

const PIC := preload("res://assets/day03/alarm.png")

var clock: Clockwork
var from := 0.0
var to := 0.0
var floor_level := 0.0
var dir := -1.0
var _a := 0.0
var _b := 0.0
var _air := 1.0                 # 0..1 kroz skok, 1 je na zemlji
var _high := 0.0
var _long := 0.3
var _time := 0.0


func _init(x: float, a: float, b: float, c: Clockwork, y := Level.BASE) -> void:
	super(x, y)
	clock = c
	from = a
	to = b
	floor_level = y
	wide = 28.0
	tall = 34.0
	soft = 14.0
	c.ticked.connect(func() -> void: _hop(dir * 30.0, 20.0, 0.3))
	c.rang.connect(func() -> void:
		var d := level.player.position.x - position.x
		if absf(d) < 360.0:
			dir = signf(d) if d != 0.0 else dir
			Sound.play("alarm", clampf(1.0 - absf(d) / 360.0, 0.0, 0.6))
		_hop(clampf(d, -74.0, 74.0) if absf(d) < 360.0 else dir * 50.0, 74.0, 0.52))


func _hop(by: float, high: float, seconds: float) -> void:
	if beaten > 0.0:
		return
	if position.x + by < from or position.x + by > to:
		dir = -dir
		by = -by if by * dir < 0.0 else by
	_a = position.x
	_b = clampf(position.x + by, from, to)
	_high = high
	_long = seconds
	_air = 0.0


func move(delta: float) -> void:
	_time += delta
	if _air >= 1.0:
		return
	_air = minf(_air + delta / _long, 1.0)
	position = Vector2(lerpf(_a, _b, _air), floor_level - _high * 4.0 * _air * (1.0 - _air))
	if _air >= 1.0 and _high > 40.0:
		level.fx.dust(position, 4)


func _draw() -> void:
	if beaten > 0.0:
		strip(PIC, 44, 3, Vector2(-22, -47))
	elif not clock.on:
		strip(PIC, 44, 4, Vector2(-22, -47))
		var z := fposmod(level.time * 0.7, 1.0)
		Art.text(self, 10 + z * 6, -52 - z * 14, "z", Color(Art.PAPER, 1.0 - z), true)
	else:
		var low := clock.warning() and clock.since_beat > 0.3 and _air >= 1.0
		strip(PIC, 44, 2 if _air < 1.0 else 1 if low else 0, Vector2(-22 + (roundf(sin(_time * 60.0)) if low else 0.0), -47))
