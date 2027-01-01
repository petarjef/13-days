class_name Reveal
extends CanvasLayer
## Nadjena stvar izbliza: mala slika iz nivoa naraste do sredine ekrana, stoji, pa odleti na svoje mesto u uglu.
## Moze da se preskoci tasterom za skok ili akciju, ili dodirom.

signal closed

const GROW := 0.45
const LEAVE := 0.35
const HOLD := 3.0

var picture: Texture2D
var from: Vector2                                   # odakle krece (na ekranu)
var small := 28.0                                   # sirina male slike
var home := Vector2(108, 24)                        # kuda odleti: mesto artefakta u uglu
var _time := 0.0
var _leaving := -1.0
var _canvas := Control.new()


func _init(p: Texture2D, start: Vector2, width: float) -> void:
	picture = p
	from = start
	small = width
	layer = 12                                      # iznad brojaca, ispod pauze


func _ready() -> void:
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_picture)
	add_child(_canvas)


func _input(event: InputEvent) -> void:
	if _time < GROW + 0.4 or _leaving >= 0.0:
		return
	var touch := event as InputEventScreenTouch
	if event.is_action_pressed("jump") or event.is_action_pressed("move_up") or touch and touch.pressed:
		_leaving = 0.0


func _process(delta: float) -> void:
	_time += delta
	if _leaving >= 0.0:
		_leaving += delta
	elif _time > GROW + HOLD:
		_leaving = 0.0
	if _leaving > LEAVE:
		closed.emit()
		queue_free()
	_canvas.queue_redraw()


func _draw_picture() -> void:
	var screen := _canvas.get_viewport_rect().size
	var big := picture.get_size()
	var middle := (screen / 2).floor()
	var k := 1.0 - pow(1.0 - minf(_time / GROW, 1.0), 3.0)
	var center := from.lerp(middle, k)
	var size_x := lerpf(small, big.x, k)
	if _leaving >= 0.0:
		k = 1.0 - pow(minf(_leaving / LEAVE, 1.0), 2.0)
		center = home.lerp(middle, k)
		size_x = lerpf(20.0, big.x, k)
	_canvas.draw_rect(Rect2(Vector2.ZERO, screen), Color(Art.INK, 0.72 * k))
	for i in 3:                                     # topao sjaj iza knjige
		_canvas.draw_circle(center, size_x * (0.95 - i * 0.12) + roundf(sin(_time * 2.5) * 2.0), Color(1.0, 0.86, 0.5, 0.07 * k))
	var s := Vector2(roundf(size_x), roundf(size_x * big.y / big.x))
	_canvas.draw_texture_rect(picture, Rect2((center - s / 2).round(), s), false)
	if k > 0.99:
		for i in 7:                                 # iskrice oko ivica
			var a := i * TAU / 7 + _time * 0.25
			var p := (middle + Vector2(cos(a) * (big.x / 2 + 26), sin(a) * (big.y / 2 + 8))).round()
			var r := 1.0 + roundf(absf(sin(_time * 3.0 + i * 1.7)) * 3.0)
			_canvas.draw_rect(Rect2(p.x - r, p.y, r * 2 + 1, 1), Art.WARM)
			_canvas.draw_rect(Rect2(p.x, p.y - r, 1, r * 2 + 1), Art.WARM)
