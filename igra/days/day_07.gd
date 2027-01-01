extends Level
## 7. dan: kafic, pa bioskop. Profesor je pokvario aparat i kafa raste kroz ceo kafic, a Jovana se penje:
## para iz ogromnih solja je baca uvis, a najvecu joj pusti Petar. Gore je checkpoint, i sto za dvoje.
## Onda zajedno idu u bioskop. Film je otkazan, pa Petar pravi senke rukama, a ona ide preko njih. Bos je profesorova senka.
## Tajni artefakt je latte: na traci sa gotovim kafama treba srusiti onu na kojoj ime pise kako treba. Bira samo jednom.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "Ahh. That smell.",
	"order": "The biggest one, please.",
	"professor": "NO COFFEE BEFORE MY EXAM!\nBREAK THAT MACHINE!",
	"cup": "Careful. Very hot.\nAnd very bouncy.",
	"sugar": "Too much sugar\nmakes you grumpy.",
	"rise": "I only asked\nfor one cup!",
	"petar": "Jovana! Into the big cup!\nI am holding the valve!",
	"launch": "This is not\nhow lattes work!",
	"top": "Dry floor.\nI missed you.",
	"barista": "LATTE FOR JOVA... JOAN...\nJUST TAKE ONE.",
	"which": "Only one of those is mine.",
	"wrong": "Who is %s?",
	"right": "They spelled it right!\nThat never happens.",
	"lift": "You took the fast way.\nI took the lift.",
	"film": "The film starts in five minutes.\nI got us two seats.",
	"go": "Then why are\nwe still here?",
	"popcorn": "Popcorn first.\nThat is the law.",
	"cancel": "TONIGHT'S FILM IS CANCELLED!\nGO HOME AND STUDY!",
	"shadows": "No film? Then we make one.\nI do the shadows, you do the jumping.",
	"bird": "This one is a bird.",
	"duck": "It is a lovely duck.",
	"dog": "And this is a dog.\nHold on to his nose!",
	"jaw": "That one is not mine!",
	"boss": "DOWN IN FRONT!\nI AM THE FILM NOW!",
	"idea": "If he lifts that hand,\nI am going with it.",
	"win": "Now YOU sit down.",
	"seats": "Best seats in the house.",
	"missed": "Did we miss\nthe whole film?",
	"were": "I think we were the film.",
}
const TOWER := Vector2(46, 66)
const UP := -70.0               # red na kome je gornji sprat
const CHECK := 69.6
const TOP_ROOM := Vector2(66, 102)
const BELT := Vector2(76.4, 88.4)
const LOBBY := Vector2(110, 136)
const HALL := Vector2(138, 210)
const ARENA := Vector2(210, 230)
const SEATS := Vector2(240, 260)
const BIG_CUP := 55.4
const CROWD := preload("res://assets/day07/crowd.png")
const BUCKET := preload("res://assets/day07/bucket.png")

static var intro_seen := false

var flood: Flood
var beans: Bean.Row
var belt: NameBelt
var big_cup: SteamCup
var petar: Petar
var prof: ShadowProf
var bird: Puppet
var dog: Puppet
var _scene := "cafe"
var _clock := 0.0
var _room: CafeRoom
var _latte: Sprite2D
var _latte_v := 0.0
var _lever: Sprite2D
var _beam := Node2D.new()
var _crowd := Node2D.new()
var _glow := Node2D.new()
var _bucket := Node2D.new()
var _light := 0.0               # koliko je projektor upaljen


func _init() -> void:
	backdrop.free()
	_room = CafeRoom.new()
	backdrop = _room


func _build() -> void:
	art = "day07"
	for n: String in ["cafe", "carpet", "stage", "shade"]:
		floor_art[n] = [tex(n), tex(n + "_edge")]
	_pits.visible = false
	zone = Vector2(0, TOWER.y) * T
	wall(-1, 1, -20)
	_ground_floor()
	_tower()
	_upstairs()
	_lobby()
	_film()
	_arena()
	_seats()
	_bucket.z_index = 32
	_bucket.draw.connect(_draw_bucket)
	add_child(_bucket)
	if Progress.checkpoint == DayCard.day and Progress.secret:
		_from_the_shadows()
	elif Progress.checkpoint == DayCard.day:
		player.position = Vector2((CHECK + 1.0) * T, UP * T)
		zone = TOP_ROOM * T
		wash.amount = 0.35
		flood.position.y = (UP + 2.0) * T
		_scene = "top"
		for k: String in ["order", "professor", "cup", "sugar", "rise", "petar", "top"]:
			_said[k] = true
	else:
		player.position = Vector2(3.4 * T, BASE)
		wash.amount = 1.0
		_said["start"] = intro_seen
		intro_seen = true


