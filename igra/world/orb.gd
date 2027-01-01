class_name Orb
extends Thing
## Zarobljena boja na kraju slike. Kad je Jovana dotakne, slika je resena.

signal taken

const PIC := preload("res://assets/day12/orb.png")

var _time := 0.0
var _taken := false


func _init(x: float, y := Level.BASE) -> void:
	position = Vector2(x, y)
	z_index = 22


func tick(delta: float) -> void:
	_time += delta
	queue_redraw()


func touch(p: Jovana) -> void:
	if not _taken and absf(p.position.x - position.x) < 26.0 and absf(p.position.y - position.y) < 60.0:
		_taken = true
		gone = true
		level.fx.burst(position + Vector2(0, -28), 40, Color("f2c744"), 200.0, 160.0, 4, 1.0)
		level.fx.burst(position + Vector2(0, -28), 30, Color("4f86d0"), 220.0, 160.0, 3, 1.0)
		level.fx.burst(position + Vector2(0, -28), 30, Color("d9534f"), 180.0, 160.0, 3, 1.0)
		taken.emit()


func _draw() -> void:
	draw_circle(Vector2(0, -30), 34.0 + sin(_time * 3.0) * 2.0, Color(1, 1, 1, 0.3))
	strip(PIC, 48, int(_time * 6.0) % 3, Vector2(-24, -56 + roundf(sin(_time * 2.4) * 2.0)))
