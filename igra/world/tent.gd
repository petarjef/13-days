class_name Tent
extends Thing
## Tenda koja je odbaci uvis kad padne na nju.

const PIC := preload("res://assets/day05/tent.png")

var power := 900.0
var _hit := 1.0


func _init(x: float, y: float, v := 900.0) -> void:
	position = Vector2(x, y)
	power = v
	z_index = 6


func tick(delta: float) -> void:
	_hit += delta
	queue_redraw()


func touch(p: Jovana) -> void:
	if p.velocity.y > 0.0 and not p.is_on_floor() and absf(p.position.x - position.x) < 66.0 and p.position.y > position.y - 4.0 and p.prev_y < position.y + 12.0:
		p.position.y = position.y - 2.0
		p.fling(power)
		_hit = 0.0
		Sound.play("boing")
		level.fx.dust(p.position, 5)


func _draw() -> void:
	for x: int in [-58, 55]:
		draw_rect(Rect2(x, 20, 4, Level.BASE - position.y - 20), Color("6d7588"))
		draw_rect(Rect2(x, 20, 1, Level.BASE - position.y - 20), Color("ced5de"))
	strip(PIC, 128, 1 if _hit < 0.07 else 2 if _hit < 0.2 else 0, Vector2(-64, -8))
