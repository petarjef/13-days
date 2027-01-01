extends Level
## 2. dan: fakultet. Neko je otvorio sve prozore, pa promaja nosi papire i Jovanu.
## Redom: dvoriste, hol, atrijum sa avionima, fotokopirnica, aparat za kafu (checkpoint), hodnik na spratu, stepeniste, amfiteatar.
## Tajni artefakt je indeks: dobija ga ko u studentskoj sluzbi stvarno saceka red.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "Second day.\nThis time I know the way.",
	"locked": "Locked?",
	"gust": "The wind opened it?!\nThat is some draft.",
	"inside": "Who opened all the windows?!",
	"professor": "ATTENTION! Every classroom\nhas an exam. Every day!",
	"planes": "Somebody had time to fold.",
	"copy": "Who left the copier running?",
	"coffee": "Coffee. Now I can think.",
	"lockers": "I can hide behind the lockers.",
	"tailwind": "Finally, the wind is on my side.",
	"ticket": "Number 13. Of course.",
	"student": "I have been here since Monday.",
	"cut": "Back of the line!",
	"index": "Number 13! Here you go,\nyour student book.",
	"index_again": "You already have your student book.",
	"amph": "So this is where it blows from.",
	"window": "Two more windows!",
	"last": "One more, up there!",
	"calm": "No more wind!\nNext stop: the library.",
}
const BOARD: Array[String] = ["EXAM TODAY", "EXAM TOMORROW", "EXAM FOREVER"]
## Sobe, u poljima (x od, x do) i visina plafona u pikselima.
const YARD := Vector2(0, 40)
const HALL := Vector2(50, 176)
const FLOOR_2 := Vector2(180, 258)
const STAIRS := Vector2(262, 282)
const AMPH := Vector2(292, 318)
const OFFICE := Vector2(330, 352)
const COPY := Vector2(360, 396)
const CEILING := {HALL: -63.0, FLOOR_2: -63.0, STAIRS: -735.0, AMPH: -171.0, OFFICE: -63.0, COPY: -63.0}
const DOOR := 30.0
const CHECK := 184.5
const OFFICE_DOOR := 201.0

static var intro_seen := false

var entrance: Sprite2D
var front_door: Alley
var machine: Sprite2D
var poster: Node2D
var head_wind: Draft
var tail_wind: Draft
var storm: Draft
var last_lift: Draft
var line: WaitingLine
var clerk: Node2D
var whirl: Whirl
var windows: Array[OpenWindow] = []
var exit_door: Alley
var _scene := "play"
var _clock := 0.0
var _step := 0
var _cabinets: Array[Rect2] = []
var _stream := 0.0
var _gusty := false
var _clerk_wave := 0.0
var _clerk_pic: Texture2D
var _mask := Node2D.new()


func _build() -> void:
	art = "day02"
	floor_art = {"hall": [tex("hall"), tex("hall_edge")], "wood": [tex("wood"), tex("wood_edge")]}
	pit_art = tex("hall")
	_mask.z_index = 64
	_mask.draw.connect(_draw_mask)
	add_child(_mask)
	_yard()
	_hall()
	_atrium()
	_copy_room()
	_corridor()
	_stairs()
	_amphitheatre()
	_office()
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # tajni: na vratima amfiteatra
		zone = (AMPH if far else FLOOR_2) * T
		player.position = Vector2((AMPH.x + 1.8) * T if far else CHECK * T + 30, BASE)
		wash.amount = 0.5 if far else 0.35
		for k: String in ["inside", "professor", "planes", "copy", "coffee"]:
			_said[k] = true
	else:
		zone = YARD * T
		player.position = Vector2(4 * T, BASE)
		wash.amount = 1.0
		_said["start"] = intro_seen
		intro_seen = true


# ---------------------------------------------------------------- sobe

## Red zidova, svaki je 6 polja, i zidovi na krajevima sobe.
func _room(z: Vector2, names: Array[String]) -> void:
	for i in names.size():
		prop(names[i], z.x + i * 6, 9, -8)
	wall(z.x - 1, 1, -40)
	wall(z.y, 1, -40)


