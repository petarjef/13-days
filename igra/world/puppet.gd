class_name Puppet
extends Thing
## Senka od Petrovih ruku. Ptica leti izmedju dve tacke i nosi je, a pas dize njusku gore-dole.

const BIRD := preload("res://assets/day07/s_bird.png")
const DOG := preload("res://assets/day07/s_dog.png")

var a := Vector2.ZERO
var b := Vector2.ZERO
var dog := false
var speed := 92.0
var rest := 0.9                 # koliko stoji na kraju
var _k := 0.0
var _dir := 1.0
var _wait := 0.6
var _time := 0.0
var _body := AnimatableBody2D.new()


## a i b su mesto na kome se stoji (sredina), na pocetku i na kraju.
func _init(from: Vector2, to: Vector2, is_dog := false, v := 92.0) -> void:
	a = from
	b = to
	dog = is_dog
	speed = v
	position = a
	z_index = 9
	reach = from.distance_to(to) + 60.0
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = Vector2(72 if dog else 64, 8)
	c.shape = s
	c.one_way_collision = true
	_body.add_child(c)
	_body.top_level = true
	_body.position = a + Vector2(0, 4)
	add_child(_body)


func carries(p: Jovana) -> bool:
	return p.is_on_floor() and absf(p.position.x - position.x) < 44.0 and absf(p.position.y - position.y) < 6.0


func tick(delta: float) -> void:
	_time += delta
	_wait -= delta
	if _wait <= 0.0:
		_k = clampf(_k + _dir * speed * delta / a.distance_to(b), 0.0, 1.0)
		if _k in [0.0, 1.0]:
			_dir = -_dir
			_wait = rest
	position = a.lerp(b, smoothstep(0.0, 1.0, _k))
	_body.global_position = position + Vector2(0, 4)
	queue_redraw()


func _draw() -> void:
	if dog:
		draw_rect(Rect2(-84, 82, 35, 330), Color("33284a"))      # ruka ide do dna
		strip(DOG, 140, 1 if fmod(_time, 1.6) < 0.5 else 0, Vector2(-93, -20))
	else:
		strip(BIRD, 150, [0, 1, 2, 1][int(_time * 7.0) % 4], Vector2(-75, -30), _dir * (b.x - a.x) < 0.0)
