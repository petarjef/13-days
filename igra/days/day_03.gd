extends Level
## 3. dan: biblioteka. Profesor je navio veliki sat: na svako zvono police menjaju mesto, knjige izlaze iz zida ili padaju, a budilnici skacu.
## Redom: citaonica, kula od polica, galerija (checkpoint kod lampe), pa bezanje od polica koje se ruse kao domine.
## Tajni artefakt je roman Dzejn Ostin: dobija ga ko knjigu 13.5 sa galerije vrati na njeno mesto u odeljku 13.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "Third day. Finally,\nsomewhere quiet.",
	"professor": "SILENCE! When my clock rings,\nevery book must move!",
	"listen": "So I listen to the clock.",
	"alarm": "Who brings an alarm clock\nto a library?",
	"falling": "Heads up. Falling books.",
	"shelves": "Even the shelves are moving.",
	"tower": "Of course it goes up.",
	"coffee": "Coffee, still warm.\nLucky me.",
	"book": "13.5. Like my birthday!\nIt should be on a shelf.",
	"missing": "13.4, 13.6...\nOne book is missing here.",
	"back": "There. Back where you belong.",
	"austen": "Pride and Prejudice!",
	"section_again": "Every book is in its place.",
	"run": "Oh no. RUN!",
	"quiet": "Now it is quiet.",
	"air": "I need some fresh air.\nThe park!",
}
## Sobe, u poljima (x od, x do) i visina plafona u pikselima.
const READING := Vector2(0, 132)
const TOWER := Vector2(140, 164)
const GALLERY := Vector2(172, 292)
const SECTION := Vector2(300, 324)
const RUN := Vector2(332, 470)
const CEILING := {READING: -63.0, TOWER: -767.0, GALLERY: -415.0, SECTION: -63.0, RUN: -63.0}
const CHECK := 180.0
const SECTION_DOOR := 253.0
const LOST_AT := Vector2(230.4, 1.0)            # gde lezi knjiga 13.5
const SHELF := 311.0                            # polica u odeljku 13, sirina 6 polja
const SPINES: Array[Color] = [Color("b8433f"), Color("d98a4a"), Color("3f8f8a"), Color("6d86ab"), Color("8a6a9c")]

static var intro_seen := false

var clock := Clockwork.new()
var big_clock: Node2D
var poster: Node2D
var seat: Sprite2D
var section: Sprite2D
var place: Alley                                # mesto na polici za knjigu 13.5
var lost: Node2D
var carrying := false
var austen: Sprite2D
var chain: Dominoes
var exit_door: Alley
var _scene := "play"
var _clock := 0.0
var _mask := Node2D.new()
var _clocks: Array[Node2D] = []


func _build() -> void:
	art = "day03"
	floor_art = {"oak": [tex("oak"), tex("oak_edge")]}
	pit_art = tex("oak")
	_mask.z_index = 64
	_mask.draw.connect(_draw_mask)
	add_child(_mask)
	add_thing(clock)
	_reading_room()
	_tower()
	_gallery()
	_section()
	_run()
	clock.rang.connect(func() -> void:
		if absf(big_clock.position.x - player.position.x) < 330.0:
			shake(1.5, 0.12))
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # tajni: pred policama koje padaju
		zone = (RUN if far else GALLERY) * T
		player.position = Vector2((RUN.x + 8.0 if far else CHECK + 4.2) * T, BASE)
		wash.amount = 0.65 if far else 0.35
		seat.frame = 1
		clock.on = not far
		for k: String in ["professor", "listen", "alarm", "falling", "shelves", "tower", "coffee"]:
			_said[k] = true
	else:
		zone = READING * T
		player.position = Vector2(4.6 * T, BASE)
		wash.amount = 1.0
		_said["start"] = intro_seen
		intro_seen = true


# ---------------------------------------------------------------- sobe

