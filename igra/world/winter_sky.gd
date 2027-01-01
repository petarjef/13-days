class_name WinterSky
extends Backdrop
## Nebo i grad pod snegom (10. dan). evening: 0 jutro, 1 vece sa upaljenim svetlima.

const WSKY := preload("res://assets/day10/sky.png")
const WFAR := preload("res://assets/day10/far.png")
const WMID := preload("res://assets/day10/mid.png")

var evening := 0.0
var wheel := 0.0                # 0 do 1, koliko se vide svetla zabavnog parka


func _draw() -> void:
	var x := view.position.x
	var y := view.position.y
	var w := view.size.x
	draw_rect(Rect2(x, y, w, view.size.y), Color("4f6fae"))
	draw_texture_rect(WSKY, Rect2(x, -360 + y * 0.6, w, 720), true)
	for i in 5:
		var t := CLOUDS[i % 2]
		var cx := fposmod(i * 231.0 + _time * (2.0 + i % 3) - x * 0.06, w + 200.0) - 150.0
		draw_texture(t, Vector2(roundf(x + cx), roundf(14 + (i * 47) % 90 + y * 0.8)), Color(1, 1, 1, 0.8))
	_row(WFAR, 0.14, 286.0 + y * 0.35)
	_row(WMID, 0.32, 296.0 + y * 0.2)
	if evening > 0.0:
		draw_rect(Rect2(x, y, w, view.size.y), Color(0.13, 0.11, 0.33, 0.55 * evening))
		if wheel > 0.0:
			_wheel(Vector2(x + w * 0.76, 150.0 + y * 0.3))


## Veliki tocak zabavnog parka u daljini: samo svetla.
func _wheel(c: Vector2) -> void:
	var dim := Color(0.24, 0.24, 0.46, wheel)
	draw_line(c, c + Vector2(-34, 130), dim, 4.0)
	draw_line(c, c + Vector2(34, 130), dim, 4.0)
	draw_arc(c, 62.0, 0.0, TAU, 40, dim, 3.0)
	for i in 12:
		var a := i * TAU / 12.0 + _time * 0.15
		var at := c + Vector2.from_angle(a) * 62.0
		draw_line(c, at, dim, 1.0)
		var lit := Color("f8dd8b") if i % 2 == int(_time * 2.0) % 2 else Color("e889a8")
		draw_rect(Rect2(at - Vector2(3, 3), Vector2(6, 6)), Color(lit, wheel))
