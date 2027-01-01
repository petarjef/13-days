class_name Armour
extends Thing
## Oklop u galeriji. Kad mu se Jovana priblizi, zasvetli mu pogled, podigne helebardu i spusti je na tu stranu.

const PIC := preload("res://assets/day12/armour.png")
const AXE := preload("res://assets/day12/halberd.png")
const LIFT := 0.6
const GRIP := Vector2(0, -56)

var _state := "calm"            # calm, lift, chop, back
var _clock := 0.0
var _dir := -1.0
var _angle := 0.0               # 0 je uspravno, pozitivno je na stranu na koju udara


func _init(x: float) -> void:
	position = Vector2(x, Level.BASE)
	z_index = 23


func tick(delta: float) -> void:
	_clock += delta
	match _state:
		"calm":
			_angle = 0.0
			var d := level.player.position.x - position.x
			if _clock > 0.5 and absf(d) < 104.0 and absf(d) > 8.0 and not level.player.dead:
				_dir = signf(d)
				_go("lift")
				Sound.play("creak", 0.8)
		"lift":
			_angle = -0.35 * minf(_clock / 0.3, 1.0) + (sin(_clock * 60.0) * 0.03 if _clock > 0.3 else 0.0)
			if _clock > LIFT:
				_go("chop")
				Sound.play("swish")
		"chop":
			var before := _angle
			_angle = minf(-0.35 + _clock * 17.0, 1.95)
			if before < 1.95 and _angle >= 1.95:
				Sound.play("clang", 0.8)
				level.shake(2.0, 0.15)
				level.fx.burst(position + _tip(74.0), 8, Color("fff2b0"), 110.0, 260.0, 2, 0.4)
			if _clock > 0.7:
				_go("back")
		"back":
			_angle = lerpf(1.95, 0.0, minf(_clock / 0.7, 1.0))
			if _clock > 1.3:
				_go("calm")
	queue_redraw()


func _go(to: String) -> void:
	_state = to
	_clock = 0.0


func _tip(far: float) -> Vector2:
	return GRIP + Vector2(sin(_angle) * _dir, -cos(_angle)) * far


func touch(p: Jovana) -> void:
	if _state != "chop" or _clock > 0.45:
		return
	var r := p.rect().grow(-2.0)
	for far: float in [34.0, 46.0, 58.0, 70.0]:
		if r.has_point(position + _tip(far)):
			level.lose()
			return


func _draw() -> void:
	strip(PIC, 64, 0 if _state == "calm" else 1, Vector2(-32, -111), _dir > 0.0)
	draw_set_transform(GRIP + Vector2(_dir * 2.0 if _state != "calm" else -18.0, 0), _angle * _dir, Vector2(_dir, 1))
	draw_texture(AXE, Vector2(-15, -76))
	draw_set_transform(Vector2.ZERO)
