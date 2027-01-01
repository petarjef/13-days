extends Level
## 1. dan: prvi dan na fakultetu. Autobus se pokvari, Jovana ide pesice, izgubi se, pas joj pokaze put,
## a na kraju je ceka isti autobus. Redom: stanica, trotoar, saobracaj, mastilo, kiosk (checkpoint), pogresne ulice, skele, bos, fakultet.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"ride": "First day of university!",
	"professor": "ATTENTION! From today\nthe exam period never ends!",
	"broken": "The bus broke down...",
	"walk": "I have to walk.\nI don't know this part of town.",
	"lost": "Where am I?\nEvery sign says FACULTY...",
	"again": "I was here already.",
	"dog": "Woof!",
	"follow": "You know the way?\nOkay, I'm right behind you!",
	"button": "A lift! That button\nmust start it.",
	"phone": "Someone's phone!",
	"boss": "The professor \"fixed\" the bus!",
	"win_dog": "Woof! Woof!",
	"win": "You waited for me!\nGood dog.",
}
## Mesta u nivou, u poljima.
const CHECK := 190.0
const STREET_1 := 203.0
const STREET_2 := 254.0
const ARENA := Vector2(356, 381)
const DOOR := 393.0
const DOG_WAITS := 224.3         # ispred prave ulice
const COURT := Vector2(430, 456)
const END := 402.0
const HIGH := 106.0             # visina oblacica kod prolaza i dugmeta, da ne zakloni znak tastera

static var intro_seen := false

var bus: Bus
var kiosk: Sprite2D
var alleys: Array[Alley] = []
var dog: Dog
var button: LiftButton
var lift: Lift
var ringing_alley: Alley
var court_exit: Alley
var poster: Node2D
var _scene := "play"
var _clock := 0.0
var _step := 0
var _tyres := 0.0
var _gate_left: StaticBody2D
var _gate_right: StaticBody2D
var _color := 0.0


func _build() -> void:
	_station()
	_sidewalk()
	_traffic()
	_kiosk()
	_wrong_streets()
	_scaffolds()
	_arena()
	_court()
	zone = Vector2(0, 249 * T)
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # tajni: pred autobusom
		player.position = Vector2((ARENA.x + 3.6) * T if far else CHECK * T + 40, BASE)
		_color = 0.76 if far else 0.35
		wash.amount = _color
		_scene = "play"
		player.control = true
		bus.position.x = -2000
		_said["walk"] = true
		if far:
			zone = Vector2(250 * T, END * T)
			_said["dog"] = true
	else:
		player.position = Vector2(12.2 * T, BASE)
		_start_intro()


func _station() -> void:
	wall(-1)
	ground(-20, 45)
	houses(-20, 80, ["house_e", "house_a", "house_b", "house_c", "house_d", "house_a", "house_e"])
	prop("tree_b", 1.2)
	prop("shelter", 14)
	_body(Rect2(14 * T + 2, BASE - 103, 132, 8), true)
	coin_row(15, 5, 4)
	poster = Node2D.new()
	poster.position = Vector2(20.7 * T, BASE - 60)
	add_child(poster)
	prop("poster", 20, 7.6)
	prop("lamp", 22.3)
	prop("bin", 19)
	box(25.5, 8, "barrier")
	coin_arc(24, 28, 7.6, 2.0)
	prop("tree_a", 28)
	box(32, 8, "crate")
	box(33, 8, "crate")
	box(33, 7, "crate")
	coin_row(33.5, 5.6, 1)
	prop("bench", 36)


func _sidewalk() -> void:
	# prva rupa je plitka: ko upadne, samo iskoci
	ground(45, 48, 10)
	ground(48, 61)
	add_thing(Paper.new(41 * T, 37 * T, 44 * T))
	prop("cone", 44.2)
	prop("cone", 48.3)
	prop("lamp", 50)
	add_thing(Paper.new(56 * T, 52 * T, 60 * T))
	coin_row(52, 7.4, 3)
	prop("cone", 60.2)
	coin_arc(60.4, 63.6, 7.4, 1.6)
	ground(63, 71)                                  # prva prava rupa, 2 polja
	prop("hydrant", 64)
	plat(65, 6.4)
	coin_row(65.6, 5.2, 3)
	add_thing(Paper.new(69 * T, 66.4 * T, 70.6 * T))
	prop("cone", 70.2)
	coin_arc(70.2, 74.8, 7.2, 1.8)
	ground(74, 88)                                  # 3 polja
	prop("tree_a", 75)
	add_thing(Stamp.new(80 * T, 77.5 * T, 83 * T))
	prop("lamp", 84.5)
	houses(80, 86, ["house_b"])


