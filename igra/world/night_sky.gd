class_name NightSky
extends Backdrop
## Noc nad gradom: zvezde, mesec i dva reda zgrada. Bez naocara je daljina mutna. dawn: 0 noc, 1 svice.

const NIGHT := preload("res://assets/day06/sky.png")
const MOON := preload("res://assets/day06/moon.png")
const FAR_N := preload("res://assets/day06/far.png")
const MID_N := preload("res://assets/day06/mid.png")
const FAR_B := preload("res://assets/day06/far_blur.png")
const MID_B := preload("res://assets/day06/mid_blur.png")

var sharp := 1.0
var stars := 1.0                # koliko zvezda gori (profesor ih je pogasio)
var dawn := 0.0
var _dots: Array[Vector3] = []


func _init() -> void:
	super()
	var r := RandomNumberGenerator.new()
	r.seed = 6
	for i in 260:
		_dots.append(Vector3(r.randf_range(0, 680), r.randf_range(-190, 230), r.randf() * TAU))


func _draw() -> void:
	var x := view.position.x
	var y := view.position.y
	var w := view.size.x
	draw_rect(Rect2(x, y, w, view.size.y), Color("121530"))
	draw_texture_rect(NIGHT, Rect2(x, -330 + y * 0.72, w, 720), true)
	if dawn > 0.0:                                  # zora: tople trake pri dnu neba
		for i in 14:
			draw_rect(Rect2(x, 60 + i * 20 + y * 0.6, w, 320), Color(1.0, 0.62 + i * 0.01, 0.42, 0.055 * dawn))
	for i in _dots.size():
		var s := _dots[i]
		if i > stars * _dots.size():
			break
		var sy := roundf(s.y + y * 0.86)
		var sx := roundf(x + fposmod(s.x - x * 0.03, w + 20) - 10)
		var a := (0.55 + 0.45 * sin(_time * 1.6 + s.z)) * (0.35 + 0.65 * sharp) * (1.0 - dawn * 0.8)
		var c := Color(0.93, 0.95, 1.0, a)
		draw_rect(Rect2(sx, sy, 1, 1) if i % 6 or sharp > 0.5 else Rect2(sx - 1, sy - 1, 3, 3), c if sharp > 0.5 or i % 6 else Color(c, a * 0.4))
		if i % 9 == 0 and sharp > 0.5:
			draw_rect(Rect2(sx - 1, sy, 3, 1), Color(c, a * 0.6))
			draw_rect(Rect2(sx, sy - 1, 1, 3), Color(c, a * 0.6))
	var m := Vector2(roundf(x + w * 0.72 - x * 0.012), roundf(40 + y * 0.9))
	for i in 3:
		draw_circle(m + Vector2(32, 32), 40.0 + i * 13 + (1.0 - sharp) * 8.0, Color(1.0, 0.95, 0.8, 0.05))
	draw_texture(MOON, m, Color(1, 1, 1, 1.0 - dawn * 0.6))
	_layer(FAR_N, FAR_B, 0.12, 318.0 + y * 0.42)
	_layer(MID_N, MID_B, 0.28, 366.0 + y * 0.26)
	draw_rect(Rect2(x, 362.0 + y * 0.26, w, 400), Color("171a36"))


func _layer(t: Texture2D, soft: Texture2D, speed: float, bottom: float) -> void:
	var w := t.get_width()
	var from := view.position.x - fposmod(roundf(view.position.x * speed), w)
	while from < view.end.x:
		var at := Vector2(from, roundf(bottom) - t.get_height())
		draw_texture(t if sharp > 0.5 else soft, at)
		from += w
