class_name Shutter
extends Thing
## Roletna preko prolaza. Dize se tek kad Jovana neko vreme stoji blizu; sat iznad odbrojava.

const PIC := preload("res://assets/day05/shutter.png")
const BOX := preload("res://assets/day05/shutter_box.png")

signal opened

var wait := 3.0
var charge := 0.0
var open := 0.0
var locked := false             # ne otvara se dok se ne otkljuca (bos)
var _body := StaticBody2D.new()


func _init(x: float, seconds: float, y := Level.BASE) -> void:
	position = Vector2(x, y)
	wait = seconds
	z_index = 7
	reach = 200.0
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(20, 236)
	c.shape = s
	c.position = Vector2(0, -118)
	_body.add_child(c)
	add_child(_body)


func tick(delta: float) -> void:
	var p := level.player
	if open > 0.0:
		open = minf(open + delta * 1.9, 1.0)
		_body.process_mode = PROCESS_MODE_DISABLED if open > 0.45 else PROCESS_MODE_INHERIT
	elif not locked and absf(p.position.x - position.x) < 150.0 and absf(p.position.y - position.y) < 120.0:
		var before := ceili(wait - charge)
		charge += delta
		if ceili(wait - charge) != before:
			Sound.play("tick")
		if charge >= wait:
			release()
	queue_redraw()


func release() -> void:
	open = 0.01
	Sound.play("shutter")
	opened.emit()


func _draw() -> void:
	var h := roundf(236.0 * (1.0 - open * 0.93))
	draw_texture_rect_region(PIC, Rect2(-12, -236, 24, h), Rect2(0, 236 - h, 24, h))
	draw_set_transform(Vector2(-32, -236), 0.0, Vector2(2, 2))
	draw_texture(BOX, Vector2.ZERO)
	var n := maxi(ceili(wait - charge), 0)
	Art.text(self, 16, 17, "OPEN" if open > 0.0 else "--" if locked else str(n), Color("a9e08a") if open > 0.0 else Color("f0855f"), true, 1)
	draw_set_transform(Vector2.ZERO)