## Red zidova, svaki je 6 polja, i zidovi na krajevima sobe. row je pod tog reda.
func _room(z: Vector2, names: Array[String], row := 9.0) -> void:
	for i in names.size():
		prop(names[i], z.x + i * 6, row, -8)
	if row == 9.0:
		wall(z.x - 1, 1, -40)
		wall(z.y, 1, -40)


func _door(x: float, row: float, sign_text: String, to: Callable) -> Alley:
	var a: Alley = add_thing(Alley.new(x * T))
	a.position.y = row * T
	a.sign_text = sign_text
	a.sign_up = 160.0
	a.entered.connect(to)
	return a


func _pop(x: float, row: float, phase: int) -> void:
	add_thing(PopBook.new(x * T, row * T, phase, clock))


## Polica koja se pomera: gornji levi ugao u fazi 0 i u fazi 1.
func _shelf(a: Vector2, b: Vector2, seconds := 0.6) -> void:
	add_thing(Shelf.new(a * T, b * T, clock, seconds))


func _alarm(x: float, from: float, to: float, row := 9.0) -> void:
	add_thing(Alarm.new(x * T, from * T, to * T, clock, row * T))


## Knjiga koja pada, sa svojom policicom. Prvo mora da postoji pod ispod nje.
func _faller(x: float, row: float, phase := -1) -> void:
	prop("ledge", x - 0.875, row + 0.42, 5)
	add_thing(FallBook.new(x * T, row * T, clock, phase))


func _wall_clock(x: float, row: float) -> void:
	var c := prop("clock_wall", x, row, -6)
	var h := Node2D.new()
	h.z_index = -5
	h.position = c.position + Vector2(24, 24)
	h.draw.connect(func() -> void: Clockwork.hands(h, Vector2.ZERO, 13, clock))
	add_child(h)
	_clocks.append(h)


func _reading_room() -> void:
	_room(READING, ["b_door", "b_plain", "b_blank", "b_shelf", "b_window", "b_shelf", "b_ladder", "b_window", "b_shelf", "b_cards", "b_shelf",
		"b_window", "b_shelf", "b_ladder", "b_shelf", "b_window", "b_shelf", "b_cards", "b_shelf", "b_window", "b_ladder", "b_door"])
	ground(0, 23, 9, "oak")
	prop("desk", 7.4, 9, 1)
	_body(Rect2(7.4 * T + 2, BASE - 51, 140, 8), true)
	coin_row(8.2, 6.7, 3)
	big_clock = Node2D.new()
	big_clock.position = Vector2(14.4 * T, BASE)
	add_child(big_clock)
	prop("clock_big", 14.4 - 36.0 / T, 9, 1)
	var h := Node2D.new()
	h.z_index = 2
	h.position = big_clock.position + Vector2(0, -141)
	h.draw.connect(func() -> void:
		Clockwork.hands(h, Vector2.ZERO, 15, clock)
		# klatno se njise u ritmu otkucaja
		var a := cos((clock.beats + minf(clock.since_beat / Clockwork.BEAT, 1.0)) * PI) * 0.3 if clock.on else 0.0
		var tip := Vector2(0, 38) + Vector2.from_angle(PI / 2 + a) * 52
		h.draw_line(Vector2(0, 38), tip, Color("a67a3a"), 2.0)
		h.draw_circle(tip, 8, Color("a67a3a"))
		h.draw_circle(tip, 6, Color("dcb05a")))
	add_child(h)
	_clocks.append(h)
	poster = Node2D.new()
	poster.position = Vector2(17.4 * T, BASE - 96)
	add_child(poster)
	prop("poster", 16.7, 6.6, -6)
	# prva knjiga iz zida je iznad poda: ako promasi, nista nije izgubila
	_pop(19.4, 6.7, 0)
	coins.append(Vector2(20.9 * T, 5.6 * T))
	ground(23, 30, 4.5, "oak")
	prop("plant", 25, 4.5)
	coin_row(26.4, 3.4, 3)
	_pop(30.9, 4.9, 0)
	_pop(35.3, 4.9, 1)
	coin_arc(32.4, 36.8, 3.6, 1.0, 5)
	ground(39.6, 44, 5, "oak")
	ground(44, 74, 9, "oak")
	_alarm(52, 47.5, 58)
	coin_row(50, 6.2, 3)
	_table(56.6)
	_wall_clock(58.5, 3.6)
	_faller(63, 3.4, 0)
	_faller(67, 3.4, 1)
	_faller(71, 3.4, 0)
	coin_row(61.6, 8, 3, 1.4)
	coin_row(68, 8, 3, 1.2)
	# police idu gore-dole
	_shelf(Vector2(75.4, 8.2), Vector2(75.4, 5.6))
	_shelf(Vector2(79.4, 4.8), Vector2(79.4, 7.4))
	_shelf(Vector2(83.4, 7.6), Vector2(83.4, 4.8))
	_shelf(Vector2(87.4, 4.8), Vector2(87.4, 7.6))
	for x: float in [76.4, 80.4, 84.4, 88.4]:
		coins.append(Vector2(x * T, 3.6 * T))
	ground(91.4, 97, 6, "oak")
	prop("plant", 93, 6)
	ground(97, 110, 9, "oak")
	_alarm(102, 99, 105)
	_faller(107.4, 3.4)
	coin_row(103, 6.2, 3)
	# crvena, plava, crvena: na svako zvono jedna dalje
	_pop(110.9, 7.4, 0)
	_pop(115.0, 5.9, 1)
	_pop(119.1, 5.9, 0)
	coins.append(Vector2(112.4 * T, 6.2 * T))
	coins.append(Vector2(116.5 * T, 4.7 * T))
	coins.append(Vector2(120.6 * T, 4.7 * T))
	ground(123.2, 132, 9, "oak")
	_door(129, 9, "UPPER FLOOR", func() -> void: _travel(TOWER.x + 2.4, TOWER * T))


