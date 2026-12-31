class_name Backdrop
extends Node2D
## Nebo, oblaci i dva reda zgrada u daljini. Dalje stvari se sporije pomeraju.

const SKY := preload("res://assets/day01/sky.png")
const FAR := preload("res://assets/day01/far.png")
const MID := preload("res://assets/day01/mid.png")
const CLOUDS: Array[Texture2D] = [preload("res://assets/day01/cloud_a.png"), preload("res://assets/day01/cloud_b.png")]
const TOP := Color("6c8fc2")

## Gornji levi ugao kamere i velicina slike.
var view := Rect2(0, 0, 640, 360)
## Blizi red: zgrade, ili drvece u parku.
var mid: Texture2D = MID
var _time := 0.0


func _init() -> void:
	z_index = -20


func tick(delta: float, v: Rect2) -> void:
	_time += delta
	view = v
	queue_redraw()


func _draw() -> void:
	var x := view.position.x
	var y := view.position.y
	var w := view.size.x
	draw_rect(Rect2(x, y, w, view.size.y), TOP)
	draw_texture_rect(SKY, Rect2(x, -360 + y * 0.6, w, 720), true)
	for i in 6:
		var t := CLOUDS[i % 2]
		var span := w + 200.0
		var cx := fposmod(i * 211.0 + _time * (3.0 + i % 3) - x * 0.06, span) - 150.0
		draw_texture(t, Vector2(roundf(x + cx), roundf(18 + (i * 47) % 96 + y * 0.8)))
	_row(FAR, 0.14, 292.0 + y * 0.35)
	_row(mid, 0.32, 300.0 + y * 0.2)


func _row(t: Texture2D, speed: float, bottom: float) -> void:
	var w := t.get_width()
	var from := view.position.x - fposmod(roundf(view.position.x * speed), w)
	while from < view.end.x:
		draw_texture(t, Vector2(from, roundf(bottom) - t.get_height()))
		from += w
