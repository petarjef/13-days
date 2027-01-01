class_name Penguin
extends Foe
## Pingvin koji klizi na stomaku levo-desno. Skokom se zgazi.

const PIC := preload("res://assets/day10/penguin.png")

var from := 0.0
var to := 0.0
var speed := 130.0
var dir := -1.0
var _clock := 0.0
var _turn := 0.0


func _init(x: float, y: float, a: float, b: float, v := 130.0) -> void:
	super(x, y)
	from = a
	to = b
	speed = v
	wide = 38.0
	tall = 24.0


func move(delta: float) -> void:
	_clock += delta
	if _turn > 0.0:                                 # na kraju ustane, okrene se, pa opet na stomak
		_turn -= delta
		if _turn <= 0.0 and absf(level.player.position.x - position.x) < 320.0:
			Sound.play("squeak", 0.35)
		return
	position.x += dir * speed * delta
	if position.x <= from and dir < 0.0 or position.x >= to and dir > 0.0:
		dir = -dir
		_turn = 0.55
	if Engine.get_physics_frames() % 7 == 0:
		level.fx.burst(position + Vector2(-dir * 18.0, -2), 1, Color.WHITE, 40.0, 160.0, 2, 0.3)


## Kojom brzinom klizi (0 dok se okrece).
func going() -> float:
	return 0.0 if _turn > 0.0 else dir * speed


func stomped() -> void:
	super()
	Sound.play("squeak", 0.7)


func _draw() -> void:
	var f := 3 if beaten > 0.0 else 2 if _turn > 0.0 else int(_clock * 7.0) % 2
	strip(PIC, 56, f, Vector2(-28, -41), dir < 0.0, Color(1, 1, 1, clampf(beaten / 0.3, 0.0, 1.0) if beaten > 0.0 else 1.0))
