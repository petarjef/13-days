class_name PopBook
extends Thing
## Velika knjiga koja na zvono izadje iz police i tada je platforma. Crvene i plave se smenjuju.
## Stara se jos malo drzi i trese posle zvona, da stigne da predje na novu.

const PICS: Array[Texture2D] = [preload("res://assets/day03/pop_red.png"), preload("res://assets/day03/pop_blue.png")]
const GRACE := 0.65
const WIDE := 96.0

var clock: Clockwork
var phase := 0
var out := false
var _k := 0.0                   # 0 u polici, 1 napolju
var _time := 0.0
var _shape := CollisionShape2D.new()


## x i y su gornji levi ugao.
func _init(x: float, y: float, p: int, c: Clockwork) -> void:
	clock = c
	phase = p
	position = Vector2(x, y)
	z_index = 22
	reach = 100.0
	var s := RectangleShape2D.new()
	s.size = Vector2(WIDE - 2, 8)
	_shape.shape = s
	_shape.one_way_collision = true
	_shape.position = Vector2(WIDE / 2, 4)
	var b := StaticBody2D.new()
	b.add_child(_shape)
	add_child(b)


func leaving() -> bool:
	return out and clock.phase != phase


func tick(delta: float) -> void:
	_time += delta
	out = clock.phase == phase or clock.since_ring < GRACE
	_k = move_toward(_k, 1.0 if out else 0.0, delta * 11.0)
	if _shape.disabled == out:
		_shape.set_deferred("disabled", not out)
	queue_redraw()


func _draw() -> void:
	var at := Vector2.ZERO
	if leaving() or not out and clock.warning():
		at.x = roundf(sin(_time * 60.0))
	strip(PICS[phase], 96, 0 if _k < 0.25 else 1 if _k < 0.9 else 2, at)
	if not out and clock.warning():             # pred zvono se rupa osvetli
		draw_rect(Rect2(2 + at.x, 5, 92, 17), Color(1.0, 0.93, 0.7, 0.28 + 0.2 * sin(_time * 24.0)))
