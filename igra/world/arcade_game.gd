class_name ArcadeGame
extends CanvasLayer
## Mala igra na starom aparatu: 20 sekundi hvata kapi boje koje je Profesor prosuo, a beze od jedinica.

signal ended(score: int)

const MINI := preload("res://assets/day11/mini.png")
const SECONDS := 20.0
const RECORD := 300
const W := 200.0
const H := 130.0
const SCALE_UP := 2.0

var score := 0
var left := SECONDS
var state := "ready"            # ready, play, over
var px := W / 2
var _stun := 0.0
var _clock := 0.0
var _next := 0.0
var _n := 0
var _drops: Array[Vector3] = []     # x, y, vrsta (0 do 3 boja, 4 jedinica)
var _pops: Array[Vector3] = []      # x, y, koliko jos stoji (znak je +15 ili -30)
var _canvas := Node2D.new()
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	layer = 9                                       # ispod dugmadi za telefon
	_rng.randomize()


func _ready() -> void:
	_canvas.draw.connect(_draw_game)
	add_child(_canvas)
	Sound.play("arcade", 0.8)


func _physics_process(delta: float) -> void:
	_clock += delta
	_canvas.queue_redraw()
	for i in range(_pops.size() - 1, -1, -1):
		_pops[i].y -= 18.0 * delta
		if absf(_pops[i].z) <= delta:
			_pops.remove_at(i)
		else:
			_pops[i].z -= signf(_pops[i].z) * delta
	match state:
		"ready":
			if _clock > 2.0:
				state = "play"
				_clock = 0.0
		"play":
			_play(delta)
		"over":
			if _clock > 2.2:
				ended.emit(score)
				queue_free()


func _play(delta: float) -> void:
	left -= delta
	_stun -= delta
	if _stun <= 0.0:
		px = clampf(px + Input.get_axis("move_left", "move_right") * 128.0 * delta, 9.0, W - 9.0)
	_next -= delta
	if _next <= 0.0 and left > 1.0:
		_n += 1
		_next = lerpf(0.52, 0.34, 1.0 - left / SECONDS)
		var bad := _n % 4 == 3
		_drops.append(Vector3(_rng.randf_range(12.0, W - 12.0), 12.0, 4 if bad else _n % 4))
	for i in range(_drops.size() - 1, -1, -1):
		var d := _drops[i]
		d.y += (62.0 if d.z == 4 else 54.0) * (1.0 + 0.35 * (1.0 - left / SECONDS)) * delta
		_drops[i] = d
		if d.y > H - 22.0 and d.y < H - 4.0 and absf(d.x - px) < 13.0:
			_drops.remove_at(i)
			if d.z == 4:
				score = maxi(score - 30, 0)
				_stun = 0.45
				_pops.append(Vector3(px, H - 30.0, -0.7))
				Sound.play("blop", 0.8)
			else:
				score += 15
				_pops.append(Vector3(px, H - 30.0, 0.7))
				Sound.play("blip", 0.7)
		elif d.y > H + 4.0:
			_drops.remove_at(i)
	if left <= 0.0:
		left = 0.0
		state = "over"
		_clock = 0.0
		Sound.play("arcade" if score > RECORD else "wrong", 0.9)


func _draw_game() -> void:
	var screen := _canvas.get_viewport_rect().size
	var c := _canvas
	c.draw_set_transform(Vector2.ZERO)
	c.draw_rect(Rect2(Vector2.ZERO, screen), Color(Art.INK, 0.82))
	var at := ((screen - Vector2(W, H + 24.0) * SCALE_UP) / 2.0).floor()
	c.draw_set_transform(at, 0.0, Vector2(SCALE_UP, SCALE_UP))
	c.draw_rect(Rect2(-9, -9, W + 18, H + 42), Art.INK)
	c.draw_rect(Rect2(-7, -7, W + 14, H + 38), Color("3f4b8c"))
	c.draw_rect(Rect2(-7, -7, W + 14, 2), Color("6a79c0"))
	c.draw_rect(Rect2(-2, -2, W + 4, H + 28), Art.INK)
	c.draw_rect(Rect2(0, 0, W, H + 24), Color("14203a"))
	Art.text(c, 4, 3, "YOU %d" % score, Color("9fe0a0"), true)
	Art.text(c, W - 4, 3, "PROF %d" % RECORD, Color("f0cf5a") if score <= RECORD else Color("6d7896"), true, 2)
	Art.text(c, W / 2, 3, str(ceili(left)), Art.PAPER, true, 1)
	c.draw_set_transform(at + Vector2(0, 24), 0.0, Vector2(SCALE_UP, SCALE_UP))
	for y in range(0, int(H), 13):                  # mreza starog ekrana
		c.draw_rect(Rect2(0, y, W, 1), Color(1, 1, 1, 0.03))
	c.draw_rect(Rect2(0, H - 3, W, 3), Color("4fae74"))
	for d in _drops:
		if d.y < H - 2.0:
			Thing.paint(c, MINI, 16, 2 + int(d.z), Vector2(roundf(d.x) - 8, roundf(d.y) - 10))
	if _stun <= 0.0 or int(_clock * 20.0) % 2 == 0:
		Thing.paint(c, MINI, 16, int(_clock * 8.0) % 2, Vector2(roundf(px) - 8, H - 23))
	for q in _pops:
		Art.text(c, q.x, q.y, "+15" if q.z > 0.0 else "-30", Color("9fe0a0") if q.z > 0.0 else Color("f07a7a"), true, 1)
	if state == "ready":
		Art.text(c, W / 2, 34, "CATCH THE COLOURS", Art.WARM, true, 1)
		Art.text(c, W / 2, 50, "MIND THE BAD GRADES", Color("f07a7a"), false, 1)
		Art.text(c, W / 2, 72, "20 SECONDS", Art.TEXT, false, 1)
	elif state == "over":
		var won := score > RECORD
		Art.text(c, W / 2, 46, "NEW RECORD!" if won else "PROF IS STILL FIRST", Art.WARM if won else Color("f07a7a"), true, 1)
		Art.text(c, W / 2, 62, str(score), Art.PAPER, true, 1)
	c.draw_set_transform(Vector2.ZERO)
