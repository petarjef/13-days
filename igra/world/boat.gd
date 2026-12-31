class_name Boat
extends Thing
## Camac kojim vesla Petar. Krene tek kad ona udje, saceka je ako zaostane, i stane kod mola.

const BACK := preload("res://assets/day04/boat_back.png")
const HULL := preload("res://assets/day04/boat_front.png")
const ROW := preload("res://assets/petar/row.png")
const HALF := 118.0
const DECK := 20.0              # koliko je dno za stajanje iznad vode
const SPEED := 94.0
const SEAT := -78.0             # gde sedi Petar

var on := false
var goal := 0.0                 # gde staje
var slow := 1.0
var speed := 0.0
var petar := true
var duck := 0.0                 # koliko se sagnuo ispod mosta
var ducking := false
var lost_her := false           # stoji i ceka je
var anchor := Node2D.new()      # odavde Petar prica
var _front := Node2D.new()
var _time := 0.0
var _stroke := 0.0
var _body := AnimatableBody2D.new()


func _init(x: float) -> void:
	position = Vector2(x, Lake.TOP)
	z_index = 26
	always = true
	_front.z_index = 6                              # ispred nje: 26 + 6 = 32
	_front.draw.connect(_draw_front)
	add_child(_front)
	anchor.position = Vector2(SEAT + 6, 0)
	add_child(anchor)
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(HALF * 2 - 24, 8)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	_body.position = position + Vector2(0, 4 - DECK)
	add_child(_body)


func aboard(p: Jovana) -> bool:
	return p.is_on_floor() and absf(p.position.x - position.x) < HALF and absf(p.position.y - (position.y - DECK)) < 6.0


func arrived() -> bool:
	return position.x >= goal - 0.5


func tick(delta: float) -> void:
	_time += delta
	var p := level.player
	lost_her = on and p.position.x < position.x - HALF - 14.0
	var want := SPEED * slow if on and not lost_her and not arrived() else 0.0
	speed = move_toward(speed, want, (60.0 if want > speed else 170.0) * delta)
	if goal - position.x < 60.0:
		speed = minf(speed, maxf(goal - position.x, 6.0) * 1.5)
	position.x = minf(position.x + speed * delta, goal)
	duck = move_toward(duck, 26.0 if ducking else 0.0, 120.0 * delta)
	if speed > 8.0:
		var was := int(_stroke)
		_stroke += delta * 4.2 * speed / SPEED
		if int(_stroke) != was and int(_stroke) % 4 == 1:
			Sound.play("paddle", 0.4)
	_body.global_position = position + Vector2(0, 4 - DECK)
	queue_redraw()
	_front.queue_redraw()


func _bob() -> float:
	return roundf(sin(_time * 2.0) * 0.8)


func _draw() -> void:
	draw_texture(BACK, Vector2(-HALF, -37 + _bob()))
	if petar:
		var f := int(_stroke) % 4 if speed > 8.0 else 0
		strip(ROW, 96, f, Vector2(SEAT - 22, -99 + _bob() + roundf(duck)))


func _draw_front() -> void:
	_front.draw_texture(HULL, Vector2(-HALF, -35 + _bob()))
	for i in 9:                                     # pena uz trup
		var x := -96.0 + i * 24.0
		_front.draw_rect(Rect2(x + roundf(sin(_time * 3.0 + i * 1.3) * 3.0), 3 + i % 2 * 2, 14, 1), Color("e9f6f6"))
	if speed > 30.0:
		for i in 3:
			_front.draw_rect(Rect2(-HALF - 8 - i * 14 - fposmod(_time * 30.0, 10.0), 2 + i * 2, 10, 1), Color("e9f6f6", 0.8 - i * 0.2))