## Tajni checkpoint: projektor vec radi i Petar je kod njega. Ko izgubi na senkama krece odavde, a ko izgubi kod bosa, pravo pred njim.
func _from_the_shadows() -> void:
	player.position = Vector2(144.6 * T, BASE)
	zone = HALL * T
	wash.amount = 0.5
	flood.gone = true
	petar = add_thing(Petar.new(141.2 * T, BASE))
	_room.cinema = true
	_light = 1.0
	_scene = "film"
	for k: String in ["popcorn", "shadows"]:        # popcorn: Petar i dalje nosi kokice
		_said[k] = true
	if Progress.at_boss:
		player.position.x = (ARENA.x + 1.6) * T
		zone = ARENA * T
		wash.amount = 0.62
		for k: String in ["bird", "jaw", "dog", "half"]:
			_said[k] = true


# ---------------------------------------------------------------- slaganje: kafic

func _sign(at: Vector2, text: String, color: Color, z := 3, size := 2) -> void:
	var s := Node2D.new()
	s.position = at
	s.z_index = z
	s.scale = Vector2(size, size)
	s.draw.connect(func() -> void: Art.text(s, 1, -4, text, color, true, 1))
	add_child(s)


func _cup(x: float, row: float, power: float, kind := 0) -> SteamCup:
	return add_thing(SteamCup.new(Vector2(x, row) * T, power, kind))


func _sugar(x: float, a: float, b: float, row := 9.0) -> void:
	add_thing(Sugar.new(x * T, row * T, a * T, b * T))


func _drip(x: float, row: float, down: float, period := 1.7, phase := 0.0) -> void:
	add_thing(Drip.new(Vector2(x, row) * T, down * T, period, phase))


## Cev na plafonu iz koje vise slavine.
func _pipe(x0: float, x1: float, row: float) -> void:
	var p := Node2D.new()
	p.z_index = 5
	p.draw.connect(func() -> void:
		p.draw_rect(Rect2(x0 * T, row * T - 12, (x1 - x0) * T, 12), Art.INK)
		p.draw_rect(Rect2(x0 * T + 1, row * T - 11, (x1 - x0) * T - 2, 10), Color("8b95ab"))
		p.draw_rect(Rect2(x0 * T + 1, row * T - 10, (x1 - x0) * T - 2, 2), Color("cfd8e4"))
		for x in range(int(x0 * T) + 20, int(x1 * T) - 8, 64):
			p.draw_rect(Rect2(x, row * T - 14, 7, 16), Art.INK)
			p.draw_rect(Rect2(x + 1, row * T - 13, 5, 14), Color("5c6680")))
	add_child(p)


