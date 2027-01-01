class_name PicturePiece
extends Thing
## Otpali deo Damine slike.

signal taken

const PIC := preload("res://assets/day12/piece.png")

var kind := 0
var _time := 0.0


func _init(x: float, y: float, k: int) -> void:
	position = Vector2(x, y)
	kind = k
	_time = k * 0.7
	z_index = 22


func tick(delta: float) -> void:
	_time += delta
	queue_redraw()


func touch(p: Jovana) -> void:
	if Rect2(position.x - 16, position.y - 44, 32, 40).intersects(p.rect()):
		gone = true
		Sound.play("star%d" % (kind + 1))
		level.fx.burst(position + Vector2(0, -24), 14, Art.WARM, 110.0, 160.0, 3, 0.6)
		taken.emit()


func _draw() -> void:
	draw_circle(Vector2(0, -24), 22.0 + sin(_time * 4.0) * 1.5, Color(1.0, 0.94, 0.7, 0.3))
	strip(PIC, 36, kind, Vector2(-18, -42 + roundf(sin(_time * 2.6) * 3.0)))
