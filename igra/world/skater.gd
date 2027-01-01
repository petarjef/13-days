class_name Skater
extends Petar
## Petar na klizaljkama. follow: klizi tacno njenim putem, malo iza nje (i skace gde je ona skocila).
## Inace radi sta mu nivo kaze: stoji, ide do goal, skace (hop) ili vrti Jovanu oko sebe (spin).

signal released(well: bool)

const SHEET := preload("res://assets/day10/petar.png")
const LATE := 17                # koliko koraka kasni za njom
const TURN := 46.0              # poluprecnik kruga kad je vrti

var follow := false
var pace := 300.0               # kojom brzinom ide do goal
var spin := false
var holding := false            # drze se za ruke
var fling := Vector2(500, -900)
var _trail: Array[Vector3] = []
var _jump_v := 0.0
var _floor_y := 0.0
var _phi := 0.0
var _rate := 0.0
var _air := false


func _init(x: float, y := Level.BASE) -> void:
	super(x, y)
	_floor_y = y


## Skoci u mestu.
func hop(v := -560.0) -> void:
	if not _air:
		_air = true
		_floor_y = position.y
		_jump_v = v
		Sound.play("jump", 0.4)


func start_follow() -> void:
	follow = true
	goal = INF
	_trail.clear()


func stay() -> void:
	follow = false
	_trail.clear()
	if level.floor_y(position.x, position.y) != INF:
		position.y = level.floor_y(position.x, position.y)


## Uhvati je za ruku i zavrti. Skok je pusta: dok leti nadesno, baci je daleko.
func begin_spin() -> void:
	follow = false
	spin = true
	_phi = PI
	_rate = 3.0
	level.player.control = false
	level.player.stop()
	Sound.play("gust", 0.5)


## Da li bi je sada bacio preko pukotine.
func good() -> bool:
	return cos(_phi) > 0.25


func tick(delta: float) -> void:
	var p := level.player
	if spin:
		_time += delta
		_spin_step(p, delta)
		queue_redraw()
		return
	if _air:
		_jump_v += (1578.0 if _jump_v < 0.0 else 2800.0) * delta
		position.y += _jump_v * delta
		if position.y >= _floor_y:
			position.y = _floor_y
			_air = false
	if follow:
		if _trail.is_empty() or Vector2(_trail[-1].x, _trail[-1].y).distance_to(p.position) > 0.6:
			_trail.append(Vector3(p.position.x, p.position.y, 1.0 if p.is_on_floor() else 0.0))
		if _trail.size() > LATE:
			var q: Vector3 = _trail.pop_front()
			if absf(q.x - position.x) > 0.3:
				flip = q.x < position.x
			var far := position.distance_to(Vector2(q.x, q.y))    # kad zaostane, stigne je, ali ne u jednom skoku
			position = position.move_toward(Vector2(q.x, q.y), (1100.0 if far < 40.0 else 560.0) * delta)
			_air = q.z == 0.0
			if not _air:
				_floor_y = position.y
		_time += delta
		queue_redraw()
		return
	_time += delta
	if goal != INF:
		flip = goal < position.x
		position.x = move_toward(position.x, goal, pace * delta)
		if is_equal_approx(position.x, goal):
			goal = INF
	queue_redraw()


func _spin_step(p: Jovana, delta: float) -> void:
	_rate = minf(_rate + 5.0 * delta, 10.5)
	_phi = fposmod(_phi + _rate * delta, TAU)
	p.position = position + Vector2(cos(_phi) * TURN, sin(_phi) * 5.0 - 3.0)
	p.velocity = Vector2.ZERO
	p.facing = 1 if sin(_phi) < 0.0 else -1
	p.z_index = 30 if sin(_phi) > 0.0 else 27
	if Engine.get_physics_frames() % 4 == 0:
		level.fx.burst(p.position, 1, Color.WHITE, 50.0, 160.0, 2, 0.35)
	if Input.is_action_just_pressed("jump") and _rate > 4.5:
		spin = false
		var well := good()
		p.z_index = 30
		p.control = true
		p.position = position + Vector2(TURN * signf(cos(_phi)), -4)
		p.throw(fling if well else Vector2(-170, -250))
		Sound.play("cape")
		Sound.play("jump")
		released.emit(well)


func _draw() -> void:
	var blink := fmod(_time, 3.4) > 3.25
	var f := 1 if blink else 0
	if _air:
		f = 7
	elif spin:
		f = [2, 0, 2, 0][int(_phi / TAU * 4.0) % 4]
		flip = _phi > PI
	elif goal != INF or follow and not _trail.is_empty() and absf(level.player.velocity.x) > 30.0:
		f = 6 + int(_time * 4.5) % 4
	elif waving:
		f = 4 + int(_time * 5.0) % 2
	elif front:
		f = 3 if blink else 2
	strip(SHEET, 48, f, Vector2(-24, -75), flip and not front and not waving)
	if spin:                                        # ruke i strelica kuda bi odletela
		var hand := level.player.position - position + Vector2(0, -34)
		draw_line(Vector2(0, -38), hand, Color("1c1826"), 6.0)
		draw_line(Vector2(0, -38), hand, Color("2a3a6a"), 4.0)
		draw_circle(hand, 3.0, Color("eec0a0"))
		if good() and _rate > 4.5:
			for i in 3:
				var x := 66.0 + i * 15.0
				for j in 6:
					draw_rect(Rect2(x + j, -62 - i * 12 - 6 + j, 2, 12 - j * 2), Color("f8dd8b"))
	elif holding:
		var to := level.player.position - position + Vector2(0, -30)
		draw_line(Vector2(0, -32), to, Color("1c1826"), 5.0)
		draw_line(Vector2(0, -32), to, Color("2a3a6a"), 3.0)