func _ground_floor() -> void:
	flood = add_thing(Flood.new(BASE + 16))
	ground(0, 14.4, 9, "cafe")
	prop("door", 0.2, 9, 1)
	prop("counter", 5.4, 9, 2)
	prop("plant", 12.4, 9, 2)
	for x: float in [4.4, 11.4]:
		prop("lamp", x, 1.4, 1)
	var board := Node2D.new()                       # tabla sa cenama
	board.position = Vector2(5.9 * T, 82)
	board.z_index = 1
	board.draw.connect(func() -> void:
		board.draw_rect(Rect2(0, 0, 144, 84), Color("5f3a2c"))
		board.draw_rect(Rect2(0, 0, 144, 2), Color("e0ac72"))
		board.draw_rect(Rect2(4, 4, 136, 76), Color("2f3d3b"))
		var rows: Array = [["COFFEE", "", "f8dd8b"], ["small", "2", "dfe6dc"], ["big", "3", "dfe6dc"], ["very big", "4", "dfe6dc"], ["exam week", "13", "ee9a8f"]]
		for i in rows.size():
			Art.text(board, 14, 10 + i * 14, rows[i][0], Color(rows[i][2] as String), i == 0)
			Art.text(board, 130, 10 + i * 14, rows[i][1], Color(rows[i][2] as String), false, 2))
	add_child(board)
	prop("speaker", 11.0, 4.6, 2)
	coin_row(8.6, 7.9, 3)
	# para je baci na sprat, preko prosute kafe
	_cup(17.0, 9.4, 870.0, 0)
	for i in 5:
		coins.append(Vector2(17.0, 5.6 - i * 1.2) * T)
	slab(19.6, 29.6, 2)
	prop("table", 20.4, 2, 1)
	prop("chair", 22.4, 2, 1, true)
	_sugar(25.4, 23.0, 28.6, 2)
	coin_row(23.4, 0.9, 4, 1.2)
	coin_arc(29.6, 32.6, 2.6, 0.6, 4)
	ground(31, 66, 9, "cafe")
	_pipe(32.6, 43.2, 3.0)
	for i in 3:
		_drip(34.8 + i * 3.4, 4.0, 9, 1.75, i * 0.55)
	coin_row(36.0, 7.9, 2, 0.9)
	coin_row(39.4, 7.9, 2, 0.9)
	box(43.6, 8, "cube")
	box(44.6, 8, "cube")
	box(44.6, 7, "cube")
	coin_row(44.4, 5.2, 2, 0.8)


## Penjanje: police, solje i medjuspratovi naizmenicno levo i desno, a odozdo raste kafa.
func _tower() -> void:
	wall(66, 1, UP, 12)
	plat(50, 6.2, "shelf")
	plat(54.4, 3.3, "packet")
	plat(58.8, 0.4, "shelf")
	coin_row(50.8, 5.0, 3, 0.7)
	coin_row(59.6, -0.8, 3, 0.7)
	slab(46, 57.6, -2.6)
	prop("plant", 56.0, -2.6, 1)
	_sugar(52.2, 50.4, 53.6, -2.6)
	_cup(48.3, -2.6, 925.0, 1)
	slab(51.2, 66, -10)
	prop("table", 53.0, -10, 1)
	_sugar(58.4, 55.4, 61.4, -10)
	_drip(60.4, -16.0, -10, 1.9)
	coin_row(54.0, -11.1, 4, 1.4)
	_cup(63.7, -10, 925.0, 2)
	slab(46, 61.2, -17.6)
	prop("chair", 59.6, -17.6, 1, true)
	_drip(57.2, -23.6, -17.6, 1.7)
	_drip(54.0, -23.6, -17.6, 1.7, 0.85)
	_pipe(52.6, 58.6, -24.6)
	coin_row(55.2, -18.7, 2, 0.8)
	plat(47.2, -20.8, "shelf")
	plat(51.6, -23.8, "packet")
	plat(47.2, -26.6, "shelf")
	coin_row(52.4, -25.0, 3, 0.7)
	# Petar i veliki aparat
	slab(51.2, 66, -29.4)
	prop("machine", 58.8, -29.4, 1)
	_sign(Vector2(58.8 * T + 63, -29.4 * T - 61), "PRESSURE", Color("fdeab0"), 2, 1)
	_lever = prop("lever", 57.5, -29.4, 3)
	_lever.region_enabled = true
	_lever.region_rect = Rect2(0, 0, 46, 46)
	big_cup = _cup(BIG_CUP, -29.4, 1500.0, 0)
	big_cup.manual = true
	big_cup.thrown.connect(_launched)
	for i in 15:
		coins.append(Vector2(BIG_CUP + sin(i * 0.8) * 0.5, -33.4 - i * 1.35) * T)
	slab(46, 53.0, -50)
	slab(57.8, 66, -50)
	coin_row(48.0, -51.1, 3)
	coin_row(60.6, -51.1, 3)
	for p: Array in [[53.9, -52.8, "packet"], [49.4, -55.6, "shelf"], [53.9, -58.4, "packet"], [58.6, -61.2, "shelf"], [54.2, -64.1, "packet"], [59.0, -66.9, "shelf"]]:
		plat(p[0], p[1], p[2])
		coin_row(p[0] + 0.8, p[1] - 1.1, 2, 1.2)
	slab(64.2, 66, UP)
	beans = add_thing(Bean.Row.new([58.0 * T, 52.9 * T, 63.2 * T, 57.6 * T, 48.4 * T], 1.75))