## Sto za citanje: odozdo se prolazi, a moze i preko njega.
func _table(x: float, row := 9.0) -> void:
	prop("table", x, row, 6)
	_body(Rect2(x * T + 1, row * T - 48, 94, 8), true)


func _board(x: float, row: float, pic := "board") -> void:
	var t := tex(pic)
	prop(pic, x, row, 6).position.y = row * T - 1
	_body(Rect2(x * T + 1, row * T, t.get_width() - 2, 8), true)


func _tower() -> void:
	_room(TOWER, ["b_shelf", "b_ladder", "b_window", "b_shelf"])
	_room(TOWER, ["b_window", "b_shelf", "b_shelf", "b_ladder"], -2)
	_room(TOWER, ["b_shelf", "b_ladder", "b_window", "b_door"], -13)
	ground(TOWER.x, TOWER.y, 9, "oak")
	_alarm(156, 151, 162)
	_wall_clock(158.4, 4.4)
	_board(146.6, 6.4)
	_pop(151, 4.0, 0)
	_pop(155.4, 1.6, 1)
	_board(160.2, -0.6)
	coin_row(160.8, -1.8, 3)
	_pop(155.8, -3.0, 0)
	_pop(151.2, -5.4, 1)
	_board(146.4, -7.6)
	coin_row(147, -8.8, 3)
	# polica na sinama je preveze na drugu stranu
	add_thing(Cart.new(Vector2(150.6, -9.8) * T, Vector2(154.6, -9.8) * T, clock))
	_board(158, -12.6, "balcony")
	_wall_clock(152, -11.6)
	_door(161, -12.6, "GALLERY", func() -> void: _travel(GALLERY.x + 3, GALLERY * T))


