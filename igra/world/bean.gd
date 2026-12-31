class_name Bean
extends Foe
## Zrno kafe koje pada sa vrha. Row ih pusta jedno po jedno i pre toga pokaze gde ce.

const PIC := preload("res://assets/day07/bean.png")

var _time := 0.0


func _init(at: Vector2) -> void:
	super(at.x, at.y)
	wide = 22.0
	tall = 20.0
	always = true


func move(delta: float) -> void:
	_time += delta
	position.y += 205.0 * delta
	if position.y > level.view.end.y + 60.0:
		gone = true


func _draw() -> void:
	strip(PIC, 28, 0 if beaten > 0.0 else int(_time * 9.0) % 4, Vector2(-14, -24), false, Color(1, 1, 1, clampf(beaten * 3.0, 0.0, 1.0) if beaten > 0.0 else 1.0))


class Row extends Thing:
	const WARN := 0.75
	var on := false
	var xs: Array[float] = []
	var period := 1.7
	var _t := 0.0
	var _i := 0

	func _init(list: Array[float], every: float) -> void:
		xs = list
		period = every
		always = true
		z_index = 29

	func tick(delta: float) -> void:
		if on:
			_t += delta
			if _t > period:
				_t = 0.0
				level.add_thing(Bean.new(Vector2(xs[_i], level.view.position.y - 6)))
				_i = (_i + 1) % xs.size()
		queue_redraw()

	func _draw() -> void:
		if not on or _t < period - WARN or int(_t * 12.0) % 2 == 0:
			return
		var at := Vector2(xs[_i], level.view.position.y + 14) - position
		for i in 6:                                 # strelica nadole na vrhu slike
			draw_rect(Rect2(at.x - 7 + i, at.y + i, 14 - i * 2, 1), Color("ee6a5f"))
		draw_rect(Rect2(at.x - 3, at.y - 7, 6, 7), Color("ee6a5f"))