func _traffic() -> void:
	# uspon na nadvoznjak, pa put na kome vozila idu ka njoj
	ground(88, 90, 8)
	ground(90, 92, 7)
	ground(92, 98, 6)
	prop("lamp", 93, 6)
	coin_row(94, 4.6, 3)
	ground(98, 128, 9, "road")
	ground(128, 135, 6)
	var t: Traffic = add_thing(Traffic.new(98 * T, 128 * T, -1.0))
	t.wave = 2
	t.gap = 2.2
	t.rest = 3.2
	t.add_light(96.6 * T, 6 * T)
	t.add_light(129 * T, 6 * T)
	for x: float in [107.0, 116.5]:
		post(x + 0.4, 6.3)
		post(x + 2.2, 6.3)
		plat(x, 6, "gantry")
		coin_row(x + 0.6, 4.9, 3)
	coin_row(103, 7.9, 2)
	coin_row(112, 7.9, 2)
	coin_row(121.5, 7.9, 2)
	post(125.4, 7.5)
	plat(124.6, 7.3, "plank_short")
	# mastilo na putu: vozila sada idu u njenom smeru, pa se vozi na krovu
	ground(135, 137, 7.25)
	ground(137, 178, 9, "road")
	ground(178, 181, 7.25)
	add_thing(Ink.new(137 * T, 178 * T))
	var r: Traffic = add_thing(Traffic.new(137 * T, 178 * T, 1.0, 118.0))
	r.wave = 1
	r.gap = 1.9
	r.rest = 1.9
	r.prefill()
	for x: float in [147.0, 156.0, 169.0]:            # granicnici visine: preko njih se skace
		post(x, 6.2)
		var s := prop("bar_end", x - 0.05, 9, 9)
		s.position.y = 188
		_body(Rect2(x * T, 189, 12, 14))
		coin_arc(x - 1.2, x + 1.6, 5.7, 0.8, 3)
	post(162.3, 5.7)
	plat(161, 5.4, "gantry")
	coin_row(161.6, 4.2, 3)
	coin_row(141, 5.6, 3)


func _kiosk() -> void:
	ground(181, 249)
	houses(183, 206, ["house_c", "house_a", "house_d", "house_e"])
	prop("tree_a", 183.4)
	kiosk = prop("kiosk", CHECK)
	prop("bench", CHECK + 5)
	prop("lamp", CHECK + 7.4)
	add_thing(Paper.new(199 * T, 196.5 * T, 202 * T))


func _wrong_streets() -> void:
	houses(206.4, 209, ["alley"])
	prop("house_b", 211.9 + 2.9, 9, -8)
	prop("alley", 220.6 + 2.6, 9, -8)
	prop("house_d", 228.8, 9, -8)
	prop("alley", 236.3, 9, -8)
	prop("house_e", 241.8, 9, -8)
	prop("house_a", 248.3, 9, -8)
	var middles := [206.4 + 2.75, 223.2 + 2.75, 236.3 + 2.75]
	for i in 3:
		var a: Alley = add_thing(Alley.new(middles[i] * T))
		a.sign_text = "FACULTY"
		alleys.append(a)
	alleys[0].entered.connect(_wrong)
	alleys[1].entered.connect(func() -> void: _travel(STREET_2, Vector2(250 * T, END * T)))
	alleys[2].entered.connect(func() -> void: _travel(COURT.x + 2, COURT * T))
	ringing_alley = alleys[2]
	ringing_alley.ringing = not has_artifact
	dog = add_thing(Dog.new(219.5 * T))
	dog.flip = true
	dog.arrived.connect(func() -> void:
		dog.flip = false
		if _scene == "play":                        # stigao do prave ulice: tu se upali lampa
			alleys[1].lamp = true
			dog.bark())
	add_thing(Stamp.new(214 * T, 212.5 * T, 217 * T))
	add_thing(Paper.new(231 * T, 229 * T, 235 * T))
	prop("bin", 211.5)
	prop("bench", 230)
	prop("lamp", 218)
	prop("closed", 244, 9, 7)
	wall(244.6, 1)
	coin_row(212.5, 6.0, 4)
	coin_row(232, 7.4, 3)


