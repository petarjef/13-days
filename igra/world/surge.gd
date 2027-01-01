class_name Surge
extends Thing
## Talas preko ulice. Sam (bos ga posalje), ili ga pred sobom gura kombi koji prolazi kroz bare, pa na smenu: truba, talas, pauza.

const PIC := preload("res://assets/day09/wave.png")
const VANS: Array[Texture2D] = [preload("res://assets/day01/van_blue.png"), preload("res://assets/day01/van_red.png"), preload("res://assets/day01/van_coffee.png")]
const WHEEL := preload("res://assets/day01/wheel_small.png")

var x0 := 0.0
var x1 := 0.0
var speed := 218.0
var rest := 2.6
var van := true
var once := false
var _x := INF                   # INF dok ga nema
var _clock := 0.0
var _count := 0
var _time := 0.0
var _honked := false


## Ide od b ka a (ako je speed pozitivan), ili od a ka b (negativan).
func _init(a: float, b: float, v := 218.0, with_van := true, seconds := 2.6) -> void:
	x0 = a
	x1 = b
	speed = v
	van = with_van
	rest = seconds
	once = not with_van
	position = Vector2((a + b) / 2, Level.BASE)
	reach = (b - a) / 2 + 200
	z_index = 31 if not van else 26
	if once:
		_x = b if v > 0.0 else a


func running() -> bool:
	return _x != INF


func tick(delta: float) -> void:
	_time += delta
	queue_redraw()
	if not running():
		if level.player.position.x < x0 - 60.0 or level.player.position.x > x1 + 40.0:
			_clock = minf(_clock, rest - 1.2)
			return
		_clock += delta
		if _clock > rest - 0.9 and not _honked:
			_honked = true
			Sound.play("honk", 0.7)
		if _clock > rest:
			_x = minf(x1, maxf(level.view.end.x + 60.0, level.player.position.x + 380.0))
			_honked = false
			Sound.play("splash", 0.6)
		return
	_x -= speed * delta
	if Engine.get_physics_frames() % 4 == 0:
		level.fx.burst(Vector2(_x, Level.BASE - 30), 2, Color("e8f6fb"), 90.0, 260.0, 2, 0.4)
	if _x < x0 - 200.0 or _x > x1 + 200.0:
		_x = INF
		_clock = 0.0
		_count += 1
		if once:
			gone = true


func touch(p: Jovana) -> void:
	if running() and Rect2(_x - 22, Level.BASE - 38, 44, 38).intersects(p.rect()):
		level.lose()


func _draw() -> void:
	if not running():
		return
	var x := _x - position.x
	if van:
		var t := VANS[_count % 3]
		var bump := roundf(sin(_time * 22.0))
		draw_texture(t, Vector2(roundf(x + 34), -56 + bump), Color(0.86, 0.88, 0.96))
		for wx: float in [14.0, 82.0]:
			draw_texture_rect_region(WHEEL, Rect2(roundf(x + 34 + wx), -16, 16, 16), Rect2(int(_time * 20.0) % 4 * 16, 0, 16, 16))
	strip(PIC, 92, int(_time * 8.0) % 2, Vector2(roundf(x) - 40, -62), speed < 0.0)