func _door(x: float, row: float, sign_text: String, to: Callable) -> Alley:
	var a: Alley = add_thing(Alley.new(x * T))
	a.position.y = row * T
	a.sign_text = sign_text
	a.sign_up = 146.0
	a.entered.connect(to)
	return a


func _window(x: float) -> void:
	var w: OpenWindow = add_thing(OpenWindow.new(x * T, BASE - 28))
	w.open = false


## Orman u hodniku: preko njega se skace, a levo od njega nema vetra.
func _cabinet(x: float) -> void:
	prop("cabinet", x, 9, 6).position.y = BASE - 64
	_body(Rect2(x * T, BASE - 64, T, 64))
	_cabinets.append(Rect2(x * T, BASE - 64, T, 64))
	head_wind.shelters.append(Rect2(x * T - 58, BASE - 66, 66, 70))


func _yard() -> void:
	wall(-1)
	ground(-20, 44)
	wall(40)
	houses(-20, 16, ["house_c", "house_a", "house_b", "house_d", "house_c", "house_e"])
	prop("tree_a", 0.6)
	prop("lamp", 7)
	prop("bench", 8.6)
	box(12, 8, "barrier")
	coin_arc(10.6, 14.6, 7.6, 2.0)
	prop("tree_b", 14.2)
	# isti fakultet kao na kraju 1. dana
	prop("steps", 35.7, 9, -6)
	prop("faculty", DOOR - 9, 9, -7)
	entrance = prop("entrance", 0, 9, -6)
	entrance.hframes = 3
	entrance.position.x = DOOR * T - 35
	var plate := Node2D.new()
	plate.position = Vector2(DOOR * T - 48, BASE - 108)
	plate.z_index = -7
	plate.draw.connect(func() -> void:
		Art.text(plate, 0, 0, "Faculty of Economics", Art.PAPER)
		Art.text(plate, 0, 9, "and Business", Art.PAPER))
	add_child(plate)
	prop("yard", 19.2, 9, 1).position.y = BASE
	prop("gate", 18.8, 9, 1)
	prop("gate", 36.2, 9, 1, true)
	prop("fountain", 23.1, 9, 1)
	prop("bush", 28.0, 9, 0)
	prop("bush", 31.2, 9, 0)
	add_thing(Flyer.new(18 * T, 8.1 * T, 16 * T, 21 * T))
	coin_row(21, 5.4, 3)
	add_thing(Flyer.new(25 * T, 6.6 * T, 23.5 * T, 27 * T, 1.0))
	front_door = add_thing(Alley.new(DOOR * T))
	front_door.open = false
	front_door.entered.connect(func() -> void:
		_travel(HALL.x + 2.5, HALL * T, 9.0, func() -> void: wash.amount = 0.0))


func _hall() -> void:
	_room(HALL, ["w_plain", "w_blank", "w_blank", "w_board", "w_blank", "w_plain", "w_blank", "w_board", "w_window",
		"w_glass", "w_glass", "w_glass", "w_glass", "w_glass", "w_glass", "w_glass", "w_glass", "w_blank", "w_board", "w_door", "w_window"])
	ground(50, 72, 9, "hall")
	prop("plant", 54.6)
	_window(59)
	_window(65)
	add_thing(Draft.new(Rect2(56 * T, -60, 13 * T, 408), Vector2(-115, 0), 1.8, 2.2, 0.6))
	add_thing(Flyer.new(64 * T, 8.3 * T, 61 * T, 67 * T))
	coin_row(61, 6.4, 3)
	prop("tape", 71, 9)
	coin_arc(71.4, 74.6, 7.4, 1.6)
	ground(74, 90, 9, "hall")
	poster = Node2D.new()
	poster.position = Vector2(78.2 * T, BASE - 96)
	add_child(poster)
	prop("poster", 77.5, 6.6, -6)
	add_thing(Paper.new(79 * T, 76 * T, 82 * T))
	# prvi put je promaja dize: bez nje ne moze na galeriju
	var s := prop("grate", 87, 9, 1)
	s.position.y = BASE - 1
	add_thing(Draft.new(Rect2(87 * T, 3.2 * T, 3 * T, 5.8 * T), Vector2(0, -300)))
	for i in 4:
		coins.append(Vector2(88.5 * T, (7.4 - i * 1.1) * T))
	ground(90, 106, 5, "hall")
	prop("plant", 91, 5)
	box(95, 4, "books")
	add_thing(Flyer.new(100 * T, 4.3 * T, 97 * T, 104 * T))
	coin_row(98.5, 2.4, 3)


