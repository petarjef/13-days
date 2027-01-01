class_name Jaw
extends Thing
## Profesorova saka na platnu: proviri iz poda, pa skoci i ugrize. Ritam je uvek isti.

const PIC := preload("res://assets/day07/s_jaw.png")
const HIDE := 1.15
const PEEK := 0.55
const UP := 0.75
const DOWN := 0.25

var tall := 104.0               # koliko izadje iznad poda
var stay := UP                  # koliko stoji napolju; sto krace, to duze ceka sakrivena, pa ritam ostaje isti
var _t := 0.0


## at je tacka na podu iz koje izlazi.
func _init(at: Vector2, phase := 0.0, height := 104.0) -> void:
	position = at
	tall = height
	_t = phase
	z_index = 23


static func period() -> float:
	return HIDE + PEEK + UP + DOWN


## Koliko viri iznad poda u trenutku t (0 do 1).
func out(t: float) -> float:
	t = fposmod(t, period())
	t -= _bite() - PEEK
	if t < 0.0:
		return 0.0
	if t < PEEK:
		return 0.24 * minf(t / 0.12, 1.0)
	t -= PEEK
	if t < stay:
		return minf(0.24 + t / 0.10 * 0.76, 1.0)
	return 1.0 - (t - stay) / DOWN


## Trenutak kad ugrize.
func _bite() -> float:
	return HIDE + PEEK + UP - stay


func tick(delta: float) -> void:
	var was := _t
	_t = fposmod(_t + delta, period())
	if was < _bite() and _t >= _bite() and absf(position.x - level.player.position.x) < 330.0:
		Sound.play("snap", 0.7)
	queue_redraw()


func box() -> Rect2:
	var h := tall * out(_t)
	return Rect2(position.x - 17, position.y - h, 34, h)


func touch(p: Jovana) -> void:
	if out(_t) > 0.15 and box().grow_individual(-3, -8, -3, 0).intersects(p.rect().grow_individual(-1, -2, -1, -1)):
		level.lose()


func _draw() -> void:
	var h := roundf(tall * out(_t))
	if h < 1.0:
		return
	var t := _t - _bite()
	var f := 0 if t < 0.0 else 2 if fmod(t, 0.36) < 0.2 else 0
	var off := roundf(sin(_t * 60.0)) if t < 0.0 else 0.0
	draw_texture_rect_region(PIC, Rect2(-42 + off, -h, 84, minf(h, 130.0)), Rect2(f * 84, 0, 84, minf(h, 130.0)))
	if h > 130.0:                                   # duza ruka: rukav do dna
		draw_rect(Rect2(-20 + off, 130.0 - h, 40, h - 130.0), Color("241c36"))