func _gallery() -> void:
	_room(GALLERY, ["b_door", "b_plain", "b_shelf", "b_window", "b_ladder", "b_window", "b_shelf", "b_cards", "b_shelf", "b_window",
		"b_shelf", "b_ladder", "b_window", "b_door", "b_shelf", "b_window", "b_shelf", "b_ladder", "b_window", "b_door"])
	_room(GALLERY, ["b_shelf", "b_window", "b_shelf", "b_shelf", "b_window", "b_ladder", "b_shelf", "b_window", "b_shelf", "b_ladder",
		"b_shelf", "b_window", "b_shelf", "b_shelf", "b_window", "b_shelf", "b_ladder", "b_window", "b_shelf", "b_shelf"], -2)
	ground(172, 188, 9, "oak")
	seat = prop("seat", CHECK, 9, 1)
	seat.hframes = 2
	_wall_clock(178.3, 5.4)
	# police klize levo-desno: sa jedne se predje na drugu dok su blizu
	_shelf(Vector2(189, 8.6), Vector2(194, 8.6), 0.9)
	_shelf(Vector2(203, 8.6), Vector2(198, 8.6), 0.9)
	coin_row(190, 6.6, 3, 2.5)
	coin_row(199, 6.6, 3, 2.5)
	ground(207, 224, 9, "oak")
	_alarm(212, 209.5, 216)
	_faller(214.4, 3.4)
	_alarm(219, 215, 222)
	coin_row(211, 6.2, 3)
	# gornji put do izgubljene knjige
	_pop(217.6, 6.2, 1)
	_pop(221.8, 3.8, 0)
	_board(226.4, 1.0)
	_board(229.4, 1.0)
	_board(236, 4.4)
	coins.append(Vector2(223.3 * T, 2.6 * T))
	coins.append(Vector2(227.6 * T, -0.2 * T))
	# donji put
	_pop(225.0, 8.0, 0)
	_pop(229.4, 7.2, 1)
	_pop(233.8, 8.0, 0)
	ground(238.2, 257, 9, "oak")
	_faller(242.6, 3.4, 1)
	_alarm(247.5, 241, 249.5)
	_faller(246.6, 3.4, 0)
	coin_row(243, 6.2, 3)
	_door(SECTION_DOOR, 9, "SECTION 13", func() -> void: _travel(SECTION.x + 3, SECTION * T, 9.0, _enter_section))
	# police gore-dole, a izmedju njih knjige
	_shelf(Vector2(258.4, 8.2), Vector2(258.4, 5.6))
	_pop(261.6, 5.4, 0)
	_shelf(Vector2(266, 5.4), Vector2(266, 8.2))
	_pop(269.4, 5.6, 1)
	for x: float in [259.4, 263.1, 267, 270.9]:
		coins.append(Vector2(x * T, 4.0 * T))
	ground(274, 292, 9, "oak")
	_alarm(280, 276, 286)
	_faller(278, 3.4, 0)
	_faller(283, 3.4, 1)
	_door(289, 9, "MAIN HALL", func() -> void: _travel(RUN.x + 3, RUN * T, 9.0, func() -> void:
		clock.on = false
		_clock = 0.0))
	lost = Node2D.new()
	lost.z_index = 29
	lost.position = Vector2(LOST_AT.x * T, LOST_AT.y * T)
	lost.visible = not has_artifact
	var pic := tex("book_135")
	lost.draw.connect(func() -> void:
		if not carrying:                            # sjaj, da se vidi odozdo
			for i in 3:
				lost.draw_circle(Vector2(0, -15), 24 - i * 6 + roundf(sin(time * 3.0)), Color(1.0, 0.86, 0.5, 0.14))
		lost.draw_texture(pic, Vector2(-12, -29))
		Art.text(lost, 1, -18, "13.5", Art.INK, false, 1))
	add_child(lost)


