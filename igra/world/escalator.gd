class_name Escalator
extends Thing
## Pokretne stepenice ili ravna traka: nosi od a ka b (brzina ispod nule: od b ka a). a je levi kraj.

var speed := 60.0
var a := Vector2.ZERO
var b := Vector2.ZERO
var _s := 0.0
var _time := 0.0


func _init(from: Vector2, to: Vector2, v: float) -> void:
	a = from
	b = to
	speed = v
	position = (a + b) / 2
	reach = (b.x - a.x) / 2
	z_index = 5


func _ready() -> void:
	var body := StaticBody2D.new()
	var c := CollisionPolygon2D.new()
	c.polygon = PackedVector2Array([a - position, b - position, b - position + Vector2(0, 12), a - position + Vector2(0, 12)])
	c.one_way_collision = true
	body.add_child(c)
	body.constant_linear_velocity = (b - a).normalized() * speed
	add_child(body)


## Visina povrsine na mestu x (u svetu), INF van nje.
func height(x: float) -> float:
	return lerpf(a.y, b.y, (x - a.x) / (b.x - a.x)) if x >= a.x and x <= b.x else INF


func tick(delta: float) -> void:
	_time += delta
	_s = fposmod(_s + speed * (b.x - a.x) / a.distance_to(b) * delta, 16.0)
	queue_redraw()


func _draw() -> void:
	var p := a - position
	var q := b - position
	if absf(a.y - b.y) < 1.0:
		_belt(p, q)
		return
	var k := (q.y - p.y) / (q.x - p.x)
	var up := Vector2(0, -30)
	draw_colored_polygon(PackedVector2Array([p, q, q + up, p + up]), Color(0.72, 0.84, 0.92, 0.28))
	for i in range(1, 8):
		var at := p.lerp(q, i / 8.0)
		draw_rect(Rect2(at.x, at.y - 30, 2, 30), Color("9aa3b3"))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, 4), q + Vector2(0, 4), q + Vector2(0, 20), p + Vector2(0, 20)]), Color("6d7588"))
	draw_line(p + Vector2(0, 20), q + Vector2(0, 20), Art.INK, 1.0)
	var x := p.x + _s - 16.0
	while x < q.x:
		var x0 := maxf(x, p.x)
		var x1 := minf(x + 16.0, q.x)
		var y := roundf(p.y + (x + 8.0 - p.x) * k)
		if x1 > x0:
			draw_rect(Rect2(x0, y, x1 - x0, 10), Color("474d60"))
			draw_rect(Rect2(x0, y, x1 - x0, 3), Color("ced5de"))
			draw_rect(Rect2(x0, y, x1 - x0, 1), Art.INK)
			draw_rect(Rect2(x0 if k < 0.0 else x1 - 2, y + 1, 2, 2), Color("f0c65a"))
		x += 16.0
	for side: Vector2 in [Vector2(0, -31), Vector2(0, -28)]:
		draw_line(p + side, q + side, Art.INK, 1.0)
	draw_line(p + Vector2(0, -30), q + Vector2(0, -30), Color("b05058"), 2.0)


func _belt(p: Vector2, q: Vector2) -> void:
	var w := q.x - p.x
	draw_rect(Rect2(p.x, p.y, w, 14), Art.INK)
	draw_rect(Rect2(p.x + 1, p.y + 1, w - 2, 4), Color("6d7588"))
	draw_rect(Rect2(p.x + 1, p.y + 5, w - 2, 8), Color("474d60"))
	var x := p.x + _s
	while x < q.x - 3:
		draw_rect(Rect2(maxf(x, p.x + 1), p.y + 1, 3, 4), Color("ced5de"))
		x += 16.0
	var d := signf(speed)
	for i in int(w / 48.0) + 1:                     # strelice pokazuju kuda vuce
		var c := p.x + fposmod(24 + i * 48 + _time * speed * 0.5, w)
		if c > p.x + 7 and c < q.x - 7:
			for j in 3:
				draw_rect(Rect2(c - d * j, p.y + 9 - j, 2, 1 + j * 2), Color("f0c65a"))