func _scaffolds() -> void:
	houses(250, 262, ["house_d", "house_c", "house_a"])
	houses(276, 286, ["house_e", "house_b"])
	wall(249)
	ground(250, 264)
	add_thing(Paper.new(260 * T, 257 * T, 263 * T))
	prop("cone", 263.2)
	ground(266, 288)
	coin_arc(263, 267, 7.4, 1.6)
	box(271, 8)
	box(272, 8)
	box(272, 7)
	add_thing(Stamp.new(280 * T, 277 * T, 284 * T))
	plat(274, 6.0)
	coin_row(274.5, 4.8, 3)
	plat(278.6, 4.2)
	coin_row(279.2, 3.0, 3)
	plat(283, 5.0)
	for p: Vector2 in [Vector2(274.2, 6.2), Vector2(276.2, 6.2), Vector2(278.8, 4.4), Vector2(280.8, 4.4), Vector2(283.2, 5.2), Vector2(285.2, 5.2)]:
		post(p.x, p.y)
	ground(288, 293, 5)
	button = add_thing(LiftButton.new(291.4 * T, 5 * T))
	button.entered.connect(_start_lift)
	lift = add_thing(Lift.new(Vector2(293.3 * T, 5 * T), Vector2(303.4 * T, 8.2 * T), 92.0))
	coin_arc(295, 303, 5.2, -0.2, 4)
	# poslednja deonica pred bosa: gume se kotrljaju ka njoj
	ground(306.6, 317)
	houses(306, 352, ["house_c", "house_b", "house_a", "house_e", "house_d"])
	prop("lamp", 309)
	ground(319.5, 330)
	coin_arc(316.4, 320.2, 7.4, 1.6)
	add_thing(Paper.new(326 * T, 322 * T, 329 * T))
	ground(333, 402)
	coin_arc(329.4, 333.8, 7.2, 1.8)
	prop("cone", 316.2)
	prop("cone", 329.2)
	prop("tree_b", 335)
	add_thing(Stamp.new(340 * T, 338 * T, 343 * T))
	box(346, 8, "barrier")
	coin_arc(344.6, 348.4, 7.4, 1.8)
	prop("lamp", 351)


func _arena() -> void:
	houses(352, 380, ["house_a", "house_e", "house_c", "house_b", "house_d"])
	# Ekonomski fakultet, ulaz je tacno na DOOR
	prop("steps", 398.7, 9, -6)
	prop("faculty", DOOR - 9, 9, -7)
	var name_plate := Node2D.new()                  # tekst na tabli iznad ulaza
	name_plate.position = Vector2(DOOR * T - 48, BASE - 108)
	name_plate.z_index = -7
	name_plate.draw.connect(func() -> void:
		Art.text(name_plate, 0, 0, "Faculty of Economics", Art.PAPER)
		Art.text(name_plate, 0, 9, "and Business", Art.PAPER))
	add_child(name_plate)
	prop("yard", 382.2, 9, 1).position.y = BASE     # crvene ploce preko trotoara
	prop("gate", 381.8, 9, 1)
	prop("gate", 399.2, 9, 1, true)
	prop("fountain", 386.1, 9, 1)
	prop("bush", 391.0, 9, 0)
	prop("bush", 394.2, 9, 0)
	prop("tree_a", 379.4)
	bus = add_thing(Bus.new(5.4 * T))
	bus.beaten.connect(_boss_done)
	bus.hit.connect(func() -> void: wash.spread(wash.amount + 0.08, bus.position, 0.6))
	for x: float in [361.0, 373.0]:
		post(x + 0.4, 6.3)
		post(x + 2.2, 6.3)
		plat(x, 6, "gantry")
	wall(END)


## Skriveno dvoriste iza prolaza iz koga zvoni.
func _court() -> void:
	ground(COURT.x - 12, COURT.y + 12)
	houses(COURT.x - 12, COURT.y + 12, ["house_b", "house_d", "house_a", "house_e", "house_c"])
	wall(COURT.x)
	wall(COURT.y - 1)
	prop("closed", COURT.x - 2, 9, 7)
	prop("closed", COURT.y - 0.5, 9, 7)
	court_exit = add_thing(Alley.new((COURT.x + 2) * T))
	court_exit.sign_text = "EXIT"
	court_exit.entered.connect(func() -> void: _travel(ringing_alley.position.x / T, Vector2(0, 249 * T)))
	prop("alley", COURT.x + 2 - 2.75, 9, -7)
	box(COURT.x + 10, 8)
	box(COURT.x + 17, 8)
	box(COURT.x + 18, 8)
	box(COURT.x + 18, 7)
	prop("bin", COURT.x + 7)
	prop("tree_b", COURT.x + 13)
	if not has_artifact:
		var r: Runner = add_thing(Runner.new((COURT.x + 14) * T, (COURT.x + 11.8) * T, (COURT.x + 16.4) * T))
		r.dropped.connect(func(at: Vector2) -> void:
			ringing_alley.ringing = false
			take_artifact(at + Vector2(0, -30)))


