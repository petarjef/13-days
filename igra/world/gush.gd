class_name Gush
extends Thing
## Jedan stub vode sa neba: prvo kaplje (upozorenje), pa se srucine i nestane.

const WARN := 0.95
const POUR := 0.6
const JET := preload("res://assets/day09/jet.png")

var _clock := 0.0


func _init(x: float) -> void:
	position = Vector2(x, Level.BASE)
	always = true
	z_index = 29


func tick(delta: float) -> void:
	var was := _clock
	_clock += delta
	if was < WARN and _clock >= WARN:
		Sound.play("geyser", 0.7)
		level.shake(1.5, 0.2)
	if _clock > WARN and Engine.get_physics_frames() % 3 == 0:
		level.fx.burst(position + Vector2(randf_range(-16, 16), -2), 2, Color("e8f6fb"), 110.0, 300.0, 2, 0.35)
	if _clock > WARN + POUR:
		gone = true
	queue_redraw()


func touch(p: Jovana) -> void:
	if _clock > WARN + 0.05 and absf(p.position.x - position.x) < 22.0:
		level.lose()


func _draw() -> void:
	var top := level.view.position.y - position.y
	if _clock < WARN:
		for i in 7:
			draw_rect(Rect2(-14 + i * 4, top + fposmod(_clock * 620.0 + i * 131.0, -top), 1, 9), Color(0.91, 0.97, 1.0, 0.8))
		draw_rect(Rect2(-18, -3, 36, 3), Color(0.91, 0.97, 1.0, 0.25 + 0.5 * _clock / WARN))
		return
	var y := top
	while y < 0.0:
		var h := minf(32.0, -y)
		draw_texture_rect_region(JET, Rect2(-18, y, 36, h), Rect2(int(_clock * 20.0) % 3 * 36, 0, 36, h))
		y += 32.0
