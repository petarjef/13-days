class_name Cable
extends Thing
## Sajla izmedju dva krova: ko skoci i uhvati se, klizi do kraja. Skokom se pusta i moze ponovo da se uhvati.

var a := Vector2.ZERO
var b := Vector2.ZERO
var fast := 290.0
var speed := 0.0
var grip := Vector2.ZERO
var _cool := 0.0
var _sing := 0.0
var _time := 0.0


func _init(from: Vector2, to: Vector2, v := 290.0) -> void:
	a = from
	b = to
	fast = v
	position = (a + b) / 2
	reach = absf(b.x - a.x) / 2
	z_index = 7


func height(x: float) -> float:
	var k := clampf((x - a.x) / (b.x - a.x), 0.0, 1.0)
	return lerpf(a.y, b.y, k) + 10.0 * sin(k * PI)


func tick(delta: float) -> void:
	_time += delta
	_cool -= delta
	var p := level.player
	if p.hang == self:
		speed = move_toward(speed, fast, 420.0 * delta)
		grip.x += speed * delta
		grip.y = height(grip.x)
		_sing -= delta
		if _sing <= 0.0:
			_sing = 0.42
			Sound.play("zip", 0.35)
		if Engine.get_physics_frames() % 5 == 0:
			level.fx.burst(grip, 1, Color("fdeab0"), 50.0, 200.0, 1, 0.3)
		if grip.x > b.x - 8.0:
			let_go()
			p.drop(speed)
	queue_redraw()


func let_go() -> void:
	level.player.hang = null
	_cool = 0.22


func touch(p: Jovana) -> void:
	if p.hang or _cool > 0.0 or p.dead or not p.control or p.is_on_floor() or p.velocity.y < -160.0:
		return
	var hand := p.position + Vector2(0, -60)
	if hand.x < a.x or hand.x > b.x - 40.0:
		return
	var y := height(hand.x)
	if absf(hand.y - y) < 13.0 or p.prev_y - 60.0 < y and hand.y >= y:
		p.hang = self
		p.carry = 0.0
		speed = clampf(p.velocity.x, 60.0, fast)
		grip = Vector2(hand.x, y)
		_sing = 0.0
		Sound.play("tick")


func _draw() -> void:
	var n := 24
	var last := a - position
	for i in range(1, n + 1):
		var x := lerpf(a.x, b.x, i / float(n))
		var q := Vector2(x, height(x)) - position
		draw_line(last, q, Color("1e2038"), 4.0)
		draw_line(last, q, Color("b6bfd6"), 2.0)
		last = q
	for e: Vector2 in [a, b]:                       # koturovi na krajevima
		draw_circle(e - position, 5, Color("1e2038"))
		draw_circle(e - position, 4, Color("7d87a6"))
		draw_circle(e - position, 1, Color("e6faff"))
	if level.player.hang == self:
		draw_rect(Rect2(grip - position + Vector2(-5, -5), Vector2(10, 6)), Color("1e2038"))
		draw_rect(Rect2(grip - position + Vector2(-4, -4), Vector2(8, 4)), Color("eab654"))
	elif absf(level.player.position.x - a.x) < 200.0:   # strelica pokazuje gde se hvata
		var at := a - position + Vector2(26, 22 + roundf(sin(_time * 5.0) * 3.0))
		for i in 6:
			draw_rect(Rect2(at.x - i, at.y + i, 1 + i * 2, 1), Color("e8cd97"))