# ---------------------------------------------------------------- dogadjaji

func _story(delta: float) -> void:
	_clock += delta
	var x := player.position.x / T
	match _scene:
		"intro":
			_play_intro(delta)
		"play":
			if x > 12 and x < 45 and _clock > 1.4 and _once("walk"):
				say(player, 84, SAY.walk, 3.4)
			if absf(x - CHECK - 1.8) < 2.4 and player.is_on_floor() and Progress.checkpoint != DayCard.day:
				checkpoint(kiosk.position + Vector2(66, 20))
				wash.spread(0.35, kiosk.position + Vector2(66, 60))
			_lost(x, delta)
			_roll_tyres(x, delta)
			if x > ARENA.x + 4.5 and x < ARENA.y:
				_start_boss()
		"after":
			_after_boss(x)
		"home":
			_go_home()


## Autobus stigne, Profesor objavi beskrajni rok, grad izgubi boju i autobus stane.
func _start_intro() -> void:
	player.control = false
	player.visible = false
	if intro_seen:
		_end_intro()
		return
	intro_seen = true
	_scene = "intro"
	bus.position.x = -5.0 * T
	Sound.play("engine", 0.6)


func _play_intro(delta: float) -> void:
	if _clock > 0.6 and Input.is_action_just_pressed("jump") and not Wipe.busy:
		_end_intro()
		return
	var stop := 7.2 * T
	match _step:
		0:
			var v := clampf((stop - bus.position.x) * 1.6, 16.0, 190.0)
			bus.drive(v, delta)
			bus.dir = 1.0
			if _clock > 1.0 and _once("ride"):
				say(bus, 100, SAY.ride, 2.0)
			if bus.position.x >= stop:
				_next()
		1:
			if _once("professor"):
				Sound.play("honk", 0.5)
				say(poster, 38, SAY.professor, 3.2)
			if _clock > 1.6:
				wash.spread(0.0, poster.position, 1.4)
				Sound.play("lose", 0.6)
				_next()
		2:
			if _clock > 1.0 and not bus.smoking:
				bus.smoking = true
				bus.mood = Bus.DIZZY
				Sound.play("crash", 0.7)
				shake(2.0, 0.3)
			if _clock > 1.9:
				_next()
		3:
			player.visible = true
			player.position = Vector2(bus.position.x + 40, BASE)
			player.auto_dir = 1.0
			_next()
		4:
			if _once("broken") and _clock < 1.0:
				say(player, 84, SAY.broken, 2.0)
			if player.position.x > 12.2 * T:
				_end_intro()


func _next() -> void:
	_step += 1
	_clock = 0.0


func _end_intro() -> void:
	_scene = "play"
	bus.position.x = 7.2 * T
	bus.dir = 1.0
	bus.smoking = true
	bus.mood = Bus.DIZZY
	player.visible = true
	player.auto_dir = 0.0
	player.control = true
	player.position.x = maxf(player.position.x, 12.2 * T)
	wash.spread(0.0, poster.position, 0.8)


