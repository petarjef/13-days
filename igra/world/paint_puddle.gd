class_name PaintPuddle
extends Thing
## Barica boje. Ko stane u nju, postane te boje. Cetvrta (3) je cista voda i ispira boju.

const PIC := preload("res://assets/day12/puddle.png")

var colour := 0
var coat: WetPaint
var half := 32.0


func _init(x: float, c: int, paint_coat: WetPaint, wide := 32.0) -> void:
	position = Vector2(x, Level.BASE)
	colour = c
	coat = paint_coat
	half = wide
	z_index = 21


func touch(p: Jovana) -> void:
	if p.is_on_floor() and absf(p.position.x - position.x) < half and absf(p.position.y - position.y) < 6.0:
		if colour < 3:
			coat.dip(colour)
		else:
			coat.wash()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(half / 32.0, 1))
	strip(PIC, 72, colour, Vector2(-36, -8))
	draw_set_transform(Vector2.ZERO)
