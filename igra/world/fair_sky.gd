class_name FairSky
extends Backdrop
## Noc nad luna parkom (11. dan): zvezde, satori sa lampicama i, na kraju, vatromet.

const FSKY := preload("res://assets/day11/sky.png")
const FFAR := preload("res://assets/day11/far.png")
const FMID := preload("res://assets/day11/mid.png")
const SPARKS: Array[Color] = [Color("f8dd8b"), Color("f08aa8"), Color("7fd8c8"), Color("c3a2f0")]

var fireworks := false


func _draw() -> void:
	var x := view.position.x
	var y := view.position.y
	var w := view.size.x
	draw_rect(Rect2(x, y, w, view.size.y), Color("15152f"))
	draw_texture_rect(FSKY, Rect2(x, -360 + y * 0.6, w, 720), true)
	for i in 46:                                    # zvezde
		var sx := fposmod(i * 137.3 - x * 0.03, w + 8.0) - 4.0
		var sy := fposmod(i * 71.7, 210.0) - y * 0.1
		if sin(_time * 1.3 + i * 2.1) > -0.6:
			draw_rect(Rect2(roundf(x + sx), roundf(y + sy), 1 + int(i % 7 == 0), 1 + int(i % 7 == 0)), Color(1.0, 0.96, 0.85, 0.75))
	if fireworks:
		for i in 4:
			_burst(i, Vector2(x + w * (0.16 + i * 0.23), y + 66.0 + (i * 53) % 70))
	_row(FFAR, 0.14, 296.0 + y * 0.35)
	_row(FMID, 0.32, 300.0 + y * 0.2)


func _burst(i: int, at: Vector2) -> void:
	var t := fposmod(_time + i * 0.47, 1.9)
	if t > 1.3:
		return
	var c := SPARKS[(i + int((_time + i * 0.47) / 1.9)) % 4]
	c.a = clampf((1.3 - t) * 1.6, 0.0, 1.0)
	var r := 62.0 * (1.0 - pow(1.0 - t / 1.3, 3.0))
	for k in 16:
		var p := at + Vector2.from_angle(k * TAU / 16.0 + i) * (r if k % 2 else r * 0.62) + Vector2(0, 22.0 * t * t)
		draw_rect(Rect2(p.round(), Vector2(3, 3) if t < 0.6 else Vector2(2, 2)), c)
