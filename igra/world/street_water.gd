class_name StreetWater
extends Node2D
## Voda u poplavljenoj ulici. Crta se svuda ispod ulice, pa se vidi samo tamo gde ulice nema. ice: 0 voda, 1 zaledjena.

const CREST := preload("res://assets/day09/crest.png")
const TOP := Level.BASE + 14.0

var view := Rect2(0, 0, 640, 360)
var ice := 0.0
var _time := 0.0


func _init() -> void:
	z_index = -5


func tick(delta: float, v: Rect2) -> void:
	_time += delta * (1.0 - ice)
	view = v
	queue_redraw()


func _draw() -> void:
	if view.end.y < TOP - 8.0:
		return
	var x := floorf(view.position.x / 64.0) * 64.0
	var w := view.end.x - x + 64.0
	draw_rect(Rect2(x, TOP + 4, w, 120), Color("6fa3c8"))
	draw_rect(Rect2(x, TOP + 22, w, 100), Color("5a8ab4"))
	draw_rect(Rect2(x, TOP + 42, w, 80), Color("47759f"))
	for i in 6:
		var y: float = TOP + [12, 19, 28, 36, 47, 55][i]
		var step := 82.0 + i * 15.0
		var at := x - fposmod(x - _time * (10.0 + i * 4.0) * (1 if i % 2 else -1), step)
		while at < x + w:
			draw_rect(Rect2(roundf(at), y, 12 + (i * 7) % 15, 1), Color(0.93, 0.98, 1.0, 0.6 - i * 0.07))
			at += step
	var f := int(_time * 6.0) % 4
	while x < view.end.x:
		draw_texture_rect_region(CREST, Rect2(x, TOP - 4, 64, 12), Rect2(f * 64, 0, 64, 12))
		x += 64.0
