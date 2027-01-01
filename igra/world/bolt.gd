class_name Bolt
extends Thing
## Olujni oblak koji na mahove baca munju pravo nadole. Pre udara zasvetli i vidi se tanka crta.

const PIC := preload("res://assets/day08/bolt_cloud.png")
const CHARGE := 0.85
const STRIKE := 0.35

var on := true
var low := 0.0                  # dokle munja stize
var period := 2.8
var _clock := 0.0
var _seed := 0


## x je sredina, y je donja ivica oblaka (pikseli).
func _init(x: float, y: float, to_y: float, seconds := 2.8, phase := 0.0) -> void:
	position = Vector2(x, y)
	low = to_y
	period = seconds
	_clock = phase
	z_index = 29


func striking() -> bool:
	return on and _clock > period - STRIKE


func charging() -> bool:
	return on and _clock > period - STRIKE - CHARGE and not striking()


func tick(delta: float) -> void:
	queue_redraw()
	if not on:
		return
	var was_charging := charging()
	var was_striking := striking()
	_clock += delta
	var far := absf(level.player.position.x - position.x)
	var loud := clampf(0.9 - far / 420.0, 0.0, 0.9)
	if charging() and not was_charging and loud > 0.05:
		Sound.play("charge", loud * 0.7)
	if striking() and not was_striking:
		_seed = randi() % 1000
		if loud > 0.05:
			Sound.play("thunder", loud)
			if far < 200.0:
				level.shake(2.0, 0.15)
			level.fx.burst(Vector2(position.x, low), 10, Color("fff3a8"), 120.0, 200.0, 2, 0.4)
	if _clock > period:
		_clock = 0.0


func touch(p: Jovana) -> void:
	if striking() and Rect2(position.x - 13, position.y, 26, low - position.y).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	if charging():
		var k := (_clock - (period - STRIKE - CHARGE)) / CHARGE
		if int(_clock * 22.0) % 2 == 0:
			draw_rect(Rect2(-1, 0, 2, low - position.y), Color(1.0, 0.95, 0.66, 0.25 + 0.45 * k))
		draw_rect(Rect2(-13, low - position.y - 2, 26, 2), Color(1.0, 0.95, 0.66, 0.3 + 0.6 * k))
	elif striking():
		_zigzag(Color(Art.INK), 9.0)
		_zigzag(Color("f8dd6b"), 6.0)
		_zigzag(Color.WHITE, 2.0)
	strip(PIC, 128, 1 if charging() or striking() else 0, Vector2(-64 + (roundf(sin(_clock * 70.0)) if charging() else 0.0), -54))


func _zigzag(c: Color, w: float) -> void:
	var y := -4.0
	var x := 0.0
	var i := 0
	while y < low - position.y:
		var ny := minf(y + 18.0 + (_seed + i * 7) % 13, low - position.y)
		var nx := float((_seed * 3 + i * 37) % 21 - 10) if ny < low - position.y else 0.0
		draw_line(Vector2(x, y), Vector2(nx, ny), c, w)
		x = nx
		y = ny
		i += 1
