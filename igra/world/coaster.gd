class_name Coaster
extends Thing
## Vagoncic na rolerkosteru. Kad Jovana udje, krene sam; skok digne ceo vagoncic. Preko rupa u pruzi i rampi mora da se skoci.

signal arrived

const PIC := preload("res://assets/day11/cart.png")
const BAR := preload("res://assets/day11/barrier.png")
const G := 1750.0

## Tacke pruge (x, y) u pikselima, pa rupe [od, do] i rampe (x).
var points: Array[Vector2] = []
var holes: Array[Vector2] = []
var bars: Array[float] = []
var riding := false
var speed := 0.0
var _vy := 0.0
var _air := false
var _tilt := 0.0
var _press := 0.0
var _off := 0.0                 # koliko dugo je bez pruge (oprosti malo zakasnjenje)
var _clack := 0.0
var _done := false
var _lost := false


func _init(list: Array[Vector2], gaps: Array[Vector2], stops: Array[float]) -> void:
	points = list
	holes = gaps
	bars = stops
	position = points[0]
	always = true
	z_index = 30


## Visina pruge na x: glatko od tacke do tacke.
func track(x: float) -> float:
	for i in points.size() - 1:
		if x <= points[i + 1].x:
			var k := clampf((x - points[i].x) / (points[i + 1].x - points[i].x), 0.0, 1.0)
			return lerpf(points[i].y, points[i + 1].y, (1.0 - cos(k * PI)) / 2.0)
	return points[-1].y


func hole(x: float) -> bool:
	for h in holes:
		if x > h.x and x < h.y:
			return true
	return false


func tick(delta: float) -> void:
	queue_redraw()
	var p := level.player
	if not riding:
		if not _done and not p.dead and p.control and absf(p.position.x - position.x) < 26.0 and absf(p.position.y - position.y) < 34.0:
			riding = true
			p.control = false
			p.stop()
			p.auto_dir = 0.0
			p.facing = 1
			speed = 40.0
			Sound.play("lever", 0.7)
		return
	_press -= delta
	if Input.is_action_just_pressed("jump"):
		_press = 0.14
	var slope := (track(position.x + 8.0) - track(position.x - 8.0)) / 16.0
	if not _air:
		speed = move_toward(speed, clampf(285.0 + slope * 90.0, 235.0, 360.0), 230.0 * delta)
	position.x += speed * delta
	var rail := track(position.x)
	_off = _off + delta if hole(position.x) else 0.0
	if not _air:
		if _press > 0.0 and _off < 0.09:
			_vy = -610.0
			_air = true
			_press = 0.0
			Sound.play("jump", 0.9)
		elif _off >= 0.09:
			_air = true
			_vy = 60.0
		else:
			position.y = rail
			_tilt = lerpf(_tilt, atan(slope), 1.0 - exp(-14.0 * delta))
			_clack -= speed * delta
			if _clack <= 0.0:
				_clack = 30.0
				Sound.play("clack", 0.16)
	if _air:
		_vy += G * delta
		position.y += _vy * delta
		_tilt = lerpf(_tilt, clampf(_vy / 900.0, -0.5, 0.6), 1.0 - exp(-5.0 * delta))
		if _vy > 0.0 and position.y >= rail and position.y < rail + 30.0 and not hole(position.x):
			position.y = rail
			_air = false
			Sound.play("bump", 0.5)
			level.shake(2.0, 0.12)
			level.fx.burst(position, 8, Color("fff2b0"), 120.0, 260.0, 2, 0.35)
	p.position = position + Vector2(-4, -22).rotated(_tilt)
	p.velocity = Vector2.ZERO
	if not _lost:
		for b in bars:
			if absf(position.x - b) < 30.0 and position.y > track(b) - 38.0:
				_lose()
				return
		if position.y > rail + 90.0:
			_lose()
			return
	if position.x >= points[-1].x:
		riding = false
		_done = true
		p.control = true
		p.fling(330.0)
		arrived.emit()


func _lose() -> void:
	_lost = true
	riding = false
	_done = true
	level.fx.burst(position, 16, Color("f0bd55"), 160.0, 300.0, 3, 0.6)
	level.lose()


func _draw() -> void:
	for b in bars:
		if absf(b - level.view.get_center().x) < 420.0:
			draw_texture(BAR, Vector2(b - 22, track(b) - 54.0) - position)
	draw_set_transform(Vector2.ZERO, _tilt)
	draw_texture(PIC, Vector2(-48, -48))
	draw_set_transform(Vector2.ZERO)


## Pruga sa stubovima, od piksela a do b. Crta je nivo, u komadima.
func draw_track(ci: CanvasItem, a: float, b: float) -> void:
	var x := a
	while x < b:
		if not hole(x + 4.0):
			var p := Vector2(x, track(x))
			var q := Vector2(x + 8.0, track(x + 8.0))
			if int(x / 8.0) % 12 == 0:              # stub
				ci.draw_line(p + Vector2(4, 8), Vector2(x + 4.0, Level.BOTTOM + 40.0), Color("3a3262"), 7.0)
				ci.draw_line(p + Vector2(4, 8), Vector2(x + 4.0, Level.BOTTOM + 40.0), Color("7a6db0"), 4.0)
			if int(x / 8.0) % 2 == 0:               # prag
				ci.draw_line(p + Vector2(4, 1), p + Vector2(4, 10), Color("c98a5e"), 4.0)
			ci.draw_line(p + Vector2(0, 2), q + Vector2(0, 2), Art.INK, 6.0)
			ci.draw_line(p + Vector2(0, 2), q + Vector2(0, 2), Color("f08a7c"), 3.0)
			ci.draw_line(p + Vector2(0, 10), q + Vector2(0, 10), Color("98323f"), 3.0)
		x += 8.0
	for h in holes:                                 # krajevi pruge svetle, da se rupa vidi na vreme
		for e: float in [h.x, h.y]:
			if e >= a and e < b:
				ci.draw_circle(Vector2(e, track(e) + 4.0), 7.0, Art.INK)
				ci.draw_circle(Vector2(e, track(e) + 4.0), 5.0, Color("fff0b8"))
