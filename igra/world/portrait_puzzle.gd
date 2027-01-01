class_name PortraitPuzzle
extends CanvasLayer
## Damina slika u devet delova, izokrenutih. Levo i desno (i gore i dole) bira deo, skok ga okrene.

signal solved

const PIC := preload("res://assets/day12/portrait.png")
const SIDE := 40.0
const BIG := 2.0
const START: Array[int] = [1, 0, 3, 2, 1, 0, 0, 3, 2]       # koliko je puta svaki deo okrenut

var turns: Array[int] = START.duplicate()
var at := 0
var done := false
var _spin: Array[float] = []    # koliko jos da se dookrene
var _clock := 0.0
var _canvas := Node2D.new()


func _init() -> void:
	layer = 9                                       # ispod dugmadi za telefon
	_spin.resize(9)
	_spin.fill(0.0)


func _ready() -> void:
	_canvas.draw.connect(_draw_puzzle)
	add_child(_canvas)


func right() -> bool:
	return turns.all(func(t: int) -> bool: return t == 0)


func _physics_process(delta: float) -> void:
	_clock += delta
	for i in 9:
		_spin[i] = move_toward(_spin[i], 0.0, delta * 7.0)
	_canvas.queue_redraw()
	if done:
		if _clock > 1.7:
			solved.emit()
			queue_free()
		return
	if _clock < 0.35:
		return
	var step := int(Input.is_action_just_pressed("move_right")) - int(Input.is_action_just_pressed("move_left"))
	step += 3 * (int(Input.is_action_just_pressed("move_down")) - int(Input.is_action_just_pressed("move_up")))
	if step:
		at = posmod(at + step, 9)
		Sound.play("move", 0.7)
	if Input.is_action_just_pressed("jump"):
		turns[at] = (turns[at] + 1) % 4
		_spin[at] = 1.0
		Sound.play("turn")
		if right():
			done = true
			_clock = 0.0
			Sound.play("star7")


func _draw_puzzle() -> void:
	var c := _canvas
	var screen := c.get_viewport_rect().size
	c.draw_set_transform(Vector2.ZERO)
	c.draw_rect(Rect2(Vector2.ZERO, screen), Color(Art.INK, 0.8))
	var side := SIDE * BIG
	var o := ((screen - Vector2(side, side) * 3.0) / 2.0).floor() + Vector2(0, 8)
	c.draw_rect(Rect2(o - Vector2(14, 14), Vector2(side, side) * 3.0 + Vector2(28, 28)), Art.INK)
	c.draw_rect(Rect2(o - Vector2(12, 12), Vector2(side, side) * 3.0 + Vector2(24, 24)), Color("b98032"))
	c.draw_rect(Rect2(o - Vector2(11, 11), Vector2(side, side) * 3.0 + Vector2(20, 20)), Color("f0bd55"))
	c.draw_rect(Rect2(o - Vector2(3, 3), Vector2(side, side) * 3.0 + Vector2(6, 6)), Art.INK)
	for i in 9:
		var cell := Vector2(i % 3, i / 3)
		var mid := o + (cell + Vector2(0.5, 0.5)) * side
		var k := BIG * (1.0 - 0.12 * sin(_spin[i] * PI))
		c.draw_set_transform(mid, (turns[i] - _spin[i]) * PI / 2, Vector2(k, k))
		c.draw_texture_rect_region(PIC, Rect2(-SIDE / 2, -SIDE / 2, SIDE, SIDE), Rect2(cell * SIDE, Vector2(SIDE, SIDE)))
	c.draw_set_transform(Vector2.ZERO)
	if done:
		var a := clampf(1.0 - _clock, 0.0, 1.0)
		c.draw_rect(Rect2(o, Vector2(side, side) * 3.0), Color(1, 1, 0.9, a * 0.8))
	else:
		for i in 9:
			var q := Rect2(o + Vector2(i % 3, i / 3) * side, Vector2(side, side))
			c.draw_rect(q, Color(Art.INK, 0.45), false, 1.0)
		var s := Rect2(o + Vector2(at % 3, at / 3) * side, Vector2(side, side))
		c.draw_rect(s, Art.INK, false, 5.0)
		c.draw_rect(s, Color("fff0b8") if int(_clock * 4.0) % 2 else Color("f0bd55"), false, 3.0)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(2, 2))
	Art.text(c, screen.x / 4, 5, "THERE SHE IS" if done else "TURN THE PIECES", Art.WARM, true, 1)
	if not done:
		Art.text(c, screen.x / 4, screen.y / 2 - 11, "LEFT, RIGHT: CHOOSE   JUMP: TURN", Art.TEXT, false, 1)
	c.draw_set_transform(Vector2.ZERO)
