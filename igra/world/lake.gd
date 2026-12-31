class_name Lake
extends Node2D
## Voda ispod parka. Crta se svuda ispod tla, pa se vidi samo tamo gde tla nema.

const TOP := Level.BASE + 12.0
const BANDS := [[0.0, "a9d3de"], [2.0, "7fb8cf"], [14.0, "69a4c4"], [32.0, "5590b6"]]

var view := Rect2(0, 0, 640, 360)
var _time := 0.0


func _init() -> void:
	z_index = -5


func tick(delta: float, v: Rect2) -> void:
	_time += delta
	view = v
	queue_redraw()


func _draw() -> void:
	if view.end.y < TOP:
		return
	var x := view.position.x - 4.0
	var w := view.size.x + 8.0
	for b in BANDS:
		draw_rect(Rect2(x, TOP + b[0], w, 200), Color(b[1] as String))
	for i in 7:                                     # odsjaji koji klize, svaki red svojom brzinom
		var y: float = TOP + [4, 9, 16, 22, 34, 44, 55][i]
		var step := 74.0 + i * 13.0
		var from := x - fposmod(x - _time * (7.0 + i * 3.0) * (1 if i % 2 else -1), step)
		var long := 12.0 + (i * 7) % 16
		while from < x + w:
			draw_rect(Rect2(roundf(from), y, long, 1), Color(0.93, 0.98, 1.0, 0.65 - i * 0.05))
			from += step
	for k in int(w / 16.0) + 2:                     # ivica vode se talasa
		var wx := floorf(x / 16.0) * 16.0 + k * 16.0
		draw_rect(Rect2(wx, TOP - 1 + roundf(sin(_time * 2.2 + wx * 0.05)), 10, 1), Color("e9f6f6"))
