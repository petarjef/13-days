class_name Brolly
extends Thing
## Ljut kisobran: lebdi otvoren iznad Jovane, zatvori se i zaleti nadole kao strela. Otvoren je trambolina, a zaboden moze da se zgazi.

const PIC := preload("res://assets/day09/brolly.png")

var state := "float"            # float, aim, dive, stuck, rise, gone
var from := 0.0
var to := 0.0
var _home := 0.0
var _clock := 0.0
var _time := 0.0
var _dip := 0.0


## Lebdi na visini y izmedju a i b (pikseli).
func _init(x: float, y: float, a: float, b: float) -> void:
	position = Vector2(x, y)
	_home = y
	from = a
	to = b
	reach = (b - a) / 2
	z_index = 28


func tick(delta: float) -> void:
	_time += delta
	_clock += delta
	_dip = move_toward(_dip, 0.0, 60.0 * delta)
	var p := level.player
	queue_redraw()
	match state:
		"float":
			var d := p.position.x - position.x
			position.y = _home + roundf(sin(_time * 2.4) * 4.0) + _dip
			if absf(d) < 340.0 and not p.dead:
				position.x = clampf(move_toward(position.x, p.position.x, 92.0 * delta), from, to)
				if _clock > 1.3 and absf(d) < 16.0 and p.position.y > position.y + 40.0:
					_go("aim")
					Sound.play("tick", 0.8)
		"aim":
			if _clock > 0.55:
				_go("dive")
				Sound.play("swish", 0.8)
		"dive":
			position.y += 640.0 * delta
			var fy := minf(level.floor_y(position.x, position.y - 30.0), Level.BASE + 34.0)
			if position.y + 30.0 >= fy:
				position.y = fy - 30.0
				_go("stuck")
				Sound.play("thud", 0.7)
				level.fx.burst(Vector2(position.x, fy), 8, Color("9fcbe2"), 90.0, 260.0, 2, 0.4)
		"stuck":
			if _clock > 1.25:
				_go("rise")
				Sound.play("flap", 0.4)
		"rise":
			position.y = move_toward(position.y, _home, 170.0 * delta)
			if position.y == _home:
				_go("float")
		"gone":
			position.y -= 130.0 * delta
			if _clock > 1.2:
				gone = true


func _go(s: String) -> void:
	state = s
	_clock = 0.0


func touch(p: Jovana) -> void:
	var r := p.rect()
	match state:
		"float", "rise":
			if p.velocity.y > 0.0 and p.prev_y <= position.y - 10.0 and Rect2(position.x - 31, position.y - 28, 62, 20).intersects(r):
				p.position.y = position.y - 28.0
				p.bounce(true)
				_dip = 16.0
				Sound.play("boing", 0.7)
		"dive":
			if Rect2(position.x - 7, position.y - 22, 14, 56).intersects(r):
				level.lose()
		"stuck":
			if p.velocity.y > 0.0 and p.prev_y <= position.y - 14.0 and Rect2(position.x - 12, position.y - 28, 24, 30).intersects(r):
				p.position.y = position.y - 28.0
				p.bounce()
				_go("gone")
				Sound.play("stomp")
				level.fx.burst(position, 10, Color("d8574f"), 100.0, 200.0, 3, 0.6)


func _draw() -> void:
	var f := int(_time * 4.0) % 2
	var off := Vector2(-34, -36)
	match state:
		"aim":
			f = 2
			off.x += roundf(sin(_time * 60.0) * 2.0)
		"dive":
			f = 2
		"stuck":
			f = 3
		"gone":
			f = 4
	strip(PIC, 68, f, off, false, Color(1, 1, 1, 1.0 - clampf(_clock - 0.6, 0.0, 0.6) / 0.6 if state == "gone" else 1.0))