func _atrium() -> void:
	for x in range(106, 150, 6):
		prop("rail", x, 9, -7)
	var first: Planes = add_thing(Planes.new(103 * T, 123.4 * T, 5.7 * T))
	first.prefill()
	add_thing(Flyer.new(112 * T, 5.1 * T, 112 * T, 112 * T))
	coin_arc(110.6, 114.2, 4.0, 1.4)
	add_thing(Flyer.new(118 * T, 4.7 * T, 118 * T, 118 * T, 1.4))
	ground(122, 126, 6.5, "hall")
	coin_row(123, 5.2, 3)
	# promaja usred provalije
	add_thing(Draft.new(Rect2(127.6 * T, 2.4 * T, 3.4 * T, 9.6 * T), Vector2(0, -320)))
	for i in 3:
		coins.append(Vector2(129.3 * T, (5.6 - i * 1.2) * T))
	plat(132.4, 3.8)
	plat(135.4, 3.8, "plank_short")
	coin_row(133, 2.6, 3)
	var second: Planes = add_thing(Planes.new(132 * T, 151.2 * T, 5.8 * T, 130.0, 2.1))
	second.prefill()
	add_thing(Flyer.new(144 * T, 5.1 * T, 144 * T, 144 * T, 0.7))
	coin_row(143, 3.4, 3)
	ground(150, 153, 7, "hall")
	ground(153, 176, 9, "hall")
	prop("plant", 157.4)
	add_thing(Paper.new(161 * T, 158.5 * T, 164 * T))
	coin_row(159, 6.6, 3)
	prop("bench", 171)
	_door(167, 9, "COPY ROOM", func() -> void: _travel(COPY.x + 3, COPY * T))


## Kopir izbacuje papire, a ona skace sa jednog na drugi. Ko padne nije izgubio zivot, samo se vrati do promaje.
func _copy_room() -> void:
	_room(COPY, ["w_door", "w_blank", "w_board", "w_plain", "w_blank", "w_door"])
	ground(360, 371, 9, "hall")
	prop("grate", 368, 9, 1).position.y = BASE - 1
	add_thing(Draft.new(Rect2(368 * T, 3.2 * T, 3 * T, 5.8 * T), Vector2(0, -300)))
	for i in 3:
		coins.append(Vector2(369.5 * T, (7.2 - i * 1.2) * T))
	ground(371, 374, 5, "hall")
	ground(374, 383, 9, "hall")
	ground(383, 396, 5, "hall")
	# iz jame je ova promaja vrati na ivicu
	add_thing(Draft.new(Rect2(374 * T, 4.75 * T, 3 * T, 4.25 * T), Vector2(0, -300)))
	prop("grate", 374, 9, 1).position.y = BASE - 1
	coin_arc(376, 382, 4.0, 1.8, 7)
	prop("slot", 382.55, 7, 2).position.y = 5.1 * T
	var c: Copier = add_thing(Copier.new(Vector2(386.4 * T, 5 * T), Vector2(382.7 * T, 6.2 * T), 377.4 * T))
	c.prefill()
	prop("plant", 389, 5)
	prop("door", 391.9, 5, -7)
	_door(393, 5, "2nd FLOOR", func() -> void: _travel(FLOOR_2.x + 3, FLOOR_2 * T))


