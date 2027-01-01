class_name Icicle
extends Thing
## Ledenica: zadrhti kad Jovana pridje, padne, razbije se i posle malo ponovo naraste.

const PIC := preload("res://assets/day10/icicle.png")

var _y := 0.0
var _clock := 0.0
var _v := 0.0
var _state := 0                 # 0 visi, 1 drhti, 2 pada, 3 raste


## y je mesto gde visi (gornja ivica).
func _init(x: float, y: float) -> void:
	position = Vector2(x, y)
	_y = y
	z_index = 28


func tick(delta: float) -> void:
	_clock += delta
	queue_redraw()
	var p := level.player
	match _state:
		0:
			var d := position.x - p.position.x
			if absf(d - p.velocity.x * 0.55) < 46.0 and p.position.y > _y and not p.dead:
				_state = 1
				_clock = 0.0
				Sound.play("tick", 0.7)
		1:
			if _clock > 0.38:
				_state = 2
				_v = 60.0
		2:
			_v = minf(_v + 1500.0 * delta, 620.0)
			position.y += _v * delta
			if position.y + 46.0 > minf(level.floor_y(position.x, position.y), Level.BASE + 60.0):
				Sound.play("icecrack", 0.5)
				level.fx.burst(position + Vector2(0, 42), 12, Color("e2f6ff"), 110.0, 280.0, 3, 0.5)
				_state = 3
				_clock = 0.0
				position.y = _y
		3:
			if _clock > 2.4:
				_state = 0


## Drhti ili pada.
func loose() -> bool:
	return _state == 1 or _state == 2


func touch(p: Jovana) -> void:
	if _state == 2 and Rect2(position.x - 5, position.y + 4, 10, 40).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	var k := clampf(_clock / 2.4, 0.15, 1.0) if _state == 3 else 1.0
	var shake := roundf(sin(_clock * 80.0) * 1.6) if _state == 1 else 0.0
	draw_texture_rect_region(PIC, Rect2(-11 + shake, 0, 22, 50.0 * k), Rect2(0, 0, 22, 50))