func _section() -> void:
	_room(SECTION, ["b_door", "b_shelf", "b_blank", "b_shelf"])
	ground(SECTION.x, SECTION.y, 9, "oak")
	_door(SECTION.x + 3, 9, "GALLERY", func() -> void: _travel(SECTION_DOOR, GALLERY * T, 9.0, func() -> void: clock.loud = 1.0))
	prop("plant", SECTION.x + 5.6)
	prop("nook", SHELF + 0.25, 9, -5)
	austen = prop("austen", 0, 9, 3)
	austen.position = Vector2(SHELF * T + 8 + 124, BASE - 160 + 118 - 35)
	austen.visible = not has_artifact
	section = prop("section", SHELF, 9, 4)
	var full := has_artifact
	if full:
		section.position.x += 6 * T
	var books := Node2D.new()                       # pet debelih knjiga: 13.3 do 13.7
	books.position = Vector2(9, 95)
	books.draw.connect(func() -> void:
		for i in 5:
			var x := i * 35 + 1
			if i == 2 and not (full or _said.get("back", false)):
				books.draw_rect(Rect2(x, 4, 33, 29), Color("2a1c24"))
				if carrying:                        # knjiga je kod nje: mesto zasija
					books.draw_rect(Rect2(x, 2, 33, 31), Color(1.0, 0.86, 0.5, 0.35 + 0.25 * sin(time * 6.0)))
				continue
			var c := SPINES[i]
			books.draw_rect(Rect2(x, 2, 34, 31), c)
			books.draw_rect(Rect2(x, 2, 1, 31), c.lightened(0.4))
			books.draw_rect(Rect2(x + 33, 2, 1, 31), c.darkened(0.45))
			books.draw_rect(Rect2(x + 1, 9, 32, 17), Art.PAPER)
			Art.text(books, x + 17, 13, "13.%d" % (i + 3), Art.INK, true, 1)
			books.draw_rect(Rect2(x + 4, 29, 26, 1), c.lightened(0.35)))
	section.add_child(books)
	books.name = "Books"
	var plate := Node2D.new()
	plate.position = Vector2(SHELF * T + 96, BASE - 196)
	plate.z_index = 5
	plate.draw.connect(func() -> void:
		plate.draw_rect(Rect2(-70, -3, 140, 17), Art.INK)
		plate.draw_rect(Rect2(-69, -2, 138, 15), Color("dcb05a"))
		Art.text(plate, 0, 2, "Every book has its place.", Art.INK, false, 1))
	add_child(plate)
	place = add_thing(Alley.new((SHELF + 3) * T))
	place.open = false
	place.sound = "select"
	place.entered.connect(_put_back)


func _run() -> void:
	_room(RUN, ["b_door", "b_window", "b_plain", "b_shelf", "b_window", "b_shelf", "b_window", "b_plain", "b_shelf", "b_window", "b_shelf",
		"b_window", "b_plain", "b_shelf", "b_window", "b_shelf", "b_window", "b_plain", "b_shelf", "b_window", "b_plain", "b_door", "b_plain"])
	ground(332, 353, 9, "oak")
	box(346, 8, "books")
	ground(355.6, 365, 9, "oak")
	box(360, 8, "books")
	ground(365, 371, 8, "oak")
	ground(371, 377, 7, "oak")
	coin_arc(376.4, 380.4, 5.8, 1.4)
	ground(379.8, 393, 9, "oak")
	box(383, 8, "books")
	box(387.4, 8, "books")
	box(387.4, 7, "books")
	coin_arc(352.4, 356.2, 7.6, 1.6)
	coin_arc(386.4, 389.4, 5.6, 1.0, 3)
	ground(395.6, 399, 8, "oak")
	ground(401.6, 405, 7, "oak")
	ground(407.8, 421, 9, "oak")
	coin_row(396.5, 6.2, 3)
	coin_row(402.4, 5.2, 3)
	box(412, 8, "books")
	box(416.6, 8, "books")
	ground(421, 427, 7.5, "oak")
	ground(427, 432, 6, "oak")
	_board(434.4, 6.4)
	coin_row(434.9, 5.2, 3)
	ground(439.4, 470, 9, "oak")
	box(443.6, 8, "books")
	for n in get_children():                        # prepreke ostaju u boji, da se vide ispred polica
		if n is Sprite2D and n.position.x > RUN.x * T and (n as Sprite2D).texture == tex("books"):
			n.z_index = 22
	var spots: Array[Vector2] = []
	var x := RUN.x + 0.2
	while x < 447.0:
		var y := INF
		for f in floors:                            # cela mora da stoji na jednom podu
			if x * T >= f.x0 and x * T + 56 <= f.x1:
				y = f.y
		if y == INF:
			x += 0.5
			continue
		spots.append(Vector2(x * T, y))
		x += 2.9
	chain = add_thing(Dominoes.new(spots))
	chain.stopped.connect(_silence)
	exit_door = _door(461, 9, "PARK", _go_out)
	exit_door.open = false


