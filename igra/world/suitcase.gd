class_name Suitcase
extends Foe
## Odbegli kofer: kotrlja se po zadatoj putanji. Na kraju putanje se vrati (loop) ili padne i raspadne se.

const PIC := preload("res://assets/day05/suitcase.png")

var path: PackedVector2Array
var speed := 90.0
var loop := false
var _at := 0
var _dir := 1
var _fall := -1.0
var _time := 0.0


func _init(points: Array, v: float, back := false) -> void:
	path = PackedVector2Array(points)
	super(path[0].x, path[0].y)
	speed = v
	loop = back
	_time = path[0].x
	wide = 26.0
	tall = 32.0


func move(delta: float) -> void:
	_time += delta
	if _fall >= 0.0:
		_fall += 1400.0 * delta
		position.y += _fall * delta
		if position.y > Level.BOTTOM + 60.0:
			gone = true
		return
	var next := path[_at + _dir]
	position = position.move_toward(next, speed * delta)
	if position.distance_to(next) < 0.5:
		_at += _dir
		if _at + _dir < 0 or _at + _dir >= path.size():
			if loop:
				_dir = -_dir
			else:
				_fall = 0.0


func _draw() -> void:
	var flip := path[mini(_at + 1, path.size() - 1)].x * _dir < position.x * _dir
	strip(PIC, 34, 2 if beaten > 0.0 else int(_time * 9.0) % 2, Vector2(-17, -37 + (roundf(absf(sin(_time * 14.0))) if beaten <= 0.0 else 0.0)), flip)


## Otvor za prtljag: iz njega izlaze koferi, jedan za drugim, istom putanjom. Dok Jovana stoji ispred njega, ceka.
class Row extends Thing:
	var _points: Array
	var _speed: float
	var _gap: float
	var _next := 0.0
	var _open := 0.0

	func _init(points: Array, v: float, gap: float, wide := 900.0) -> void:
		_points = points
		_speed = v
		_gap = gap
		position = points[0]
		reach = wide
		z_index = 29

	func tick(delta: float) -> void:
		_next -= delta
		_open = maxf(_open - delta * 2.0, 0.0)
		var p := level.player
		if absf(p.position.x - position.x) < 92.0 and absf(p.position.y - position.y) < 90.0:
			_next = maxf(_next, 0.5)
		if _next <= 0.0 and absf(p.position.y - (_points[0].y + _points[1].y) / 2) < 260.0:
			_next = _gap
			_open = 1.0
			# ide do kraja i kad nije blizu kamere: inace stoje na pocetku trake i gomilaju se dok ona ne dodje
			(level.add_thing(Suitcase.new(_points, _speed)) as Suitcase).always = true
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(-26, -52, 52, 52), Art.INK)
		draw_rect(Rect2(-25, -51, 50, 11), Color("f0c65a"))
		for i in 6:
			draw_rect(Rect2(-23 + i * 8, -51, 4, 11), Color("2c2a3a"))
		draw_rect(Rect2(-25, -39, 50, 2), Color("ced5de"))
		draw_rect(Rect2(-25, -37, 50, 37), Color("8791a3"))
		draw_rect(Rect2(-20, -36, 40, 36), Color("2c2a3a"))
		for i in 5:                                    # gumene trake
			var lift := roundf(_open * (6.0 + 3.0 * (i % 2)))
			draw_rect(Rect2(-20 + i * 8, -36, 7, 34 - lift), Color("5a6074"))
			draw_rect(Rect2(-20 + i * 8, -36, 1, 34 - lift), Color("7d8598"))