## Pogresne ulice: mrak oko nje se siri kad je neko nadje.
func _lost(x: float, delta: float) -> void:
	var in_streets: bool = x > STREET_1 + 1 and x < 249.0
	var on_scaffold: bool = x > 249.0 and x < 305.0 and not button.pressed
	var goal := 1.0 if in_streets or on_scaffold else 0.0
	dark.amount = move_toward(dark.amount, goal, delta * 1.2)
	var r := 150.0 if _said.get("dog", false) else 104.0
	dark.radius = move_toward(dark.radius, r, delta * 60.0)
	dark.lamp = alleys[1].position + Vector2(-16, -56)
	dark.lamp_radius = move_toward(dark.lamp_radius, 78.0 if alleys[1].lamp else 0.0, delta * 260.0)
	if in_streets and x > 206.0 and _once("lost"):
		say(player, HIGH, SAY.lost, 3.2)
		_later(1.4, func() -> void: dog.bark(0.3))      # cuje se iz mraka, da zna na koju stranu
	if in_streets and absf(x - dog.position.x / T) < 3.6 and _once("dog"):
		dog.bark()
		dog.hop()
		say(dog, 56, SAY.dog, 1.2)
		Sound.play("color")
		wash.spread(0.6, dog.position + Vector2(0, -24))
		_later(1.2, func() -> void:
			say(player, HIGH, SAY.follow, 3.0)
			dog.run_to(DOG_WAITS * T))
	if x > 288.2 and x < 293.0 and player.position.y < 5.2 * T and not button.pressed and _once("button"):
		say(player, HIGH, SAY.button, 2.6)
	if ringing_alley.ringing and absf(x - ringing_alley.position.x / T) < 2.5 and _once("phone"):
		say(player, HIGH, SAY.phone, 2.0)


## Dugme je pritisnuto: malo saceka, da stigne da udje, pa lift krene.
func _start_lift() -> void:
	for b in _bubbles:                              # dugme je nadjeno, ne mora vise da prica o njemu
		b._life = 0.0
	Sound.play("color")
	wash.spread(0.76, button.position + Vector2(0, -40))
	_later(0.9, func() -> void:
		lift.on = true
		Sound.play("ding", 0.7))


func _wrong() -> void:
	_travel(STREET_1 + 1.0, zone)
	if _once("again"):
		_later(1.2, func() -> void: say(player, HIGH, SAY.again, 2.2))


func _roll_tyres(x: float, delta: float) -> void:
	if x < 308 or x > 337:
		return
	_tyres -= delta
	if _tyres <= 0.0:
		_tyres = 2.6
		var from := maxf(view.end.x + 30.0, 322.0 * T)
		if floor_y(from, BASE) == INF:
			from += 4.0 * T
		add_thing(Tyre.new(from, BASE - 60, -165.0))


# ---------------------------------------------------------------- bos i kraj

func _start_boss() -> void:
	secret_checkpoint()
	_scene = "boss"
	zone = ARENA * T
	_gate_left = wall(ARENA.x - 1)
	_gate_right = wall(ARENA.y)
	hud.boss = bus
	bus.position.x = ARENA.y * T + 260
	bus.dir = -1.0
	bus.smoking = false
	bus.start(ARENA.x * T, ARENA.y * T)
	Sound.play("engine")
	say(player, 84, SAY.boss, 2.4)


func _boss_done() -> void:
	_scene = "after"
	_clock = 0.0
	_step = 0
	hud.boss = null
	hud.meter = ""
	wash.spread(1.0, bus.position + Vector2(0, -40), 1.6)
	Sound.play("win")
	for t in things:
		if t is Tyre:
			t.gone = true
	_gate_right.queue_free()
	zone = Vector2(ARENA.x * T, END * T)
	# pas je ceka ispred fakulteta
	dog.goal = INF
	dog.position = Vector2((DOOR - 3.2) * T, BASE)


func _after_boss(x: float) -> void:
	if _clock > 2.0 and _once("honk"):
		Sound.play("honk", 0.4)
	dog.flip = player.position.x < dog.position.x
	if x > 383.0 and _once("win_dog"):
		dog.hop()
		dog.bark()
		say(dog, 56, SAY.win_dog, 1.6)
	if x > 388.0 and _once("win"):
		say(player, 84, SAY.win, 3.0)
	if x > DOOR - 1.4 and player.is_on_floor():
		_scene = "home"
		_clock = 0.0
		_step = 0
		player.control = false
		player.auto_dir = signf(DOOR * T - player.position.x)


func _go_home() -> void:
	match _step:
		0:
			if absf(player.position.x - DOOR * T) < 5.0 or _clock > 1.2:
				player.auto_dir = 0.0
				player.stop()
				_next()
		1:
			if _clock > 0.35:
				player.front = true
				dog.run_to((DOOR - 1.5) * T)
				_later(0.5, func() -> void:
					dog.hop()
					dog.bark(0.6))
				Sound.play("win")
				fx.burst(player.position + Vector2(0, -60), 30, Art.WARM, 130.0, 90.0, 2, 1.2)
				hud.card("Day 1 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
				_next()
		2:
			if _clock > 3.2:
				_next()
				finish()