# ---------------------------------------------------------------- dogadjaji

func _story(delta: float) -> void:
	_clock += delta
	_mask.queue_redraw()
	for h in _clocks:
		if absf(h.position.x - player.position.x) < 700.0:
			h.queue_redraw()
	var x := player.position.x / T
	if _scene == "home":
		_go_home()
		return
	if x < READING.y + 1:
		_in_the_reading_room(x)
	elif x < TOWER.y + 1:
		if x > TOWER.x + 3.0 and _once("tower"):
			say(player, 84, SAY.tower, 2.2)
	elif x < GALLERY.y + 1:
		_in_the_gallery(x)
	elif x < SECTION.y + 1:
		_in_the_section(x)
	else:
		_in_the_hall(x)
	if carrying:                                    # knjiga ide uz nju
		var to := player.position + Vector2(-player.facing * 17.0, -30 + roundf(sin(time * 5.0) * 2.0))
		lost.position = lost.position.lerp(to, 1.0 - exp(-14.0 * delta))
	if lost.visible:
		lost.queue_redraw()


## Sat prvo cuti. Kad mu pridje, zazvoni, boje nestanu i sve krene da se pomera.
func _in_the_reading_room(x: float) -> void:
	if _clock > 0.7 and _once("start"):
		say(player, 84, SAY.start, 2.8)
	if x > 11.6 and not clock.on:
		clock.on = true
		clock.ring()
		wash.spread(0.0, big_clock.position + Vector2(0, -140))
		shake(3.0, 0.4)
	if x > 11.6 and _once("professor"):
		_later(0.9, func() -> void: say(poster, 34, SAY.professor, 4.0))
	if x > 24.0 and x < 30.0 and _once("listen"):
		say(player, 84, SAY.listen, 2.2)
	if x > 44.2 and x < 56.0 and player.is_on_floor() and _once("alarm"):
		say(player, 84, SAY.alarm, 2.6)
	if x > 59.4 and x < 72.0 and _once("falling"):
		say(player, 84, SAY.falling, 2.2)
	if x > 72.4 and x < 84.0 and _once("shelves"):
		say(player, 84, SAY.shelves, 2.4)


## Sto sa lampom na pocetku galerije je checkpoint.
func _in_the_gallery(x: float) -> void:
	if x > CHECK and x < CHECK + 4.0 and player.is_on_floor() and Progress.checkpoint != DayCard.day:
		seat.frame = 1
		checkpoint(seat.position + Vector2(28, 14))
		wash.spread(0.35, seat.position + Vector2(28, 14))
		if _once("coffee"):
			_later(0.5, func() -> void: say(player, 84, SAY.coffee, 2.8))
	if lost.visible and not carrying and player.rect().has_point(lost.position + Vector2(0, -8)):
		carrying = true
		Sound.play("checkpoint")
		fx.burst(lost.position + Vector2(0, -14), 14, Art.WARM, 80.0, 90.0, 2, 0.7)
		say(player, 84, SAY.book, 3.2)
	if x > 274.5 and _once("half"):
		Sound.play("color")
		wash.spread(0.65, player.position + Vector2(0, -36))


