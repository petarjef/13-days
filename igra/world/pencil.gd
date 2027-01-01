class_name Pencil
extends Thing
## Olovka koju Petar dobaci. Leti u luku, ceka na podu, a kad je Jovana uzme, nosi je dok ne stiklira polje.

signal taken

const PIC := preload("res://assets/day13/pencil.png")
const G := 900.0

var held := false
var vel := Vector2.ZERO
var _flying := true
var _time := 0.0


func _init(from: Vector2, x: float) -> void:
	position = from
	var t := 1.0                                    # za toliko sekundi stigne do poda
	vel = Vector2((x - from.x) / t, (Level.BASE - 8.0 - from.y) / t - G * t / 2.0)
	always = true
	z_index = 32


func tick(delta: float) -> void:
	_time += delta
	if held:
		var p := level.player
		position = p.position + Vector2(p.facing * 13.0, -30.0)
	elif _flying:
		vel.y += G * delta
		position += vel * delta
		if position.y >= Level.BASE - 8.0:
			position.y = Level.BASE - 8.0
			_flying = false
			Sound.play("clack", 0.7)
	queue_redraw()


func touch(p: Jovana) -> void:
	if not held and absf(p.position.x - position.x) < 28.0 and position.y > p.position.y - 70.0 and position.y < p.position.y + 12.0:
		held = true
		Sound.play("star3")
		level.fx.burst(position, 12, Color("fbe58c"), 90.0, 120.0, 2, 0.6)
		taken.emit()


func _draw() -> void:
	if held:
		draw_set_transform(Vector2.ZERO, PI / 2 + 0.6 * level.player.facing, Vector2.ONE)
		draw_texture(PIC, Vector2(-30, -6))
	elif _flying:
		draw_set_transform(Vector2.ZERO, _time * 14.0)
		draw_texture(PIC, Vector2(-23, -6))
	else:
		draw_circle(Vector2(0, 2), 20.0 + sin(_time * 5.0) * 2.0, Color(1.0, 0.9, 0.5, 0.25))
		draw_texture(PIC, Vector2(-23, -5))
		draw_set_transform(Vector2(0, roundf(sin(_time * 5.0) * 2.0) - 30.0))
		draw_colored_polygon(PackedVector2Array([Vector2(-7, -5), Vector2(7, -5), Vector2(0, 5)]), Art.INK)
		draw_colored_polygon(PackedVector2Array([Vector2(-4, -3), Vector2(4, -3), Vector2(0, 3)]), Art.WARM)
	draw_set_transform(Vector2.ZERO)