func _upstairs() -> void:
	slab(66, TOP_ROOM.y, UP)
	for x: float in [71.0, 79.0, 87.0, 95.0]:       # donji sprat se vidi ispod poda
		prop("lamp", x, UP + 2.06, 1)
	wall(TOP_ROOM.y, 1, UP - 20, UP + 1)
	prop("plant", 67.0, UP, 1)
	prop("speaker", 73.4, UP - 4.6, 2)
	belt = add_thing(NameBelt.new(Vector2(BELT.x * T, UP * T - 116), (BELT.y - BELT.x) * T))
	belt.picked.connect(_picked)
	if has_artifact:
		belt.on = false
		belt.hit = NameBelt.RIGHT
		belt._fall = 99.0
	prop("counter", 79.6, UP, 1)
	_sign(Vector2(82.35 * T, UP * T - 90), "PICK UP HERE", Color("f8dd8b"), 1)
	coin_row(76.6, UP - 1.1, 3)
	coin_row(86.4, UP - 1.1, 3)
	# sto za dvoje
	prop("chair", 92.4, UP, 1)
	prop("table", 93.6, UP, 1)
	prop("chair", 95.6, UP, 1, true)
	prop("lamp", 93.9, UP - 6.6, 1)
	prop("door", 98.4, UP, 1)
	_sign(Vector2(98.4 * T + 52, UP * T - 117), "CINEMA", Color("fdf3d4"), 2)


# ---------------------------------------------------------------- slaganje: bioskop

func _lobby() -> void:
	ground(LOBBY.x, LOBBY.y, 9, "carpet")
	wall(LOBBY.x - 1, 1, -20)
	wall(LOBBY.y, 1, -20)
	for i in 5:
		prop("k_wall", LOBBY.x + i * 6, 9, -8)
	prop("tickets", 113.0, 9, 1)
	_sign(Vector2(113.0 * T + 75, BASE - 135), "TICKETS", Color("fdeab0"), 2)
	prop("popcorn", 121.0, 9, 1)
	_sign(Vector2(121.0 * T + 46, BASE - 124), "POPCORN", Color("fdf3d4"), 2, 1)
	var names: Array[String] = ["THE LAST BUS", "PIGEON KING", "MANNEQUIN", "WHO? WHO?"]
	for i in 4:                                     # filmovi: stari poznanici
		var x: float = [118.1, 124.5, 127.1, 134.0][i]
		var s := prop("poster", x, 5.4, -7)
		s.region_enabled = true
		s.region_rect = Rect2(i * 70, 0, 70, 98)
		_sign(Vector2(x * T + 35, 5.4 * T - 13), names[i], Color("fdeab0"), -6, 1)
	prop("hall", 129.9, 9, 1)
	_sign(Vector2(129.9 * T + 62, BASE - 131), "HALL 1", Color("fdeab0"), 2)
	prop("rope", 127.6, 9, 2)
	coin_row(118.2, 7.9, 3)
	prop("speaker", 127.9, 1.6, 2)


