class_name Sheep
extends Thing
## Ovca iz sna: skakuce u mestu ili levo-desno. Ne povredjuje, a ko joj doskoci na ledja, odleti uvis.

const PIC := preload("res://assets/day08/sheep.png")
const SIZE := Vector2(40, 30)
const FLING := 830.0            # oko sedam polja uvis

var number := 1                 # koja je po redu, kad se broje
var counted := false
var _x := 0.0
var _y := 0.0
var _dx := 0.0
var _hop := 40.0
var _beat := 1.5
var _clock := 0.0
var _squish := 0.0
var _show := 0.0
var _flip := false


func _init(x: float, y: float, n: int, dx := 0.0, hop := 40.0, beat := 1.5) -> void:
	position = Vector2(x, y)
	_x = x
	_y = y
	number = n
	_dx = dx
	_hop = hop
	_beat = beat
	reach = dx
	z_index = 27


func box() -> Rect2:
	return Rect2(position.x - SIZE.x / 2, position.y - SIZE.y, SIZE.x, SIZE.y)


func tick(delta: float) -> void:
	_squish -= delta
	_show -= delta
	var was := fmod(_clock, _beat)
	_clock += delta
	var t := fmod(_clock, _beat)
	var k := clampf((t / _beat - 0.35) / 0.65, 0.0, 1.0)            # stoji, pa skok
	var trip := int(_clock / _beat)
	if was < _beat * 0.35 and t >= _beat * 0.35 and absf(level.player.position.x - position.x) < 300.0:
		Sound.play("hop", 0.25)
	var ease_x := k if trip % 2 == 0 else 1.0 - k
	position.x = _x + lerpf(-_dx, _dx, ease_x) * (1.0 if _dx else 0.0)
	position.y = _y - 4.0 * _hop * k * (1.0 - k)
	_flip = trip % 2 == 1 and _dx > 0.0
	queue_redraw()


func touch(p: Jovana) -> void:
	var b := box()
	if _squish > 0.0 or p.velocity.y < 0.0 or not b.intersects(p.rect()):
		return
	if p.prev_y <= b.position.y + 14.0 and (not p.is_on_floor() or p.just_landed):
		p.position.y = minf(p.position.y, b.position.y)
		p.fling(FLING)
		_squish = 0.3
		_show = 1.3
		counted = true
		Sound.play("baa", 0.8)
		Sound.play("boing", 0.5)
		level.fx.burst(position + Vector2(0, -26), 10, Color.WHITE, 90.0, 120.0, 3, 0.6)


func _draw() -> void:
	var up := _y - position.y > 3.0
	strip(PIC, 56, 2 if _squish > 0.0 else 1 if up else 0, Vector2(-28, -44), _flip)
	if _show > 0.0:
		draw_set_transform(Vector2(0, -62 - (1.3 - _show) * 14.0), 0.0, Vector2(3, 3))
		for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			Art.text(self, d.x, d.y, str(number), Art.INK, true, 1)
		Art.text(self, 0, 0, str(number), Art.WARM, true, 1)
		draw_set_transform(Vector2.ZERO)
