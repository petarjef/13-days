class_name Rolba
extends Thing
## Profesorova rolba puna soli. Led iza nje je gotov. state: hide, stand, drive (ide brzinom speed), sunk (propala u led).

const PIC := preload("res://assets/day10/rolba.png")
const WHEEL := preload("res://assets/day10/tyre.png")

var state := "hide"
var speed := 0.0
var mood := 0
var gap := INF                  # najdalje koliko sme da zaostane za Jovanom
var _time := 0.0
var _hum := 0.0
var _sink := 0.0


func _init() -> void:
	always = true
	z_index = 29


func tick(delta: float) -> void:
	_time += delta
	queue_redraw()
	if state in ["stand", "drive"]:
		_hum -= delta
		if _hum <= 0.0:
			_hum = 0.85
			Sound.play("rolba", clampf(1.0 - absf(level.player.position.x - position.x) / 700.0, 0.1, 0.8))
	if state == "drive":
		position.x += speed * delta
		if gap != INF and position.x < level.player.position.x - gap:
			position.x = level.player.position.x - gap
		if Engine.get_physics_frames() % 3 == 0:    # so leti iza nje
			level.fx.burst(position + Vector2(-96, -60), 2, Color.WHITE, 80.0, 260.0, 2, 0.6)
	elif state == "sunk":
		_sink = minf(_sink + 60.0 * delta, 74.0)


func front() -> float:
	return position.x + 104.0


func touch(p: Jovana) -> void:
	if state == "drive" and Rect2(position.x - 96, position.y - 72, 196, 72).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	if state == "hide":
		return
	var bump := roundf(sin(_time * 26.0)) if state != "sunk" else 0.0
	var o := Vector2(-108, -160 + bump + _sink)
	strip(PIC, 216, mood, o)
	if state != "sunk" or _sink < 30.0:
		for x: float in [38.0, 150.0]:
			draw_set_transform(Vector2(o.x + x + 11, _sink - 21), _time * speed / 20.0)
			draw_texture(WHEEL, Vector2(-22, -22))
		draw_set_transform(Vector2.ZERO)