func _corridor() -> void:
	_room(FLOOR_2, ["w_door", "w_blank", "w_board", "w_door", "w_window", "w_blank", "w_blank", "w_window", "w_board", "w_window", "w_plain", "w_door", "w_plain"])
	ground(180, 195, 9, "hall")
	ground(198, 206, 9, "hall")
	ground(208.6, 222, 9, "hall")
	# prvo duva u lice: na mahove, sa papirima, a iza ormana je zavetrina
	machine = prop("machine", CHECK, 9, 1)
	head_wind = add_thing(Draft.new(Rect2(188 * T, -60, 25 * T, 408), Vector2(-150, 0), 2.3, 2.3))
	_window(190)
	_cabinet(192)
	_cabinet(203)
	_cabinet(211)
	prop("tape", 194.2)
	prop("tape", 208.8)
	coin_row(189, 6.4, 3)
	coin_arc(195, 198, 7.2, 1.6)
	coin_arc(205.4, 209.2, 6.8, 1.4)
	add_thing(Slam.new(214 * T, head_wind))
	_door(OFFICE_DOOR, 9, "STUDENT OFFICE", func() -> void: _travel(OFFICE.x + 3, OFFICE * T))
	# pa u ledja: samo sa vetrom moze preko sirokih rupa
	tail_wind = add_thing(Draft.new(Rect2(216 * T, -60, 24 * T, 408), Vector2(155, 0), 2.4, 1.7))
	_window(219)
	prop("tape", 221)
	coin_arc(221.6, 227.4, 7.2, 2.4, 7)
	ground(227, 232, 9, "hall")
	coin_arc(231.6, 237.4, 7.2, 2.4, 7)
	ground(237, 258, 9, "hall")
	add_thing(Slam.new(241 * T, tail_wind))
	add_thing(Stamp.new(245 * T, 243.4 * T, 247.4 * T))
	_door(249, 9, "STAIRS", func() -> void: _travel(STAIRS.x + 1.6, STAIRS * T, 9.0, func() -> void: wash.amount = maxf(wash.amount, 0.5)))
	prop("plant", 254)


func _stairs() -> void:
	for i in 4:
		prop("stairwell", STAIRS.x, 9 - i * 8, -8)
	wall(STAIRS.x - 1, 1, -40)
	wall(STAIRS.y, 1, -40)
	ground(262, 282, 9, "hall")
	prop("grate", 265, 9, 1).position.y = BASE - 1
	add_thing(Draft.new(Rect2(265 * T, 2.2 * T, 3 * T, 6.8 * T), Vector2(0, -320)))
	add_thing(Paper.new(274 * T, 271 * T, 279 * T))
	plat(268.8, 3)
	coin_row(269.4, 1.8, 3)
	plat(273.4, 0.6)
	# papiri lete iznad glave: na dasci je mirno, a za skok treba sacekati da prodju
	add_thing(Flyer.new(275 * T, -3.0 * T, 272.5 * T, 277 * T))
	# drugi stub duva na mahove, polazi se sa daske
	plat(278.2, -1.4)
	prop("grate", 278.2, -1.4, 7)
	add_thing(Draft.new(Rect2(278.2 * T, -8.4 * T, 3 * T, 7.1 * T), Vector2(0, -330), 2.6, 1.5))
	for i in 4:
		coins.append(Vector2(279.7 * T, (-3.4 - i * 1.2) * T))
	plat(273.6, -7.4)
	add_thing(Flyer.new(272 * T, -12.0 * T, 270 * T, 275 * T, 0.7))
	plat(269.0, -9.6)
	coin_row(269.6, -10.8, 3)
	plat(264.4, -11.8)
	plat(268.6, -14)
	plat(271.6, -14)
	prop("door", 271.98, -14, 1)
	_door(273.1, -14, "LECTURE HALL", func() -> void: _travel(AMPH.x + 1.8, AMPH * T))


