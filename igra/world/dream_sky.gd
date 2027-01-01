class_name DreamSky
extends Backdrop
## Nebo iz sna: preliv od plave do breskve, sunce kroz izmaglicu i redovi oblaka. storm: 0 vedro, 1 oluja.
## street = true: pravi grad na kisi (kraj 8. dana i 9. dan).

const DREAM := preload("res://assets/day08/sky.png")
const SUN := preload("res://assets/day08/sun.png")
const ROWS: Array[Texture2D] = [preload("res://assets/day08/far.png"), preload("res://assets/day08/mid.png"), preload("res://assets/day08/sea.png")]
const BALLOON_FAR := preload("res://assets/day08/far_balloon.png")

var storm := 0.0
var street := false


func _draw() -> void:
	if street:
		super()
	else:
		_dream()
	if storm > 0.0:
		draw_rect(Rect2(view.position, view.size), Color(0.17, 0.17, 0.30, 0.62 * storm))


func _dream() -> void:
	var x := view.position.x
	var y := view.position.y
	var w := view.size.x
	draw_rect(Rect2(x, y, w, view.size.y), Color("5b74c6"))
	draw_texture_rect(DREAM, Rect2(x, -330 + y * 0.66, w, 720), true)
	draw_texture(SUN, Vector2(roundf(x + w * 0.70 - x * 0.01), roundf(96 + y * 0.84)))
	for i in 5:                                     # tanki oblaci visoko
		var t := CLOUDS[i % 2]
		var cx := fposmod(i * 263.0 + _time * (3.0 + i % 3) - x * 0.05, w + 200.0) - 150.0
		draw_texture(t, Vector2(roundf(x + cx), roundf(-70 + (i * 61) % 190 + y * 0.8)), Color(1.0, 0.93, 0.97, 0.75))
	_row(ROWS[0], 0.10, 300.0 + y * 0.52)
	draw_texture(BALLOON_FAR, Vector2(roundf(x + fposmod(420.0 - x * 0.14, w + 300.0) - 100.0), roundf(110 + sin(_time * 0.5) * 5.0 + y * 0.66)))
	_row(ROWS[1], 0.22, 346.0 + y * 0.38)
	draw_rect(Rect2(x, 340.0 + y * 0.38, w, 300), Color("bfa4d8"))
	_row(ROWS[2], 0.42, 392.0 + y * 0.16)
	draw_rect(Rect2(x, 390.0 + y * 0.16, w, 400), Color("cdb6e2"))