## Senke: tlo je tamno, a iza je platno sa filmom. Slike su u boji, ali ih profesor drzi crno-bele do kraja.
func _film() -> void:
	ground(HALL.x, 157, 9, "stage")
	wall(HALL.x - 1, 1, -20)
	for i in 4:
		var s := prop(["film_a", "film_b", "film_c", "film_d"][i], 150.0 + i * 15.0, 9, -8)
		s.position.y = BASE + 26 - 420
	for x: float in [138.0, 147.2]:
		prop("curtain", x, 9, 3 if x > 140.0 else -6)
	prop("projector", 142.0, 9, 28)
	ground(168.6, 178, 7.4, "shade")
	ground(183.8, 192, 3.2, "shade")
	ground(203.8, 210, 6, "shade")
	bird = add_thing(Puppet.new(Vector2(159.2, 8.3) * T, Vector2(166.2, 7.5) * T))
	coin_arc(159.4, 166.0, 6.6, 0.8, 5)
	add_thing(Jaw.new(Vector2(172.4, 7.4) * T, 0.0))
	add_thing(Jaw.new(Vector2(175.8, 7.4) * T, Jaw.period() * 0.5))
	coin_row(173.6, 6.2, 2, 0.8)
	dog = add_thing(Puppet.new(Vector2(181.0, 7.4) * T, Vector2(181.0, 4.2) * T, true, 64.0))      # i kad je gore, sa ivice moze da se doskoci
	add_thing(Jaw.new(Vector2(187.8, 3.2) * T, 0.8))
	coin_row(185.0, 2.1, 2)
	coin_row(189.6, 2.1, 2)
	(add_thing(Puppet.new(Vector2(194.2, 4.0) * T, Vector2(201.6, 5.6) * T)) as Puppet).rest = 1.2
	(add_thing(Jaw.new(Vector2(198.0, 11.0) * T, 0.4, 222.0)) as Jaw).stay = 0.5
	coin_arc(194.6, 201.2, 2.9, 0.9, 5)
	coin_row(205.0, 4.9, 4)
	# svetlo iz projektora
	_beam.z_index = 3
	_beam.draw.connect(_draw_beam)
	add_child(_beam)
	_crowd.z_index = 34
	_crowd.draw.connect(_draw_crowd)
	add_child(_crowd)


func _arena() -> void:
	ground(ARENA.x, ARENA.y + 4, 9, "shade")
	wall(ARENA.y, 1, -20)
	var s := prop("film_e", ARENA.x, 9, -8)
	s.position.y = BASE + 26 - 420
	s.scale.x = 640.0 / 480.0
	prof = add_thing(ShadowProf.new((ARENA.x + ARENA.y) / 2 * T, ARENA.x * T, ARENA.y * T))
	prof.hurt.connect(func() -> void: wash.spread(minf(wash.amount + 0.12, 0.9), prof.position + Vector2(0, -180), 0.6))
	prof.beaten.connect(_prof_done)


## Kraj: dva mesta, gledamo ih spreda.
func _seats() -> void:
	ground(SEATS.x - 6, SEATS.y + 6, 9, "carpet")       # sire od sobe, zbog telefona
	for i in range(-1, 5):
		prop("k_wall", SEATS.x + i * 6, 9, -8)
	var mid := (SEATS.x + SEATS.y) / 2
	for row in 2:
		for i in 11:
			var x := mid + (i - 5 - (0.5 if row == 0 else 0.0)) * 2.9
			if x > SEATS.x - 5.0:
				prop("seat_far", x - 1.2, 8.0 - (1 - row) * 1.3, -5 + row * 2)
	for i in 10:
		var x := mid + (i - 4.5) * 2.75
		prop("seat_back", x - 1.2, 9.5, 2)
		prop("seat_front", x - 1.2, 9.7, 31)
	_glow.z_index = 45
	_glow.draw.connect(_draw_glow)
	add_child(_glow)


func _draw_beam() -> void:
	if _light <= 0.0 or view.position.x > 152 * T:
		return
	var from := Vector2(142.0 * T + 86, BASE - 42)
	var a := (0.24 + 0.05 * sin(time * 31.0)) * _light
	for k: float in [1.0, 0.7, 0.4]:
		_beam.draw_colored_polygon(PackedVector2Array([from + Vector2(0, -4), Vector2(158 * T, BASE - 60 - 260 * k), Vector2(158 * T, BASE - 60 + 90 * k), from + Vector2(0, 4)]), Color(1.0, 0.96, 0.82, a / 3.0))


func _draw_crowd() -> void:
	if view.end.x < 150 * T or view.position.x > ARENA.y * T:
		return
	var from := view.position.x - fposmod(roundf(view.position.x * 1.0), 640.0)
	var bob := roundf(absf(sin(time * 9.0)) * -4.0) if prof.state == "done" else 0.0
	for i in 2:
		if from + i * 640 > 149 * T:
			_crowd.draw_texture(CROWD, Vector2(from + i * 640, BOTTOM - 40 + bob))


