class_name OralExam
extends Thing
## Usmeni ispit: tri pitanja o njenih dvanaest dana i tri ploce sa odgovorima. Odgovara se tako sto stane na plocu i ostane na njoj.

signal answered(right: bool, left: int)

const WIDE := 126.0
const HOLD := 1.5               # koliko treba da stoji
const INKS: Array[Color] = [Color("c8574f"), Color("4f7fc4"), Color("57a06a")]
## Pitanja po trecinama igre: [pitanje, tacan odgovor, dva netacna]. Iz svake grupe se izvuce jedno.
const POOL: Array[Array] = [
	[
		["DAY 1. WHO SHOWED YOU\nTHE WAY TO THE FACULTY?", "A DOG", "A PIGEON", "A BUS"],
		["DAY 2. WHAT NUMBER DID\nTHE MACHINE GIVE YOU?", "13", "7", "42"],
		["DAY 4. WHO STOLE\nYOUR COINS?", "PIGEONS", "SWANS", "A DOG"],
	],
	[
		["DAY 5. WHAT MOVED WHEN\nYOU LOOKED AWAY?", "MANNEQUINS", "THE MOON", "COATS"],
		["DAY 7. WHICH NAME\nIS YOURS?", "JOVANA", "JOVANNA", "YOVANA"],
		["DAY 8. WHO WAS TIED\nTO A BALLOON?", "A COW", "A SHEEP", "AN OWL"],
	],
	[
		["DAY 9. WHAT WAS YOUR\nBOAT MADE OF?", "AN EXAM", "WOOD", "A LEAF"],
		["DAY 10. WHO THREW YOU\nOVER THE BIG CRACK?", "PETAR", "A PENGUIN", "NOBODY"],
		["DAY 11. WHO HELD\nTHE ARCADE RECORD?", "PROF", "PETAR", "A DUCK"],
	],
]

var tiles: Array[Vector2] = []  # sredina gornje ivice ploce
var active := false
var at := 0                     # koje je pitanje po redu
var right := 0                  # na kojoj je ploci tacan odgovor
var wait := 0.0                 # pauza izmedju pitanja
var _ask: Array = []            # tri izvucena pitanja
var _answers: Array[String] = ["", "", ""]
var _hold := 0.0
var _on := -1
var _down: Array[float] = [-1.0, -1.0, -1.0]      # od kad je ploca pala
var _time := 0.0
var _said := 0.0
var _shapes: Array[CollisionShape2D] = []


func _init(list: Array[Vector2]) -> void:
	tiles = list
	position = Vector2(list[1].x, Level.BASE)
	reach = 400.0
	z_index = 21
	for p in tiles:
		var b := StaticBody2D.new()
		var c := CollisionShape2D.new()
		var s := RectangleShape2D.new()
		s.size = Vector2(WIDE, 16)
		c.shape = s
		b.add_child(c)
		b.top_level = true
		b.position = p + Vector2(0, 8)
		add_child(b)
		_shapes.append(c)
	begin()
	active = false


## Nova tri pitanja, od pocetka.
func begin() -> void:
	_ask.clear()
	for group in POOL:
		_ask.append(group[randi() % group.size()])
	at = 0
	wait = 0.0
	active = true
	_question()


func _question() -> void:
	var q: Array = _ask[at]
	right = randi() % 3
	var wrong := [q[2], q[3]]
	wrong.shuffle()
	for i in 3:
		_answers[i] = q[1] if i == right else wrong.pop_back()
		_down[i] = -1.0
		_shapes[i].set_deferred("disabled", false)
	_hold = 0.0
	_on = -1
	_said = 0.0


func tick(delta: float) -> void:
	_time += delta
	_said += delta
	for i in 3:
		if _down[i] >= 0.0:
			_down[i] += delta
	if wait > 0.0:
		wait -= delta
		if wait <= 0.0 and active:
			at += 1
			if at < 3:
				_question()
				Sound.play("flip")
			else:
				active = false
	elif active:
		var p := level.player
		var now := -1
		if p.is_on_floor() and absf(p.velocity.x) < 10.0 and absf(p.position.y - tiles[0].y) < 4.0:
			for i in 3:
				if absf(p.position.x - tiles[i].x) < WIDE / 2:
					now = i
		if now != _on:
			_on = now
			_hold = 0.0
		elif now >= 0:
			_hold += delta
			if int(_hold / 0.3) != int((_hold - delta) / 0.3):
				Sound.play("tick", 0.6)
			if _hold >= HOLD:
				_lock(now)
	queue_redraw()


