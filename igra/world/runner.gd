class_name Runner
extends Paper
## Papir koji bezi sa telefonom. Kad ga Jovana stigne i nagazi, telefon ispadne.

const PHONE := preload("res://assets/day01/phone.png")

signal dropped(at: Vector2)

var _panic := false


func _init(x: float, a: float, b: float) -> void:
	super(x, a, b)
	speed = 70.0


## Bezi od nje cim pridje, a kod zida se okrene i pojuri nazad.
func move(delta: float) -> void:
	var d := position.x - level.player.position.x
	_panic = absf(d) < 190.0
	speed = 168.0 if _panic else 70.0
	if _panic and position.x > from + 4 and position.x < to - 4 and absf(d) > 60.0:
		dir = signf(d)
	super(delta)


func touch(p: Jovana) -> void:
	# sa strane se samo razminu: on bezi, ne napada
	var b := box()
	if beaten <= 0.0 and b.intersects(p.rect()) and p.velocity.y >= 0.0 and p.prev_y <= b.position.y + 14.0 and (not p.is_on_floor() or p.just_landed):
		p.bounce()
		stomped()
		dropped.emit(position)


func _draw() -> void:
	super()
	if beaten <= 0.0:
		draw_texture(PHONE, Vector2(-10, -66 - int(_step) % 2))
