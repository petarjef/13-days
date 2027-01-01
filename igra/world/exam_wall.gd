class_name ExamWall
extends Backdrop
## Pozadina 13. dana: zid fakulteta sa visokim prozorima, a na samom kraju prolece napolju.

const WINDOW := preload("res://assets/day13/w_window.png")
const BOARD := preload("res://assets/day13/w_board.png")
const ROOF := preload("res://assets/day13/roof.png")
const SPRING := preload("res://assets/day13/sky.png")
const HILLS := preload("res://assets/day13/far.png")
const WIDE := 192.0

var outside := false


func _draw() -> void:
	var x := view.position.x
	var y := view.position.y
	var w := view.size.x
	if outside:
		draw_texture_rect(SPRING, Rect2(x, -360 + y * 0.6, w, 720), true)
		draw_circle(Vector2(x + w * 0.8, 62), 34.0, Color(1.0, 0.96, 0.78, 0.4))
		draw_circle(Vector2(x + w * 0.8, 62), 24.0, Color("fff3c4"))
		for i in 5:
			var t := CLOUDS[i % 2]
			var span := w + 200.0
			draw_texture(t, Vector2(roundf(x + fposmod(i * 233.0 + _time * (4.0 + i % 3) - x * 0.06, span) - 150.0), roundf(24 + (i * 53) % 90)))
		_row(FAR, 0.14, 300.0)
		_row(HILLS, 0.3, 300.0)
		return
	draw_rect(Rect2(x, y, w, view.size.y), Color("6f5744"))
	var i := floori(x / WIDE)
	while i * WIDE < view.end.x:                    # svaki treci komad je oglasna tabla
		draw_texture(BOARD if posmod(i, 3) == 1 else WINDOW, Vector2(i * WIDE, 288 - 432))
		draw_texture(ROOF, Vector2(i * WIDE, 288 - 432 - 64))
		i += 1