func _enter_section() -> void:
	clock.loud = 0.15                               # ovde je mirno, sat se cuje kroz zid
	place.open = carrying


func _in_the_section(x: float) -> void:
	if x > SHELF - 1.0:
		if has_artifact:
			if _once("section_again") and not _said.get("back", false):
				say(player, 84, SAY.section_again, 2.4)
		elif not carrying and not _said.get("back", false) and _once("missing"):
			say(player, 84, SAY.missing, 3.2)
	if _said.get("open", false) and not has_artifact and absf(player.position.x - austen.position.x - 14) < 16.0:
		take_artifact(austen.position + Vector2(14, 16))
		_show_book()


## Knjiga poleti iznad njene glave, pa se korica vidi izbliza.
func _show_book() -> void:
	hud.toast("", 0.0)                             # natpis ceka da se korica skloni
	player.control = false
	player.stop()
	austen.z_index = 29
	var t := create_tween()
	t.tween_property(austen, "position", player.position + Vector2(-14, -116), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_interval(0.25)
	t.tween_callback(func() -> void:
		var cover := Reveal.new(tex("austen_cover"), get_canvas_transform() * (austen.position + Vector2(14, 18)), 28.0)
		austen.hide()
		add_child(cover)
		cover.closed.connect(func() -> void:
			player.control = true
			hud.toast("Secret artifact found")
			say(player, 84, SAY.austen, 2.8)))


## Knjiga 13.5 je na svom mestu: polica se pomeri u stranu, a iza nje je kutak za citanje.
func _put_back() -> void:
	place.open = false
	player.control = false
	player.stop()
	player.facing = 1
	carrying = false
	var spot := section.position + Vector2(9 + 2 * 35 + 18, 95 + 33)
	var t := create_tween()
	t.tween_property(lost, "position", spot, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func() -> void:
		_once("back")
		lost.visible = false
		(section.get_node("Books") as Node2D).queue_redraw()
		Sound.play("unlock")
		fx.burst(spot + Vector2(0, -14), 12, Art.WARM, 60.0, 60.0, 2, 0.6)
		say(player, 84, SAY.back, 2.2))
	t.tween_interval(1.1)
	t.tween_callback(func() -> void:
		Sound.play("creak")
		shake(1.5, 1.4))
	t.tween_property(section, "position:x", section.position.x + 6 * T, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func() -> void:
		_said["open"] = true
		player.control = true)


## Poslednja sala: sat udari poslednji put, prva polica se zaljulja, a ona mora da trci.
func _in_the_hall(x: float) -> void:
	if x > RUN.x + 9.0 and _once("run"):
		secret_checkpoint()
		Sound.play("bell")
		shake(3.0, 0.5)
		chain.start()
		_later(0.3, func() -> void: say(player, 84, SAY.run, 2.0))


## Poslednja polica je pala: sat staje, boje se vrate i otvori se izlaz u park.
func _silence() -> void:
	if over:
		return
	Sound.play("win")
	shake(4.0, 0.4)
	wash.spread(1.0, player.position + Vector2(0, -40))
	_later(0.8, func() -> void: say(player, 84, SAY.quiet, 2.0))
	_later(3.0, func() -> void:
		say(player, 84, SAY.air, 3.4)
		exit_door.open = true
		exit_door.lamp = true)


func _go_out() -> void:
	_scene = "home"
	_clock = 0.0
	player.control = false
	player.stop()
	player.front = true
	Sound.play("win")
	fx.burst(player.position + Vector2(0, -60), 30, Art.WARM, 130.0, 90.0, 2, 1.2)
	hud.card("Day 3 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")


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
	for z: Vector2 in [READING, TOWER, GALLERY, SECTION]:
		if x < z.y + 2:
			return z * T
	return RUN * T
