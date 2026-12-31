class_name Bubble
extends Node2D
## Oblacic sa tekstom iznad onoga ko govori. Ne zaustavlja igru.

const SCALE := 2
const PAD := Vector2(6, 5)

var _lines: PackedStringArray
var _life := 0.0
var _who: Node2D
var _up := 0.0
var _size := Vector2.ZERO
var _pop := 0.0


## text moze da ima \n. who je cvor iznad koga stoji, up je visina iznad njegove tacke.
func _init(who: Node2D, up: float, text: String, time: float) -> void:
	z_index = 70
	scale = Vector2(SCALE, SCALE)
	_who = who
	_up = up
	_lines = text.split("\n")
	_life = time
	for l in _lines:
		_size.x = maxf(_size.x, Art.text_width(l))
	_size = Vector2(_size.x, _lines.size() * 11 - 3) + PAD * 2


## Vraca false kad treba da nestane.
func tick(delta: float, view: Rect2) -> bool:
	_life -= delta
	_pop = minf(_pop + delta * 8.0, 1.0)
	if _life <= 0.0 or not is_instance_valid(_who):
		return false
	var at := _who.global_position + Vector2(0, -_up)
	var half := _size.x * SCALE / 2 + 4
	position = Vector2(clampf(at.x, view.position.x + half, view.end.x - half), maxf(at.y + (1.0 - _pop) * 6.0, view.position.y + _size.y * SCALE + 54)).round()
	queue_redraw()
	return true


func _draw() -> void:
	var r := Rect2(-floorf(_size.x / 2), -_size.y - 5, _size.x, _size.y)
	var tail := clampf(roundf((_who.global_position.x - position.x) / SCALE), r.position.x + 6, r.end.x - 7)
	draw_rect(r.grow(1), Art.INK)
	draw_rect(Rect2(r.position + Vector2(-2, 1), r.size + Vector2(4, -2)), Art.INK)
	draw_rect(r, Art.PAPER)
	draw_rect(Rect2(r.position + Vector2(-1, 1), r.size + Vector2(2, -2)), Art.PAPER)
	for i in 4:
		draw_rect(Rect2(tail - 4 + i, r.end.y + i, 9 - i * 2, 1), Art.INK)
		if i < 3:
			draw_rect(Rect2(tail - 3 + i, r.end.y + i, 7 - i * 2, 1), Art.PAPER)
	for i in _lines.size():
		Art.text(self, 0, r.position.y + PAD.y + i * 11, _lines[i], Art.ON_WARM, false, 1)
