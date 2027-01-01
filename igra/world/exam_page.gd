class_name ExamPage
extends Thing
## List koji robot ispaljuje kroz salu. Nizak treba preskociti, a visok prodje iznad glave.

const PIC := preload("res://assets/day13/page.png")

var speed := 240.0
var _time := 0.0
var _noted := false


func _init(at: Vector2, v := 240.0) -> void:
	position = at
	speed = v
	always = true
	z_index = 31


func tick(delta: float) -> void:
	_time += delta
	position.x -= speed * delta
	if position.x < level.zone.x - 40.0:
		gone = true
	queue_redraw()


func touch(p: Jovana) -> void:
	if Rect2(position.x - 12, position.y - 8, 24, 16).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	strip(PIC, 34, int(_time * 9.0) % 3, Vector2(-17, -12))
