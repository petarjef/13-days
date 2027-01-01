class_name OralExam
extends Thing
## Usmeni ispit: pet pitanja o njenih dvanaest dana i tri ploce sa odgovorima. Odgovara se tako sto stane na plocu i ostane na njoj.
## Svako pitanje ima svoju boju table i svoje tri boje ploca.

signal answered(right: bool, left: int)

const WIDE := 126.0
const HOLD := 1.5               # koliko treba da stoji
const READ := 7.0               # koliko ima da procita pitanje ako ostane na istoj ploci
## Pitanja redom kroz dane: [pitanje, tacan odgovor, dva netacna]. Iz svake grupe se izvuce jedno.
## Samo ono sto vidi svako ko predje dan, i bez tajnog artefakta.
const POOL: Array[Array] = [
	[
		["DAY 1. WHO SHOWED YOU\nTHE WAY TO THE FACULTY?", "A DOG", "A PIGEON", "A BUS"],
		["DAY 2. WHO OPENED\nTHE LOCKED DOOR?", "THE WIND", "A STUDENT", "THE CLERK"],
		["DAY 3. WHAT CHASED YOU\nOUT OF THE LIBRARY?", "SHELVES", "A CLOCK", "A GOOSE"],
	],
	[
		["DAY 4. WHO STOLE\nYOUR COINS?", "PIGEONS", "SWANS", "GEESE"],
		["DAY 4. WHO ROWED YOU\nACROSS THE LAKE?", "PETAR", "A SWAN", "NOBODY"],
		["DAY 5. WHAT MOVED WHEN\nYOU LOOKED AWAY?", "MANNEQUINS", "THE MOON", "COATS"],
	],
	[
		["DAY 6. WHO WAS THE BOSS\nOF THE ROOFTOPS?", "AN OWL", "A CAT", "A BAT"],
		["DAY 7. WHAT SIZE WAS\nTHE COFFEE YOU ORDERED?", "BIGGEST", "SMALLEST", "MEDIUM"],
		["DAY 7. WHAT DID THE SHADOW\nBIRD LOOK LIKE?", "A DUCK", "A COW", "A PENGUIN"],
	],
	[
		["DAY 8. WHO WAS TIED\nTO A BALLOON?", "A COW", "A SHEEP", "AN OWL"],
		["DAY 9. WHAT WAS YOUR\nBOAT MADE OF?", "AN EXAM", "WOOD", "A LEAF"],
		["DAY 10. WHAT DID THE\nPROFESSOR PUT ON THE ICE?", "SALT", "SUGAR", "SAND"],
	],
	[
		["DAY 11. WHERE WAS PETAR\nTHE WHOLE TIME?", "IN A QUEUE", "AT HOME", "ON A HORSE"],
		["DAY 11. WHAT MADE THE\nPROFESSOR DIZZY?", "A CAROUSEL", "A LATTE", "HIS EXAM"],
		["DAY 12. WHAT DO YELLOW\nAND BLUE MAKE?", "GREEN", "PURPLE", "ORANGE"],
	],
]
const COUNT := 5
const BOARD: Array[Color] = [Color("2e5a4c"), Color("2c4a80"), Color("5c3a78"), Color("7c2f46"), Color("7a5418")]
const INKS: Array[Array] = [
	[Color("c8574f"), Color("4f7fc4"), Color("a87c26")],
	[Color("c4702c"), Color("57a06a"), Color("c45c88")],
	[Color("2f9494"), Color("c8574f"), Color("a87c26")],
	[Color("4f7fc4"), Color("57a06a"), Color("c4702c")],
	[Color("8660b6"), Color("2f9494"), Color("c45c88")],
]

var tiles: Array[Vector2] = []  # sredina gornje ivice ploce
var active := false
var at := 0                     # koje je pitanje po redu
var right := 0                  # na kojoj je ploci tacan odgovor
var wait := 0.0                 # pauza izmedju pitanja
var _ask: Array = []            # izvucena pitanja
var _answers: Array[String] = ["", "", ""]
var _hold := 0.0
var _on := -1
var _stay := -1                 # ploca na kojoj je stajala kad je stiglo pitanje: ne racuna se odmah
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