func _amphitheatre() -> void:
	prop("amph", AMPH.x, 9, -8)
	wall(AMPH.x - 1, 1, -40)
	wall(AMPH.y, 1, -40)
	var rows := [[292, 304, 9], [304, 307, 8], [307, 310, 7], [310, 313, 6], [313, 318, 5]]
	for r: Array in rows:
		ground(r[0], r[1], r[2], "wood")
		if r[2] < 9 and r[2] > 5:
			prop("pew", r[0] + 0.8, r[2], -5)
	prop("door", AMPH.x + 0.7, 9, -7)
	var chalk := Node2D.new()                       # tabla je na polju AMPH + (111..309) px
	chalk.position = Vector2(AMPH.x * T + 210, 128)
	chalk.z_index = -7
	chalk.scale = Vector2(2, 2)
	chalk.draw.connect(func() -> void:
		for i in 3:
			Art.text(chalk, 0, i * 14, BOARD[i], Color("d9e4da"), false, 1))
	add_child(chalk)
	for at: Vector2 in [Vector2(314.0, 5), Vector2(303.7, 5.2), Vector2(298.6, 1.8)]:
		var w: OpenWindow = add_thing(OpenWindow.new(at.x * T, at.y * T))
		w.closed.connect(_window_closed)
		windows.append(w)
	plat(302.2, 5.2)
	plat(297.1, 1.8)
	storm = add_thing(Draft.new(Rect2(AMPH.x * T, -160, 26 * T, 450), Vector2(-66, 0)))
	storm.on = false
	last_lift = add_thing(Draft.new(Rect2(293.8 * T, 0.8 * T, 2.8 * T, 8.2 * T), Vector2(0, -320)))
	last_lift.on = false
	windows[2].open = false                         # do njega se stize tek kad duva samo on
	prop("door", 315.75, 5, -6)
	exit_door = _door(316.87, 5, "LIBRARY", _go_out)
	exit_door.open = false


func _office() -> void:
	prop("office", OFFICE.x, 9, -8)
	wall(OFFICE.x - 1, 1, -40)
	wall(OFFICE.y, 1, -40)
	ground(OFFICE.x, OFFICE.y, 9, "hall")
	prop("door", OFFICE.x + 2, 9, -7)
	_door(OFFICE.x + 3.1, 9, "EXIT", func() -> void: _travel(OFFICE_DOOR, FLOOR_2 * T))
	prop("plant", OFFICE.x + 5)
	var left := OFFICE.x * T
	var board := Node2D.new()                       # uputstvo na zidu: jedini nagovestaj
	board.position = Vector2(left + 200, 18)
	board.z_index = -6
	board.scale = Vector2(2, 2)
	board.draw.connect(func() -> void:
		board.draw_rect(Rect2(-5, -1, 112, 28), Art.INK)
		board.draw_rect(Rect2(-4, 0, 110, 26), Color("3f6a9a"))
		board.draw_rect(Rect2(-4, 0, 110, 1), Color("7fa6cc"))
		Art.text(board, 51, 4, "Please join the line.", Art.PAPER, false, 1)
		Art.text(board, 51, 15, "We will call you.", Art.PAPER, false, 1))
	add_child(board)
	_clerk_pic = tex("clerk")
	clerk = Node2D.new()
	clerk.position = Vector2(left + 574, 215)
	clerk.z_index = 27
	clerk.draw.connect(func() -> void:
		var f := 1 + int(time * 5.0) % 2 if _clerk_wave > 0.0 else 0
		clerk.draw_texture_rect_region(_clerk_pic, Rect2(-24, -46, 48, 46), Rect2(f * 48, 0, 48, 46)))
	add_child(clerk)
	line = add_thing(WaitingLine.new(Vector2(left + 486, 107), left + 530, left + 99, [tex("student_a"), tex("student_b"), tex("student_c")]))
	if has_artifact:
		line.done = true
		line.number = 13
		return
	line.start()
	line.joined.connect(func() -> void:
		if _once("ticket"):
			say(player, 84, SAY.ticket, 2.2)
			_later(4.0, func() -> void:
				if not line.people.is_empty():
					say(line.people.back(), 84, SAY.student, 2.8)))
	line.cut.connect(func() -> void: say(clerk, 56, SAY.cut, 2.2))
	line.called.connect(_give_index)


# ---------------------------------------------------------------- dogadjaji

