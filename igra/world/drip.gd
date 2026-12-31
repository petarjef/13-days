class_name Drip
extends Thing
## Slavina iz plafona: kap se napuni, pa padne do poda. Kap je vrela.

const SPOUT := preload("res://assets/day07/spout.png")
const DROP := preload("res://assets/day07/drop.png")
const FILL := 0.6

var period := 1.7
var _t := 0.0
var _floor := 0.0
var _splash := 0.0


## at je dno slavine, down visina poda, phase pomak u ritmu.
func _init(at: Vector2, down: float, every := 1.7, phase := 0.0) -> void:
	position = at
	_floor = down
	period = every
	_t = phase
	z_index = 28


## Gde je kap (y u svetu), INF ako je nema.
func drop_y(t: float) -> float:
	if t < FILL:
		return INF
	var y := position.y + 700.0 * (t - FILL) * (t - FILL) * 0.62 + 60.0 * (t - FILL)
	return y if y < _floor else INF


func tick(delta: float) -> void:
	var was := drop_y(_t)
	_t = fposmod(_t + delta, period)
	_splash = maxf(_splash - delta, 0.0)
	if was != INF and drop_y(_t) == INF:
		_splash = 0.18
		level.fx.burst(Vector2(position.x, _floor - 2), 6, Color("c08850"), 70.0, 260.0, 2, 0.4)
		if absf(position.x - level.player.position.x) < 260.0:
			Sound.play("drip", 0.35)
	queue_redraw()


func touch(p: Jovana) -> void:
	var y := drop_y(_t)
	if y != INF and Rect2(position.x - 4, y - 12, 8, 14).intersects(p.rect().grow_individual(-1, -3, -1, -2)):
		level.lose()


func _draw() -> void:
	draw_texture(SPOUT, Vector2(-22, -30))
	if _t < FILL:
		var k := _t / FILL
		draw_rect(Rect2(-1 - roundf(k * 2), -2, 3 + roundf(k * 4), roundf(1 + k * 7)), Color("9a6240"))
	var y := drop_y(_t)
	if y != INF:
		draw_texture(DROP, Vector2(-6, roundf(y - position.y) - 16))
	if _splash > 0.0:
		draw_rect(Rect2(-9, _floor - position.y - 3, 18, 2), Color("c08850"))