func _lock(i: int) -> void:
	_hold = 0.0
	if i == right:
		Sound.play("check")
		level.fx.burst(tiles[i] + Vector2(0, -60), 16, Color("57a06a"), 110.0, 160.0, 3, 0.7)
		for k in 3:
			if k != i:
				_fall(k)
		wait = 2.0
		answered.emit(true, 2 - at)
	else:
		active = false
		Sound.play("wrong")
		_fall(i)
		answered.emit(false, 3 - at)


func _fall(i: int) -> void:
	_down[i] = 0.0
	_shapes[i].set_deferred("disabled", true)


func _draw() -> void:
	var o := -position
	var b := Rect2(-210, 34 - Level.BASE, 420, 104)     # tabla
	draw_rect(b.grow(7), Art.INK)
	draw_rect(b.grow(5), Color("a8744c"))
	draw_rect(Rect2(b.position - Vector2(5, 5), Vector2(b.size.x + 10, 2)), Color("cf9c6c"))
	draw_rect(b, Color("2e5a4c"))
	draw_rect(Rect2(b.position, Vector2(b.size.x, 3)), Color("24483e"))
	draw_rect(Rect2(b.position.x + 300, b.end.y + 1, 30, 3), Color.WHITE)
	if at < 3:
		var text: String = _ask[at][0]
		var show := int(_said * 42.0)               # kreda ispisuje slovo po slovo
		var lines := text.split("\n")
		for i in lines.size():
			draw_set_transform(Vector2(0, b.position.y + 24 + i * 26), 0.0, Vector2(2, 2))
			Art.text(self, -Art.text_width(lines[i], true) / 2.0, 0, lines[i].left(maxi(show, 0)), Color("f4f1e6"), true)
			show -= lines[i].length()
		draw_set_transform(Vector2(0, b.position.y + 82), 0.0, Vector2(2, 2))
		Art.text(self, 0, 0, "%d / 3" % (at + 1), Color("9cc4b0"), false, 1)
		draw_set_transform(Vector2.ZERO)
	for i in 3:
		var p := o + tiles[i]
		var c := INKS[i]
		var a := 1.0
		if _down[i] >= 0.0:
			p.y += 600.0 * _down[i] * _down[i]
			a = clampf(1.0 - _down[i] * 1.4, 0.0, 1.0)
		elif wait > 0.0 and i == right:
			c = Color("f0bd55")
		if a <= 0.0:
			continue
		var l := p.x - WIDE / 2
		draw_rect(Rect2(l, p.y - 1, WIDE, 42), Color(Art.INK, a))
		draw_rect(Rect2(l + 2, p.y + 1, WIDE - 4, 38), Color(c, a))
		draw_rect(Rect2(l + 2, p.y + 1, WIDE - 4, 4), Color(c.lightened(0.4), a))
		draw_rect(Rect2(l + 2, p.y + 34, WIDE - 4, 5), Color(c.darkened(0.25), a))
		var thick := Art.text_width(_answers[i], true) * 2 < WIDE - 8
		draw_set_transform(Vector2(p.x, p.y + 12), 0.0, Vector2(2, 2))
		Art.text(self, 0, 0, _answers[i], Color(1, 1, 1, a), thick, 1)
		draw_set_transform(Vector2.ZERO)
		if i == _on and _hold > 0.0:                # krug koji se puni dok stoji
			var m := p + Vector2(0, -84)
			draw_circle(m, 11.0, Art.INK)
			draw_circle(m, 9.0, Color("f6f1e4"))
			var pts := PackedVector2Array([m])
			for k in 17:
				pts.append(m + Vector2.from_angle(-PI / 2 + TAU * (_hold / HOLD) * k / 16.0) * 9.0)
			if _hold > 0.05:
				draw_colored_polygon(pts, c)