func _story(delta: float) -> void:
	_clock += delta
	_clerk_wave -= delta
	clerk.queue_redraw()
	_mask.queue_redraw()
	var x := player.position.x / T
	if _scene == "home":
		_go_home()
		return
	if x < 48.0:
		_at_the_door(x)
	elif x < HALL.y + 1:
		_in_the_hall(x)
	elif x < FLOOR_2.y + 1:
		_blow_papers(x, delta)
	elif x > AMPH.x - 1 and x < AMPH.y + 1:
		_in_the_amph(x)
	elif x > COPY.x - 1:
		if x > COPY.x + 4.5 and _once("copy"):
			say(player, 84, SAY.copy, 2.4)
	elif x > OFFICE.x + 12 and has_artifact and line.done and _once("index_again") and not _said.get("ticket", false):
		say(clerk, 56, SAY.index_again, 2.6)


## Ulaz je zatvoren, a onda ga promaja iznutra otvori uz tresak i izbaci papire.
func _at_the_door(x: float) -> void:
	if _clock > 0.7 and _once("start"):
		say(player, 84, SAY.start, 3.0)
	if absf(x - DOOR) < 1.9 and player.is_on_floor() and _once("locked"):
		say(player, 84, SAY.locked, 1.5)
		Sound.play("back", 0.7)
		_later(1.3, func() -> void:
			Sound.play("gust")
			shake(1.0, 0.9))
		_later(2.2, func() -> void:
			entrance.frame = 2
			front_door.open = true
			Sound.play("slam")
			shake(3.0, 0.3)
			for i in 3:
				fx.burst(Vector2((DOOR + 0.4 + i * 0.6) * T, BASE - 50), 9, Color("fbf6ea"), 130.0, 70.0, 3, 1.4)
			say(player, 84, SAY.gust, 3.0))


func _in_the_hall(x: float) -> void:
	if x > 53.6 and x < 70 and _once("inside"):
		say(player, 84, SAY.inside, 2.6)
	if x > 75.4 and x < 84 and _once("professor"):
		Sound.play("ding", 0.7)
		say(poster, 34, SAY.professor, 3.4)
	if x > 101.5 and x < 116 and _once("planes"):
		say(player, 84, SAY.planes, 2.4)


## Aparat za kafu na pocetku sprata je checkpoint.
func _coffee(x: float) -> void:
	if absf(x - CHECK - 1.0) < 1.6 and player.is_on_floor() and Progress.checkpoint != DayCard.day:
		checkpoint(machine.position + Vector2(32, 40))
		wash.spread(0.35, machine.position + Vector2(32, 60))
		if _once("coffee"):
			_later(0.5, func() -> void: say(player, 84, SAY.coffee, 2.2))


## Sa svakim naletom kroz hodnik prolete dva kolokvijuma. Ormani ih zaustave.
func _blow_papers(x: float, delta: float) -> void:
	_coffee(x)
	if x > 185.0 and head_wind.warning() and x < 200.0 and _once("lockers"):
		say(player, 84, SAY.lockers, 2.8)
	if x > 216.0 and tail_wind.warning() and _once("tailwind"):
		say(player, 84, SAY.tailwind, 2.6)
	if x > 215.0 and x < 218.0 and _once("half"):
		Sound.play("color")
		wash.spread(0.5, player.position + Vector2(0, -36))
	var now := head_wind.blowing()
	if now and not _gusty and x > 186.0 and x < 213.0:
		_stream = 0.9
		_send_paper(BASE - 12)
	_gusty = now
	if _stream > 0.0:
		_stream -= delta
		if _stream <= 0.0:
			_send_paper(BASE - 34)
	for t in things:
		if t is Flyer and t.blown and t.beaten <= 0.0:
			for c in _cabinets:
				if c.grow(6).has_point(t.position + Vector2(0, -10)):
					t.stomped()


func _send_paper(y: float) -> void:
	var from := minf(player.position.x + 380.0, 212.5 * T)
	var f: Flyer = add_thing(Flyer.new(from, y, 188 * T, 213 * T, randf() * 6.0))
	f.blown = true
	f.speed = 250.0
	f.wave = 5.0


