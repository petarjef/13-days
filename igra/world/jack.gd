class_name Jack
extends Thing
## Kutija sa klovnom na opruzi. Zadrhti, pa iskoci. Ko stoji na kutiji, odleti uvis; ko stoji pored, gubi zivot. Na glavu moze da se doskoci.

const BOX := preload("res://assets/day11/jack_box.png")
const HEAD := preload("res://assets/day11/jack_head.png")
const SHUT := 1.5
const RATTLE := 0.55
const UP := 1.1
const HIGH := 62.0

var power := 760.0
var _clock := 0.0
var _up := 0.0                  # 0 do 1, koliko je opruga izasla
var _squash := 0.0


func _init(x: float, y := Level.BASE, phase := 0.0) -> void:
	position = Vector2(x, y)
	z_index = 27
	_clock = phase


func tick(delta: float) -> void:
	_clock += delta
	_squash = maxf(_squash - delta * 4.0, 0.0)
	var was := _clock - delta
	if was < SHUT and _clock >= SHUT and absf(level.player.position.x - position.x) < 300.0:
		Sound.play("tick", 0.6)
	if was < SHUT + RATTLE and _clock >= SHUT + RATTLE:
		if absf(level.player.position.x - position.x) < 360.0:
			Sound.play("spring", 0.7)
		var p := level.player
		if absf(p.position.x - position.x) < 26.0 and p.position.y > position.y - 36.0 and p.position.y < position.y - 22.0 and p.is_on_floor():
			p.fling(power)
	if _clock > SHUT + RATTLE + UP:
		_clock = 0.0
	var out := _clock > SHUT + RATTLE and _clock < SHUT + RATTLE + UP - 0.15
	_up = move_toward(_up, 1.0 if out else 0.0, delta * (11.0 if out else 6.0))
	queue_redraw()


func _head() -> Vector2:
	return Vector2(sin(_clock * 9.0) * 4.0 * _up, -30.0 - HIGH * _up + _squash * 12.0)


func touch(p: Jovana) -> void:
	if _up < 0.45:
		return
	var h := position + _head()
	var b := Rect2(h.x - 16, h.y - 32, 32, 34)
	if not b.intersects(p.rect()):
		return
	if p.velocity.y > 0.0 and p.prev_y <= b.position.y + 14.0:
		p.position.y = b.position.y
		p.fling(power)
		_squash = 1.0
		Sound.play("boing", 0.7)
	elif p.velocity.y >= -200.0 and b.grow_individual(-4, -6, -4, 0).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	if _up > 0.02:                                  # opruga, pa glava
		var h := _head()
		var last := Vector2(0, -26)
		for i in range(1, 9):
			var k := i / 8.0
			var q := Vector2(lerpf(0.0, h.x, k) + (7.0 if i % 2 else -7.0), lerpf(-26.0, h.y, k))
			draw_line(last, q, Art.INK, 4.0)
			draw_line(last, q, Color("c0c6de"), 2.0)
			last = q
		strip(HEAD, 48, int(_clock * 8.0) % 2, h + Vector2(-24, -44))
	var f := 2 if _up > 0.02 else int(_clock * 22.0) % 2 if _clock > SHUT else 0
	strip(BOX, 46, f, Vector2(-23, -39))
