class_name Glimpse
extends Thing
## Platforma koja postoji samo kad je (ne) gleda kroz naocare.
## needs = true: zvezdana, tu je samo sa naocarima. needs = false: bez naocara lici na most i drzi, a sa njima se vidi da je to ves.

var needs := true
var width := 64.0
var pic: Texture2D
var soft: Texture2D
var _body := StaticBody2D.new()
var _shape := CollisionShape2D.new()
var _alpha := 0.0
var _time := 0.0


func _init(x: float, y: float, w: float, with_glasses: bool, line := "") -> void:
	position = Vector2(x + w / 2, y)
	width = w
	needs = with_glasses
	z_index = 6
	reach = w / 2
	_time = x * 0.013
	if line:
		pic = load("res://assets/day06/%s.png" % line)
		soft = load("res://assets/day06/%s_blur.png" % line)
	var r := RectangleShape2D.new()
	r.size = Vector2(w - 2, 8)
	_shape.shape = r
	_shape.position = Vector2(0, 4)
	_shape.one_way_collision = true
	_body.add_child(_shape)
	add_child(_body)


func here() -> bool:
	return level.get("specs") == needs


func tick(delta: float) -> void:
	_time += delta
	_shape.disabled = not here()
	_alpha = move_toward(_alpha, 1.0 if here() else 0.0, delta * 9.0)
	queue_redraw()


func _draw() -> void:
	if needs:
		_stars()
		return
	var at := Vector2(-width / 2 - 12, -12)
	if _alpha < 1.0:
		draw_texture(pic, at + Vector2(0, roundf(sin(_time * 1.3) * 1.0)), Color(1, 1, 1, 1.0 - _alpha))
	if _alpha > 0.0:
		draw_texture(soft, at, Color(1, 1, 1, _alpha))


func _stars() -> void:
	var x0 := -width / 2
	if _alpha <= 0.0:                               # jedva vidljiv treptaj, da se zna da tu necega ima
		var k := sin(_time * 2.1)
		if k > 0.2:
			draw_rect(Rect2(x0 + 4, 3, 1, 1), Color(0.9, 0.97, 1.0, k * 0.5))
		if k < -0.3:
			draw_rect(Rect2(-x0 - 5, 3, 1, 1), Color(0.9, 0.97, 1.0, -k * 0.5))
		return
	var c := Color("9fd8f2")
	draw_rect(Rect2(x0 + 2, 1, width - 4, 8), Color(c, 0.20 * _alpha))
	draw_rect(Rect2(x0 + 2, 0, width - 4, 2), Color(Color("e6faff"), _alpha))
	for i in int(width / 8.0):                      # isprekidana donja ivica
		draw_rect(Rect2(x0 + 4 + i * 8, 8, 5, 1), Color(c, 0.75 * _alpha))
	var n := int(width / 32.0) + 1
	for i in n:                                     # zvezde na uglovima i izmedju
		var p := Vector2(roundf(lerpf(x0 + 3, -x0 - 3, i / float(n - 1))), 4)
		var r := 3.0 + roundf(sin(_time * 3.0 + i * 2.0))
		draw_rect(Rect2(p.x - r, p.y, r * 2 + 1, 1), Color(1, 1, 1, _alpha))
		draw_rect(Rect2(p.x, p.y - r, 1, r * 2 + 1), Color(1, 1, 1, _alpha))
		draw_rect(Rect2(p.x - 1, p.y - 1, 3, 3), Color(1, 1, 1, _alpha))