## Svetlo sa platna im igra po licu.
func _draw_glow() -> void:
	if view.position.x < SEATS.x * T - 100:
		return
	var c: Color = [Color("ffe9b0"), Color("a8d8ff"), Color("ffc2cf"), Color("c9f0c4")][int(time * 0.9) % 4]
	c.a = 0.07 + 0.03 * sin(time * 17.0)
	_glow.draw_rect(view.grow(4), c)
	for k: float in [1.0, 0.66, 0.33]:              # projektor iza njih
		var at := Vector2((SEATS.x + SEATS.y) / 2 * T, 14)
		_glow.draw_colored_polygon(PackedVector2Array([at, at + Vector2(-330 * k, 360), at + Vector2(330 * k, 360)]), Color(1.0, 0.97, 0.86, 0.035))


func _draw_bucket() -> void:
	if petar and _said.get("popcorn", false):
		var at := petar.position + (Vector2(-59, -40) if _scene == "seats" else Vector2(-13 if petar.flip else 13, -44) + Vector2(-15, 0))
		_bucket.draw_texture(BUCKET, at.round())


# ---------------------------------------------------------------- dogadjaji

func _physics_process(delta: float) -> void:
	super(delta)
	_beam.queue_redraw()
	_crowd.queue_redraw()
	_glow.queue_redraw()
	_bucket.queue_redraw()


func _story(delta: float) -> void:
	_clock += delta
	var x := player.position.x / T
	var row := player.position.y / T
	match _scene:
		"cafe":
			_cafe(x)
		"tower":
			_climb(x, row)
		"top":
			_top(x)
		"table":
			_table()
		"lobby":
			_in_lobby(x)
		"film":
			_in_film(x)
		"boss":
			_boss()
		"seats":
			_sitting()
	_drop_latte(delta)
	if petar and petar.position.y > UP * T + 40.0 and _scene in ["lobby", "film"] and x < 134.0:
		if absf(player.position.x - petar.position.x) > 74.0:
			petar.goal = player.position.x - signf(player.position.x - petar.position.x) * 52.0


func _voice(at: Vector2) -> Node2D:
	var n := Node2D.new()
	n.position = at
	add_child(n)
	return n


func _cafe(x: float) -> void:
	if _clock > 0.7 and _once("start"):
		say(player, 84, SAY.start, 1.8)
	if x > 6.6 and _once("order"):
		Sound.play("shop", 0.8)
		say(player, 84, SAY.order, 1.8)
	if x > 11.0 and _once("professor"):
		say(_voice(Vector2(11.7, 3.4) * T), 0, SAY.professor, 2.8)
		Sound.play("dingdong", 0.6)
		wash.spread(0.0, Vector2(11.7, 4.0) * T)
		_later(1.0, func() -> void:
			Sound.play("crash", 0.7)
			Sound.play("steam")
			shake(4.0, 0.4))
	if x > 13.6 and _said.get("professor", false) and _later_free() and x < 16.0 and _once("cup"):
		say(player, 84, SAY.cup, 2.4)
	if x > 19.8 and row_is(2.0) and _once("sugar"):
		say(player, 84, SAY.sugar, 2.2)
	if x > TOWER.x + 1.6 and player.is_on_floor():
		_scene = "tower"
		zone = TOWER * T
		wall(TOWER.x - 1, 1, UP)
		flood.position.y = BOTTOM + 30.0
		flood.start()
		Sound.play("flood")
		Sound.play("crash", 0.5)
		shake(3.0, 0.8)
		say(player, 84, SAY.rise, 2.0)


## Niko trenutno ne prica.
func _later_free() -> bool:
	return not _bubbles.any(func(b: Bubble) -> bool: return b._life > 0.4)


func row_is(r: float) -> bool:
	return player.is_on_floor() and absf(player.position.y - r * T) < 8.0


