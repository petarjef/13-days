class_name Rain
extends Node2D
## Kisa preko cele slike. amount: 0 nema je, 1 pljusak. slant: koliko je vetar nosi u stranu.
## Mesto svake kapi zavisi samo od vremena, pa nema sta da se pamti.

var amount := 0.0
var slant := -0.25
## Sneg umesto kise (kraj 9. dana i 10. dan).
var snow := 0.0
var level: Level
var _time := 0.0
var _hum := 0.0


func _init(l: Level) -> void:
	level = l
	z_index = 42


func _process(delta: float) -> void:
	_time += delta
	visible = amount > 0.01 or snow > 0.01
	if visible:
		queue_redraw()
	if amount > 0.01:
		_hum -= delta
		if _hum <= 0.0 and not level.over:
			_hum = 1.45
			Sound.play("rain", 0.5 * amount)


func _draw() -> void:
	var v := level.view
	for i in int(70 * snow):
		var big := i % 4 == 0
		var fy := fposmod(i * 61.3 + _time * (46.0 if big else 30.0), v.size.y + 20.0) - 10.0
		var fx := fposmod(i * 89.7 + sin(_time * 0.9 + i) * 14.0 - _time * 9.0 - v.position.x * (1.0 if big else 0.6), v.size.x + 10.0) - 5.0
		draw_rect(Rect2((v.position + Vector2(fx, fy)).round(), Vector2(2, 2) if big else Vector2.ONE), Color(1, 1, 1, 0.9 if big else 0.65))
	var n := int(150 * amount)
	for i in n:
		var near := i % 3 == 0
		var speed := 620.0 if near else 430.0
		var y := fposmod(i * 53.7 + _time * speed, v.size.y + 40.0) - 20.0
		var x := fposmod(i * 97.3 + y * slant - v.position.x * (1.0 if near else 0.7) + int((i * 53.7 + _time * speed) / (v.size.y + 40.0)) * 61.0, v.size.x + 20.0) - 10.0
		var long := 13.0 if near else 8.0
		draw_line(v.position + Vector2(x, y), v.position + Vector2(x + long * slant, y + long), Color(0.78, 0.87, 1.0, 0.55 if near else 0.3), 1.0)