func _in_the_amph(_x: float) -> void:
	if _once("amph"):
		secret_checkpoint()
		_clock = 0.0
		storm.on = true
		_later(0.7, func() -> void: say(player, 84, SAY.amph, 2.4))
	if not whirl and _clock > 1.6 and exit_door.open == false and _once("whirl"):
		whirl = add_thing(Whirl.new(308.5 * T, 295.6 * T, 313.0 * T))
		Sound.play("gust")
		shake(2.0, 0.4)
		hud.meter = "WINDOWS"
		hud.meter_left = 3


func _window_closed() -> void:
	var left := 0
	for w in windows:
		left += 0 if w.shut else 1
	hud.meter_left = left
	if whirl:
		whirl.weaken(left)
	shake(2.0, 0.2)
	Sound.play("color")
	wash.spread([1.0, 0.8, 0.65][left], player.position + Vector2(0, -40))
	storm.push.x = -22.0 * left
	match left:
		2:
			say(player, 84, SAY.window, 2.0)
			add_thing(Flyer.new(300 * T, 5.6 * T, 296 * T, 302 * T))
		1:
			last_lift.on = true
			prop("grate", 293.7, 9, 1).position.y = BASE - 1
			for w in windows:                       # ako je ostao neki drugi, i on radi
				w.open = not w.shut
			say(player, 84, SAY.last, 2.2)
		0:
			_calm()


## Sve je zatvoreno: papiri padnu, boje se vrate i otvori se izlaz.
func _calm() -> void:
	storm.on = false
	last_lift.on = false
	hud.meter = ""
	Sound.play("win")
	for t in things:
		if t is Flyer:
			t.stomped()
	for i in 40:
		fx.burst(Vector2(view.position.x + randf() * view.size.x, view.position.y + randf_range(-60, 60)), 1, Color("fbf6ea"), 20.0, 34.0, 3, 4.0)
	exit_door.open = true
	exit_door.lamp = true
	_later(1.2, func() -> void: say(player, 84, SAY.calm, 3.6))


func _give_index() -> void:
	_clerk_wave = 2.4
	player.control = false
	player.stop()
	say(clerk, 56, SAY.index, 2.5)
	var book := prop("index", 0, 9, 29)
	book.position = Vector2(line.counter + 26, 178)
	var t := create_tween()
	t.tween_property(book, "position", Vector2(player.position.x - 12, BASE - 104), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_callback(func() -> void:
		take_artifact(book.position + Vector2(12, 16))
		hud.toast("", 0.0))                        # natpis ceka da se indeks skloni
	t.tween_interval(1.9)
	t.tween_callback(func() -> void:
		var close := Reveal.new(tex("index_big"), get_canvas_transform() * (book.position + Vector2(12, 16)), 24.0)
		book.queue_free()
		add_child(close)
		close.closed.connect(func() -> void:
			player.control = true
			hud.toast("Secret artifact found")))


func _go_out() -> void:
	_scene = "home"
	_clock = 0.0
	player.control = false
	player.stop()
	player.front = true
	Sound.play("win")
	fx.burst(player.position + Vector2(0, -60), 30, Art.WARM, 130.0, 90.0, 2, 1.2)
	hud.card("Day 2 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")


func _go_home() -> void:
	if _clock > 3.2 and _once("home"):
		finish()


## Van sobe je tama, da se na sirokom telefonu ne vidi susedna soba.
func _draw_mask() -> void:
	var ceiling: float = CEILING.get(zone / T, INF)
	if ceiling == INF:
		return
	var c := Color("1b1a2e")
	var v := view.grow(8)
	if v.position.x < zone.x:
		_mask.draw_rect(Rect2(v.position, Vector2(zone.x - v.position.x, v.size.y)), c)
	if v.end.x > zone.y:
		_mask.draw_rect(Rect2(zone.y, v.position.y, v.end.x - zone.y, v.size.y), c)
	if v.position.y < ceiling:
		_mask.draw_rect(Rect2(v.position, Vector2(v.size.x, ceiling - v.position.y)), c)


## U kojoj je sobi polje x (za provere).
func zone_at(x: float) -> Vector2:
	for z: Vector2 in [YARD, HALL, FLOOR_2, STAIRS, AMPH, OFFICE, COPY]:
		if x < z.y + 2:
			return z * T
	return COPY * T
