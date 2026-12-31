class_name FallBook
extends Foe
## Knjiga na ivici police: poslednji otkucaj pred zvono se klati, pa padne. Kad lezi na podu, vise nije opasna.

const PIC := preload("res://assets/day03/fall.png")
const G := 1000.0

var clock: Clockwork
var phase := -1                 # u kojoj fazi pada, -1 na svako zvono
var _home := Vector2.ZERO
var _floor := 0.0
var _state := 0                 # 0 na polici, 1 pada, 2 lezi, 3 nema je
var _vel := 0.0
var _rest := 0.0
var _time := 0.0


## x i y: sredina i donja ivica knjige dok stoji na polici.
func _init(x: float, y: float, c: Clockwork, p := -1) -> void:
	super(x, y)
	clock = c
	phase = p
	_home = Vector2(x, y)
	wide = 24.0
	tall = 26.0
	reach = 60.0
	c.rang.connect(func() -> void:
		if _state == 0 and (phase == -1 or clock.phase == phase):
			_state = 1
			_vel = 0.0)


func _enter_tree() -> void:
	_floor = level.floor_y(_home.x, _home.y)


func falling() -> bool:
	return _state == 1


func about_to_fall() -> bool:
	return _state == 0 and clock.warning() and (phase == -1 or clock.phase != phase)


func touch(p: Jovana) -> void:
	if _state == 1:
		super(p)


func stomped() -> void:
	Sound.play("stomp")
	level.fx.burst(position + Vector2(0, -8), 9, Color("f7f1e2"), 90.0, 200.0)
	_leave()


func _leave() -> void:
	_state = 3
	_rest = 1.0


func tick(delta: float) -> void:
	_time += delta
	match _state:
		1:
			_vel = minf(_vel + G * delta, 420.0)
			position.y += _vel * delta
			if position.y >= _floor:
				position.y = _floor
				_state = 2
				_rest = 0.8
				Sound.play("thud", clampf(1.0 - absf(position.x - level.player.position.x) / 420.0, 0.0, 0.7))
				level.fx.dust(position, 6)
		2:
			_rest -= delta
			if _rest <= 0.0:
				level.fx.burst(position + Vector2(0, -6), 5, Color("f7f1e2"), 40.0, 60.0)
				_leave()
		3:
			_rest -= delta
			if _rest <= 0.0:
				_state = 0
				position = _home
	queue_redraw()


func _draw() -> void:
	match _state:
		0:
			if about_to_fall():
				draw_set_transform(Vector2(roundf(sin(_time * 40.0) * 2.0), 0), sin(_time * 26.0) * 0.16)
			strip(PIC, 40, 0, Vector2(-20, -40))
			draw_set_transform(Vector2.ZERO)
			if about_to_fall():                 # senka na podu: tu ce da padne
				draw_rect(Rect2(-14, _floor - position.y - 3, 28, 3), Color(0.12, 0.1, 0.2, 0.55))
		1:
			strip(PIC, 40, 1 + int(_time * 12.0) % 2, Vector2(-20, -36))
			draw_rect(Rect2(-14, _floor - position.y - 3, 28, 3), Color(0.12, 0.1, 0.2, 0.55))
		2:
			strip(PIC, 40, 3, Vector2(-20, -40))