func _climb(x: float, row: float) -> void:
	if row < -22.0 and not petar:
		petar = add_thing(Petar.new(58.7 * T, -29.4 * T))
		petar.flip = true
	if petar and row < -26.0 and _once("petar"):
		petar.waving = true
		say(petar, 88, SAY.petar, 2.8)
		_later(2.0, func() -> void: petar.waving = false)
	# Petar drzi ventil: dok ne poleti, kafa staje ispod ovog sprata
	flood.limit = -29.4 * T + 54.0 if not _said.get("launch", false) else (UP + 2.0) * T
	if petar and big_cup.holds(player) and _once("lever"):
		petar.waving = false
		petar.flip = true
		Sound.play("lever")
		_lever.region_rect.position.x = 46
		_later(0.12, func() -> void: _lever.region_rect.position.x = 92)
		_later(0.25, big_cup.start)
	if row < -49.0 and player.is_on_floor():
		beans.on = true
	if x > 66.6 and row_is(UP):
		_scene = "top"
		_clock = 0.0
		beans.on = false
		zone = TOP_ROOM * T
		wall(65.4, 0.5, UP - 20, UP + 1)
		checkpoint(Vector2(CHECK * T, UP * T - 60))
		wash.spread(0.35, player.position + Vector2(0, -36))


func _launched() -> void:
	_said["launch"] = true
	flood.speed = 41.0
	shake(4.0, 0.3)
	_later(0.35, func() -> void: say(player, 84, SAY.launch, 1.8))


# ---------------------------------------------------------------- gornji sprat

func _top(x: float) -> void:
	if _clock > 0.5 and _once("top"):
		say(player, 84, SAY.top, 2.0)
	if x > 74.0 and _clock > 2.6 and not has_artifact and belt.on and _once("barista"):
		Sound.play("shop", 0.8)
		say(_voice(Vector2(74.1, UP - 5.8) * T), 0, SAY.barista, 2.8)
		_later(3.0, func() -> void:
			if belt.on:
				say(player, 84, SAY.which, 2.2))
	if not petar or petar.position.x < TOP_ROOM.x * T:
		if petar:
			petar.gone = true
		petar = add_thing(Petar.new(96.9 * T, UP * T))
		petar.flip = true
	if x > 92.6 and player.is_on_floor() and not _latte:
		_scene = "table"
		_clock = 0.0
		player.control = false
		player.auto_dir = 0.0
		player.stop()
		player.facing = 1
		say(petar, 88, SAY.lift, 2.2)


func _picked(name: String, at: Vector2) -> void:
	if name == NameBelt.NAMES[NameBelt.RIGHT]:
		Sound.play("shop")
		_latte = prop("paper", 0, 0, 26)
		_latte.region_enabled = true
		_latte.region_rect = Rect2(34, 0, 34, 42)
		_latte.position = at - Vector2(17, 8)
		_latte_v = -150.0
	else:
		Sound.play("wrong")
		fx.burst(at, 14, Color("c08850"), 90.0, 300.0, 3, 0.7)
		say(player, 84, SAY.wrong % name, 2.2)


func _drop_latte(delta: float) -> void:
	if not _latte:
		return
	_latte_v += 620.0 * delta
	_latte.position.y = minf(_latte.position.y + _latte_v * delta, UP * T - 42)
	if has_artifact or player.dead or not Rect2(_latte.position, Vector2(34, 42)).grow(3).intersects(player.rect()) or _latte_v < 0.0:
		return
	var at := _latte.position + Vector2(17, 21)
	_latte.queue_free()
	_latte = null
	take_artifact(at)
	hud.toast("", 0.0)
	player.control = false
	player.stop()
	var close := Reveal.new(tex("latte_big"), get_canvas_transform() * at, 34.0)
	add_child(close)
	close.closed.connect(func() -> void:
		player.control = true
		hud.toast("Secret artifact found")
		_later(1.9, func() -> void:
			if _scene == "top":
				say(player, 84, SAY.right, 2.4)))


func _table() -> void:
	if _clock > 2.4 and _once("film"):
		say(petar, 88, SAY.film, 2.8)
	if _clock > 5.4 and _once("go"):
		say(player, 84, SAY.go, 1.8)
	if _clock > 7.2 and _once("leave"):
		Sound.play("shop", 0.6)
		_travel(112.4, LOBBY * T, 9.0, func() -> void:
			_room.cinema = true
			flood.gone = true
			_scene = "lobby"
			_clock = 0.0
			petar.position = Vector2(111.0 * T, BASE)
			petar.flip = false)


# ---------------------------------------------------------------- bioskop

