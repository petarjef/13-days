class_name Dominoes
extends Thing
## Red polica koje padaju jedna za drugom i jure Jovanu ka izlazu. Ceka je ako kasni, a pozuri ako je daleko.

signal stopped

const PIC := preload("res://assets/day03/domino.png")
const LONG := 170.0             # na kom putu jedna polica padne do kraja
const LIE := 1.42               # koliko se nagne dok ne legne

var on := false
var front := 0.0                # dokle je rusenje stiglo
var end := 0.0
var speed := 0.0
var _at: Array[Vector2] = []    # donji levi ugao svake police
var _down: Array[bool] = []
var _late: Array[bool] = []


## spots: donji levi uglovi, sleva nadesno.
func _init(spots: Array[Vector2]) -> void:
	_at = spots
	_down.resize(spots.size())
	always = true
	z_index = 5
	front = spots[0].x - 40.0
	end = spots.back().x + LONG


func start() -> void:
	on = true
	Sound.play("creak")


## Sve levo od ovoga je ispod polica.
func edge() -> float:
	return front + 34.0


func tick(delta: float) -> void:
	if on:
		var gap := level.player.position.x - edge()
		# uvek joj je za petama i vidi se na slici, a ako zapne, malo je saceka
		var want := 300.0 if gap > 240.0 else 216.0 if gap > 165.0 else 188.0 if gap > 110.0 else 152.0 if gap > 60.0 else 124.0
		speed = move_toward(speed, want, 420.0 * delta)
		front = minf(front + speed * delta, end)
		for i in _at.size():
			if not _down[i] and front >= _at[i].x + LONG:
				_down[i] = true
				var tip := _at[i] + Vector2(56 + 150, -14)
				level.fx.dust(tip, 8)
				for k in 4:
					level.fx.smoke(tip + Vector2(randf_range(-70, 10), 4), Color("d8c7a6"))
				if tip.x > level.view.position.x - 200.0:
					Sound.play("thud", 0.8)
					level.shake(2.5, 0.16)
		if front >= end:
			on = false
			stopped.emit()
	queue_redraw()


func touch(p: Jovana) -> void:
	if on and p.position.x < edge():
		level.lose()


func _draw() -> void:
	for i in range(_at.size() - 1, -1, -1):
		var at := _at[i]
		if at.x < level.view.position.x - 300.0 or at.x > level.view.end.x + 20.0:
			continue
		var t := clampf((front - at.x) / LONG, 0.0, 1.0)
		var angle := LIE * t * t
		if t == 0.0 and on and front > at.x - 200.0:       # zatrese se pre nego sto krene
			angle = sin(level.time * 50.0) * 0.012
		draw_set_transform(at + Vector2(54, 0), angle)
		draw_texture(PIC, Vector2(-54, -175), Color(0.8, 0.78, 0.86) if t == 0.0 else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
