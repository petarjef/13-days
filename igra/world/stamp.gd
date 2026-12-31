class_name Stamp
extends Foe
## Pecat: cucne, skoci ka Jovani i lupi o zemlju. Pre svakog skoka se vidi da ce da skoci.

const PIC := preload("res://assets/day01/stamp.png")
const JUMP := -430.0
const G := 1300.0

var from := 0.0
var to := 0.0
var floor_level := 0.0
var _state := 0                 # 0 stoji, 1 cucne, 2 u vazduhu
var _clock := 0.6
var _vel := Vector2.ZERO


func _init(x: float, a: float, b: float, y := Level.BASE) -> void:
	super(x, y)
	from = a
	to = b
	floor_level = y
	wide = 30.0
	tall = 40.0


func move(delta: float) -> void:
	_clock -= delta
	match _state:
		0:
			if _clock <= 0.0:
				_state = 1
				_clock = 0.4
		1:
			if _clock <= 0.0:
				_state = 2
				var aim := clampf(level.player.position.x, from, to) - position.x
				_vel = Vector2(clampf(aim, -62.0, 62.0) / 0.66, JUMP)
				Sound.play("hop", _loud())
		2:
			_vel.y += G * delta
			position += _vel * delta
			position.x = clampf(position.x, from, to)
			if position.y >= floor_level:
				position.y = floor_level
				_state = 0
				_clock = 0.95
				Sound.play("land", _loud())
				level.fx.burst(position, 8, Color("c43c34"), 70.0, 220.0)


func _loud() -> float:
	return clampf(1.0 - absf(position.x - level.player.position.x) / 420.0, 0.0, 0.8)


func _draw() -> void:
	strip(PIC, 40, 3 if beaten > 0.0 else _state, Vector2(-20, -46))
