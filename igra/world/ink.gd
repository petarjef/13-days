class_name Ink
extends Thing
## Prosuto mastilo na putu. Ko upadne, gotov je. Vozila prolaze kroz njega.

const DEEP := 11.0
var x0 := 0.0
var x1 := 0.0
var _time := 0.0


func _init(from: float, to: float) -> void:
	x0 = from
	x1 = to
	position = Vector2((from + to) / 2, Level.BASE)
	reach = (to - from) / 2 + 100
	z_index = 25


func tick(delta: float) -> void:
	_time += delta
	queue_redraw()


func touch(p: Jovana) -> void:
	if p.position.x > x0 and p.position.x < x1 and p.position.y > Level.BASE - 5.0:
		level.fx.burst(p.position, 22, Color("2f2650"), 130.0, 300.0, 3, 0.7)
		Sound.play("splash")
		level.lose()


func _draw() -> void:
	var a := maxf(x0, level.view.position.x - 8) - position.x
	var b := minf(x1, level.view.end.x + 8) - position.x
	if b <= a:
		return
	draw_rect(Rect2(a, -DEEP + 3, b - a, DEEP + 90), Color("2f2650"))
	var x := floorf((a + position.x) / 6.0) * 6.0 - position.x
	while x < b:
		var w := roundf(sin(_time * 2.2 + (x + position.x) * 0.045) * 1.6)
		draw_rect(Rect2(maxf(x, a), -DEEP + w, minf(6, b - x), 5), Color("2f2650"))
		draw_rect(Rect2(maxf(x, a), -DEEP + w, minf(6, b - x), 1), Color("6a6190"))
		x += 6
	for i in 18:                                    # mehurici
		var p := fposmod(i * 137.0 + position.x, x1 - x0) + x0 - position.x
		var t := fposmod(_time * 0.5 + i * 0.37, 1.0)
		if p > a and p < b and t < 0.8:
			draw_rect(Rect2(p, -2 + roundf(20 * (1.0 - t)) - 4, 2 + i % 2, 2), Color("4a4270"))