## Novih pet pitanja, od pocetka. Ona od malopre se ne ponavljaju.
func begin() -> void:
	var before := _ask
	_ask = []
	for group in POOL:
		var fresh := group.filter(func(q: Array) -> bool: return not q in before)
		_ask.append(fresh.pick_random())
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
	_stay = _under() if is_inside_tree() else -1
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
			if at < COUNT:
				_question()
				Sound.play("flip")
			else:
				active = false
	elif active:
		var now := _under()
		if now != _stay or _said > READ:            # cim se pomeri, bira
			_stay = -1
		else:
			now = -1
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


## Na kojoj ploci mirno stoji; -1 ni na jednoj.
func _under() -> int:
	var p := level.player
	if p.is_on_floor() and absf(p.velocity.x) < 10.0 and absf(p.position.y - tiles[0].y) < 4.0:
		for i in 3:
			if absf(p.position.x - tiles[i].x) < WIDE / 2:
				return i
	return -1


func _lock(i: int) -> void:
	_hold = 0.0
	if i == right:
		Sound.play("check")
		level.fx.burst(tiles[i] + Vector2(0, -60), 16, INKS[at][i], 110.0, 160.0, 3, 0.7)
		for k in 3:
			if k != i:
				_fall(k)
		wait = 2.0
		answered.emit(true, COUNT - 1 - at)
	else:
		active = false
		Sound.play("wrong")
		_fall(i)
		answered.emit(false, COUNT - at)


func _fall(i: int) -> void:
	_down[i] = 0.0
	_shapes[i].set_deferred("disabled", true)


func _draw() -> void:
	var o := -position
	var b := Rect2(-210, 34 - Level.BASE, 420, 104)     # tabla
	draw_rect(b.grow(7), Art.INK)
	draw_rect(b.grow(5), Color("a8744c"))
	draw_rect(Rect2(b.position - Vector2(5, 5), Vector2(b.size.x + 10, 2)), Color("cf9c6c"))
	var q := mini(at, COUNT - 1)
	var paint := BOARD[maxi(q - 1, 0)].lerp(BOARD[q], clampf(_said * 4.0, 0.0, 1.0))
	draw_rect(b, paint)
	draw_rect(Rect2(b.position, Vector2(b.size.x, 3)), paint.darkened(0.22))
	draw_rect(Rect2(b.position.x + 300, b.end.y + 1, 30, 3), Color.WHITE)
	if at < COUNT:
		var text: String = _ask[at][0]
		var show := int(_said * 42.0)               # kreda ispisuje slovo po slovo
		var lines := text.split("\n")
		for i in lines.size():
			draw_set_transform(Vector2(0, b.position.y + 24 + i * 26), 0.0, Vector2(2, 2))
			Art.text(self, -Art.text_width(lines[i], true) / 2.0, 0, lines[i].left(maxi(show, 0)), Color("f4f1e6"), true)
			show -= lines[i].length()
		draw_set_transform(Vector2.ZERO)
	for i in COUNT:                                 # pet kruzica u bojama pitanja: resena imaju kvacicu
		var m := Vector2((i - 2) * 26, b.position.y + 86)
		var done := i < at or i == at and wait > 0.0
		draw_circle(m, 9.0 if i == at else 8.0, Color("f4f1e6") if i == at or done else paint.darkened(0.45))
		draw_circle(m, 6.0, BOARD[i].lightened(0.35) if i <= at else paint.darkened(0.2))
		if done:
			draw_polyline(PackedVector2Array([m + Vector2(-3, 0), m + Vector2(-1, 3), m + Vector2(4, -3)]), Color.WHITE, 2.0)
	for i in 3:
		var p := o + tiles[i]
		var c: Color = INKS[q][i]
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
