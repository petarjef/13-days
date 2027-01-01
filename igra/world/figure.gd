class_name Figure
extends Thing
## Lik ili stvar koja samo stoji i menja slicice: baka sa pletivom, prodavac... position su stopala.

var pic: Texture2D
var wide := 48
var frames: Array = [0]
var fps := 3.0
var flip := false
var color := Color.WHITE
var _time := 0.0


func _init(t: Texture2D, w: int, at: Vector2, list: Array = [0], speed := 3.0, z := 20) -> void:
	pic = t
	wide = w
	position = at
	frames = list
	fps = speed
	z_index = z


func tick(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	strip(pic, wide, frames[int(_time * fps) % frames.size()], Vector2(-wide / 2.0, 1 - pic.get_height()), flip, color)
