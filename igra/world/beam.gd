class_name Beam
extends Thing
## Reflektor koji setka preko krovova. Bez naocara joj ne moze nista, a sa naocarima stakla bljesnu i profesor je vidi.

const LAMP := preload("res://assets/day06/lamp.png")
const GRACE := 0.42             # toliko sme da bude u svetlu sa naocarima

var from := 0.0                 # uglovi u stepenima, 90 je pravo dole
var to := 0.0
var period := 5.0
var long := 420.0
var half := 7.5
var on := true
var angle := 0.0
var alert := 0.0
var _time := 0.0


func _init(x: float, y: float, a: float, b: float, seconds: float, length := 420.0) -> void:
	position = Vector2(x, y)
	from = a
	to = b
	period = seconds
	long = length
	angle = a
	reach = length
	z_index = 34


func hits(at: Vector2) -> bool:
	var d := at - position
	return on and d.length() < long and absf(wrapf(rad_to_deg(d.angle()) - angle, -180.0, 180.0)) < half


func tick(delta: float) -> void:
	if on:
		_time += delta
	var k := 0.5 - 0.5 * cos(_time * TAU / period)
	angle = lerpf(from, to, k)
	var p := level.player
	if not p.dead and level.get("specs") and hits(p.position + Vector2(0, -34)) and not level.over:
		if alert <= 0.0:
			Sound.play("spotted", 0.7)
		alert += delta
		if alert > GRACE:
			level.call("spotted", self)
	else:
		alert = maxf(alert - delta * 1.5, 0.0)
	queue_redraw()


func _draw() -> void:
	if on:
		var hot := alert > 0.0
		for i in 3:                                 # tri kupe, svetlije ka sredini
			var h := half * (1.0 - i * 0.26)
			var a := deg_to_rad(angle - h)
			var b := deg_to_rad(angle + h)
			var c := Color(1.0, 0.62, 0.45, 0.17) if hot else Color(1.0, 0.95, 0.72, 0.115)
			for e: float in [0.8, 0.95, 1.1]:       # ka kraju se rasplinjava
				draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(cos(a), sin(a)) * long * e, Vector2(cos(b), sin(b)) * long * e]), Color(c, c.a / 3.0))
	draw_texture(LAMP, Vector2(-29, -20), Color.WHITE if on else Color(0.6, 0.6, 0.72))
	if alert > 0.0:                                 # bljesak na staklima i uzvicnik
		var f := level.player.position - position + Vector2(level.player.facing * 4, -50)
		var r := 5.0 + alert * 26.0
		draw_rect(Rect2(f.x - r, f.y, r * 2 + 1, 1), Color.WHITE)
		draw_rect(Rect2(f.x, f.y - r, 1, r * 2 + 1), Color.WHITE)
		draw_rect(Rect2(f.x - 2, f.y - 2, 5, 5), Color.WHITE)
		draw_rect(Rect2(f.x - 3, f.y - 44, 6, 14), Color("1e2038"))
		draw_rect(Rect2(f.x - 2, f.y - 43, 4, 8), Color("ee6a5f"))
		draw_rect(Rect2(f.x - 2, f.y - 34, 4, 3), Color("ee6a5f"))