func _in_lobby(x: float) -> void:
	if x > 120.4 and _once("popcorn"):
		Sound.play("eat", 0.7)
		fx.burst(Vector2(122.4 * T, BASE - 96), 16, Color("fbf3df"), 90.0, 220.0, 3, 0.9)
		say(player, 84, SAY.popcorn, 2.2)
	if x > 126.0 and _once("cancel"):
		Sound.play("dingdong", 0.6)
		say(_voice(Vector2(128.5, 0.6) * T), 0, SAY.cancel, 2.8)
	if x > 131.4 and player.is_on_floor() and _once("hall"):
		Sound.play("shutter", 0.5)
		_travel(144.6, HALL * T, 9.0, func() -> void:
			_scene = "film"
			_clock = 0.0
			petar.goal = INF
			petar.position = Vector2(141.2 * T, BASE)
			petar.flip = false)


func _in_film(x: float) -> void:
	if _clock > 0.4 and _once("shadows"):
		secret_checkpoint()
		say(petar, 88, SAY.shadows, 3.6)
		_later(1.4, func() -> void:
			Sound.play("reel")
			Sound.play("color", 0.7)
			wash.spread(0.5, Vector2(150 * T, BASE - 100))
			create_tween().tween_property(self, "_light", 1.0, 0.5))
	if x > 154.6 and _later_free() and _once("bird"):
		say(bird, 44, SAY.bird, 1.9)
		_later(2.0, func() -> void: say(player, 84, SAY.duck, 2.0))
	if x > 169.4 and player.is_on_floor() and _once("jaw"):
		say(_voice(Vector2(172.4, 4.0) * T), 0, SAY.jaw, 2.0)
	if x > 176.6 and _once("dog"):
		say(dog, 40, SAY.dog, 2.2)
	if x > 184.0 and _once("half"):
		wash.spread(0.62, player.position + Vector2(0, -36))
	if x > ARENA.x + 1.4 and row_is(9.0):
		secret_checkpoint(true)
		_scene = "boss"
		_clock = 0.0
		zone = ARENA * T
		wall(ARENA.x - 1, 1, -20)
		player.control = false
		player.stop()
		player.facing = 1
		Sound.play("alley", 0.7)
		say(_voice(prof.position + Vector2(0, -206)), 0, SAY.boss, 2.6)


func _boss() -> void:
	if _clock > 2.7 and _once("fight"):
		prof.start()
		player.control = true
	if prof.state == "down" and _once("idea"):
		say(player, 84, SAY.idea, 2.6)
	if prof.state != "done" and _said.get("fight", false):
		hud.meter = "THE SHADOW"
		hud.meter_left = prof.hp


func _prof_done() -> void:
	hud.meter = ""
	Sound.play("win")
	wash.spread(1.0, prof.position + Vector2(0, -150))
	_later(0.8, func() -> void:
		Sound.play("clap")
		say(player, 84, SAY.win, 2.2))
	_later(2.6, func() -> void: Sound.play("clap"))
	_later(3.8, func() -> void:
		player.front = true
		_travel(248.6, SEATS * T, 9.0, func() -> void:
			player.control = false
			player.stop()
			_scene = "seats"
			_clock = 0.0
			petar.goal = INF
			petar.position = Vector2(251.35 * T, BASE)
			petar.front = true))


func _sitting() -> void:
	if int(_clock * 1.6) != int((_clock - get_physics_process_delta_time()) * 1.6):
		Sound.play("reel", 0.25)
	if _clock > 1.0 and _once("seats"):
		say(petar, 88, SAY.seats, 2.0)
	if _clock > 3.4 and _once("missed"):
		say(player, 84, SAY.missed, 2.0)
	if _clock > 5.8 and _once("were"):
		say(petar, 88, SAY.were, 2.4)
	if _clock > 7.8 and _once("card"):
		Sound.play("win")
		fx.burst(Vector2(250 * T, 9.0 * T - 90), 34, Art.WARM, 140.0, 90.0, 2, 1.2)
		hud.card("Day 7 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
	if _clock > 11.0 and _once("home"):
		finish()


## U kojoj je zoni polje x (za provere).
func zone_at(x: float) -> Vector2:
	_room.cinema = x > 104.0
	for z: Vector2 in [TOP_ROOM, LOBBY, HALL, ARENA, SEATS]:
		if x >= z.x and x <= z.y:
			return z * T
	return TOWER * T if x >= TOWER.x else Vector2(0, TOWER.y) * T
