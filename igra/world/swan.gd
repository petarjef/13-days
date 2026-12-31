class_name Swan
extends Foe
## Labud: pliva ka camcu, pred njim digne krila. Treba ga preskociti, ili mu skociti na glavu pa zaroni.

const PIC := preload("res://assets/day04/swan.png")

var speed := 34.0
var _time := 0.0
var _mad := false


func _init(x: float) -> void:
	super(x, Lake.TOP)
	z_index = 33
	wide = 40.0
	tall = 40.0
	soft = 20.0


func move(delta: float) -> void:
	_time += delta
	var d := position.x - level.player.position.x
	if d > 700.0:
		return
	position.x -= speed * delta
	if not _mad and d < 210.0 and d > 0.0:
		_mad = true
		Sound.play("goose", 0.8)


func stomped() -> void:
	super()
	Sound.play("splash", 0.5)
	level.fx.burst(position, 16, Color("cfe9ef"), 120.0, 260.0, 2, 0.6)


func _draw() -> void:
	var f := 3 if beaten > 0.0 else 2 if _mad else int(_time * 2.0) % 2
	strip(PIC, 76, f, Vector2(-38, -62), true)
	for i in 3:
		draw_rect(Rect2(-24 + i * 18 + roundf(sin(_time * 3.0 + i)) * 2, 1 + i % 2, 12, 1), Color("e9f6f6"))
