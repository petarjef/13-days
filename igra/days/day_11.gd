extends Level
## 11. dan: luna park nocu. Petar ceka u redu za karte, a Jovana samo da malo prosece.
## Redom: klovnovi na opruzi, autici na struju, Profesor uzme nazad sve boje, veliki tocak do stanice (checkpoint),
## rolerkoster, stari arkadni aparat, streljana sa limenim patkama, snagator i Profesor na ringispilu (pred njim je tajni checkpoint).
## Tajni artefakt je dzojstik: na aparatu treba za 20 sekundi oboriti Profesorov rekord.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "Petar is in the ticket queue.\nI will just look around.",
	"jack": "That box is ticking.\nI do not like that.",
	"cars": "The floor is electric.\nThe cars are not. Mostly.",
	"professor": "TEN DAYS OF STOLEN COLOURS!\nI AM TAKING THEM ALL BACK!",
	"mine": "Stolen? I put them\nback where they were!",
	"wheel": "If I ride it to the top,\nI will see where he went.",
	"check": "What a view.\nAnd a tiny red cart.",
	"coaster": "I jump, the cart jumps.\nFine. FINE!",
	"landed": "Again! No.\nNot again.",
	"arcade": "PROF has the record?\nWe will see about that.",
	"lost": "So close. One more\ncoin. One more.",
	"won": "Who is first now?",
	"broke": "Oh. It came off\nin my hand.",
	"got": "High score: me.\nI am keeping this.",
	"ducks": "Keep moving. The ducks\nare the targets.",
	"striker": "How strong are my legs?",
	"boss": "MY CAROUSEL! MY HORSES!\nMY COLOURS!",
	"hint": "From one horse\nto his head.",
	"hit2": "I AM GETTING DIZZY!",
	"hit1": "THE OTHER WAY!\nTHE OTHER WAY!",
	"fly": "I DO NOT EVEN\nLIKE HORSES!",
	"card": "An invitation?\n'The Gallery. Come alone.'",
	"gallery": "He framed the last colours.\nTomorrow: art.",
	"petar": "Poor Petar. I think he is\nstill in the queue.",
}
const END := 338.0
const CHECK := 131.6            # stanica rolerkostera, gore
const DECK := 0.0
const ARENA := Vector2(300.6, 322.8)
const WHEEL := 121.5

static var intro_seen := false

var sky: FairSky
var ferris: Ferris
var coaster: Coaster
var carousel: Carousel
var machine: Figure
var booth: Alley
var prof: Figure
var card: Figure
var game: ArcadeGame
var _scene := "play"
var _clock := 0.0


func _init() -> void:
	backdrop.free()
	sky = FairSky.new()
	backdrop = sky


func _build() -> void:
	art = "day11"
	floor_art = {"walk": [tex("ground"), tex("edge")]}
	pit_art = tex("ground")
	zone = Vector2(0, END) * T
	wall(-1, 1)
	_entrance()
	_cars()
	_wheel()
	_track()
	_games()
	_up_high()
	_arena()
	_lights()
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # pred ringispilom
		player.position = Vector2((ARENA.x + 0.6 if far else CHECK) * T, (9.0 if far else DECK) * T)
		wash.amount = 0.65 if far else 0.4
		for k: String in ["start", "jack", "cars", "professor", "mine", "wheel", "check"]:
			_said[k] = true
		if far:
			for k: String in ["coaster", "landed", "arcade", "ducks", "striker"]:
				_said[k] = true
	else:
		player.position = Vector2(4.5 * T, 9 * T)
		_said["start"] = intro_seen
		intro_seen = true


# ---------------------------------------------------------------- slaganje

func _jack(x: float, row := 9.0, phase := 0.0) -> void:
	add_thing(Jack.new(x * T, row * T, phase))
	_body(Rect2(x * T - 19, row * T - 30, 38, 30))


func _entrance() -> void:
	ground(-2, 34)
	prop("gate", 7.6, 9, 1)
	prop("stall_a", 15.6, 9, 1)
	prop("balloon", 20.6, 6.3, 1)
	coin_row(16.0, 7.9, 4)
	_jack(25.0)
	coin_row(24.6, 4.6, 2)
	prop("stall_c", 28.4, 9, 1)
	coin_arc(33.6, 38.0, 7.4, 1.0, 4)
	ground(37.5, 60)
	_jack(44.0, 9.0, 0.4)
	prop("stall_b", 47.4, 9, 1)
	_jack(54.0, 9.0, 1.7)
	coin_row(48.0, 7.9, 4)


func _cars() -> void:
	ground(60, 86, 10.4, "metal")
	floor_art["metal"] = [tex("metal"), tex("edge")]
	var y := 10.4 * T
	add_thing(Dodgem.new(62.0 * T, 67.4 * T, y, 0, 84.0, 0.3))
	add_thing(Dodgem.new(70.0 * T, 76.0 * T, y, 1, 100.0, 0.8))
	add_thing(Dodgem.new(78.6 * T, 84.0 * T, y, 2, 92.0, 0.1))
	coin_row(64.0, 7.4, 2)
	coin_row(72.4, 7.4, 2)
	coin_row(81.0, 7.4, 2)
	ground(86, 117)
	prop("stall_a", 88.6, 9, 1)
	prop("stall_b", 104.6, 9, 1)
	prop("balloon", 110.4, 6.0, 1)
	coin_row(109.0, 7.9, 4)


func _wheel() -> void:
	ferris = add_thing(Ferris.new(Vector2(WHEEL * T, 34)))
	coin_row(120.6, -5.6, 3)
	ground(126.6, 134)
	wall(134, 1, 0.5, 12)
	coin_row(128.4, 7.9, 4)
	for i in 4:
		plat(129.6 + i * 4.0, DECK, "deck")


func _track() -> void:
	var list: Array[Vector2] = []
	for q: Vector2 in [Vector2(142.6, -0.05), Vector2(148, -2.4), Vector2(157, 5.2), Vector2(164, 2.2), Vector2(173, 7.4), Vector2(182, 3.4), Vector2(192, 7.8), Vector2(200, 5.4), Vector2(210, 8.0), Vector2(217, 8.4)]:
		list.append(q * T)
	var gaps: Array[Vector2] = [Vector2(161.0, 163.8) * T, Vector2(183.6, 187.4) * T, Vector2(201.2, 205.0) * T]
	var bars: Array[float] = [175.8 * T, 196.4 * T, 212.0 * T]
	coaster = add_thing(Coaster.new(list, gaps, bars))
	coaster.arrived.connect(func() -> void:
		Sound.play("color")
		wash.spread(0.65, player.position + Vector2(0, -36))
		_later(0.8, func() -> void: say(player, 84, SAY.landed, 2.0)))
	for from in range(142, 217, 16):                # pruga u komadima, da se crta samo ono sto se vidi
		var n := Node2D.new()
		n.z_index = 5
		n.draw.connect(func() -> void: coaster.draw_track(n, from * T, minf((from + 16) * T, 217.0 * T)))
		_art.add_child(n)
	var posts := Node2D.new()                       # nogare stanice
	posts.z_index = 4
	posts.draw.connect(func() -> void:
		for i in 5:
			posts.draw_line(Vector2((130.2 + i * 3.8) * T, 10), Vector2((130.2 + i * 3.8) * T, BOTTOM + 40), Color("3a3262"), 9.0)
			posts.draw_line(Vector2((130.2 + i * 3.8) * T, 10), Vector2((130.2 + i * 3.8) * T, BOTTOM + 40), Color("6a5f9c"), 5.0))
	_art.add_child(posts)
	for x: float in [150.4, 151.6, 152.8, 161.6, 162.4, 163.2, 184.6, 185.8, 187.0, 202.2, 203.2, 204.2]:
		coins.append(Vector2(x * T, coaster.track(x * T) - 78.0))


func _games() -> void:
	ground(217.6, 247)
	prop("arcade_tent", 226.0, 9, 1)
	machine = add_thing(Figure.new(tex("machine"), 64, Vector2(229.0 * T, BASE), [0, 1] if not has_artifact else [2], 2.0, 3))
	booth = add_thing(Alley.new(229.0 * T))
	booth.sound = "button"
	booth.hint = Vector2(0, -122)
	booth.open = not has_artifact
	booth.entered.connect(_play_game)
	prop("stall_c", 237.0, 9, 1)
	coin_row(238.0, 7.9, 4)
	add_thing(DuckRow.new(247.2 * T, 265.8 * T, 8.9 * T))
	for i in 4:
		coin_row(250.0 + i * 4.0, 6.4, 1)


func _up_high() -> void:
	ground(266, 275.4)
	prop("striker", 272.6, 9, 1)
	prop("stall_a", 267.0, 9, 1)
	add_thing(Striker.new(273.2 * T))
	for i in 5:
		coins.append(Vector2(273.4 * T, (6.0 - i * 1.5) * T))
	plat(277.0, -1.4, "deck")
	plat(282.6, -0.4, "deck")
	_jack(287.0, 1.0, 0.6)
	plat(285.4, 1.0, "deck")
	plat(291.6, 3.6, "deck")
	coin_row(283.2, -1.5, 3)
	coin_row(292.2, 2.5, 3)


func _arena() -> void:
	ground(296.6, END + 2)
	var at := Vector2((ARENA.x + ARENA.y) / 2 * T, BASE - 29)
	_body(Rect2(at.x - 254, at.y, 508, 10), true)
	carousel = add_thing(Carousel.new(at))
	prop("stall_b", 325.0, 9, 1)
	prop("balloon", 330.6, 6.0, 1)


## Nizovi lampica izmedju stubova, po celom parku.
func _lights() -> void:
	for part: Vector2 in [Vector2(2, 34), Vector2(38, 60), Vector2(87, 113), Vector2(218, 246), Vector2(323, END)]:
		var x := part.x
		while x < part.y:
			prop("pole", x, 9, 0)
			if x + 8.6 < part.y:
				var w := 8.6 * T
				var n := Node2D.new()
				n.position = Vector2(x * T + 7, BASE - 146)
				n.draw.connect(func() -> void:
					var last := Vector2.ZERO
					for i in range(1, 13):
						var k := i / 12.0
						var q := Vector2(w * k, 30.0 * 4.0 * k * (1.0 - k))
						n.draw_line(last, q, Color("2a2448"), 2.0)
						n.draw_circle(q + Vector2(0, 4), 3.5, [Color("f0cf5a"), Color("f08aa8"), Color("7fd0c4")][i % 3])
						n.draw_circle(q + Vector2(-1, 3), 1.5, Color("fff6e0"))
						last = q)
				add_child(n)
			x += 8.6


# ---------------------------------------------------------------- dogadjaji

func _physics_process(delta: float) -> void:
	super(delta)
	if not player.dead and player.position.x > 60.0 * T and player.position.x < 86.0 * T and player.position.y > 10.1 * T:
		Sound.play("buzz")
		fx.burst(player.position, 20, Color("fff2b0"), 180.0, 120.0, 2, 0.5)
		lose()


func _story(delta: float) -> void:
	_clock += delta
	var x := player.position.x / T
	match _scene:
		"talk":
			if _clock > 0.7 and _once("professor_says"):
				say(prof, 96, SAY.professor, 2.8)
			if _clock > 3.4:
				_taken()
		"ready":
			if _clock > 2.3 and _once("go"):
				carousel.start()
			if _clock > 2.6:
				_scene = "boss"
				player.control = true
				say(player, 84, SAY.hint, 2.2)
		"end":
			_ending()
		"boss", "wait":
			pass
		_:
			_way(x)


func _way(x: float) -> void:
	var floor_now := player.is_on_floor()
	if _clock > 0.7 and _once("start"):
		say(player, 84, SAY.start, 2.8)
	if x > 19.0 and floor_now and _once("jack"):
		say(player, 84, SAY.jack, 2.2)
	if x > 56.0 and floor_now and _once("cars"):
		say(player, 84, SAY.cars, 2.4)
	if x > 94.0 and floor_now and _once("professor"):
		_scene = "talk"
		_clock = 0.0
		player.control = false
		player.stop()
		player.facing = 1
		prof = add_thing(Figure.new(tex("prof"), 96, Vector2(player.position.x + 190.0, BASE)))
		prof.flip = true
		fx.burst(prof.position + Vector2(0, -40), 20, Color("c3a2e0"), 120.0, 60.0, 4, 0.7)
		Sound.play("poof")
	if x > 112.0 and x < 118.0 and floor_now and _once("wheel"):
		say(player, 84, SAY.wheel, 2.6)
	if x > 129.4 and x < 142.0 and floor_now and player.position.y < 2.0 * T and Progress.checkpoint != DayCard.day:
		checkpoint(player.position + Vector2(20, -60))
		wash.spread(0.4, player.position + Vector2(0, -36))
		if _once("check"):
			_later(1.7, func() -> void: say(player, 84, SAY.check, 2.2))
	if coaster.riding and _once("coaster"):
		say(player, 84, SAY.coaster, 2.0)
	if x > 225.6 and x < 240.0 and floor_now and not has_artifact and _once("arcade"):
		say(player, 84, SAY.arcade, 2.4)
	if x > 243.0 and floor_now and _once("ducks"):
		say(player, 84, SAY.ducks, 2.2)
	if x > 268.5 and floor_now and _once("striker"):
		say(player, 84, SAY.striker, 1.9)
	if x > ARENA.x + 1.6 and floor_now and _once("boss"):
		_boss()


## Profesor usisa sve boje i pobegne.
func _taken() -> void:
	_scene = "play"
	Sound.play("gust", 0.9)
	wash.spread(0.0, prof.position + Vector2(-30, -50))
	for i in 14:
		fx.burst(prof.position + Vector2(-40, -50), 2, [Color("f07a7a"), Color("f0cf5a"), Color("6fd0a0"), Color("a58af0")][i % 4], 200.0, -40.0, 3, 0.8)
	_later(1.0, func() -> void:
		Sound.play("poof")
		fx.burst(prof.position + Vector2(0, -40), 20, Color("c3a2e0"), 120.0, 60.0, 4, 0.7)
		prof.gone = true
		player.control = true
		say(player, 84, SAY.mine, 2.2))


# ---------------------------------------------------------------- arkadni aparat

func _play_game() -> void:
	if game or has_artifact:
		return
	_scene = "wait"
	player.control = false
	player.stop()
	player.facing = 1
	game = ArcadeGame.new()
	add_child(game)
	game.ended.connect(_game_over)


func _game_over(score: int) -> void:
	game = null
	if score <= ArcadeGame.RECORD:
		_scene = "play"
		player.control = true
		say(player, 84, SAY.lost, 2.0)
		return
	booth.open = false
	say(player, 84, SAY.won, 1.6)
	_later(1.7, func() -> void:
		Sound.play("snap")
		shake(2.0, 0.15)
		machine.frames = [2]
		fx.burst(machine.position + Vector2(-12, -50), 12, Color("c0c6de"), 120.0, 260.0, 3, 0.5)
		say(player, 84, SAY.broke, 1.8))
	_later(3.5, func() -> void:
		var at := player.position + Vector2(10, -44)
		take_artifact(at)
		hud.toast("", 0.0)
		var close := Reveal.new(tex("joystick_big"), get_canvas_transform() * at, 24.0)
		add_child(close)
		close.closed.connect(func() -> void:
			_scene = "play"
			player.control = true
			hud.toast("Secret artifact found")
			say(player, 84, SAY.got, 2.2)))


# ---------------------------------------------------------------- bos

func _boss() -> void:
	secret_checkpoint()
	_scene = "ready"
	_clock = 0.0
	zone = ARENA * T
	wall(ARENA.x - 1.0)
	wall(ARENA.y)
	player.control = false
	player.stop()
	player.facing = 1
	carousel.turn = 0.9
	carousel.aim = 0.5
	_later(0.4, func() -> void: say(carousel, 168, SAY.boss, 2.0))
	carousel.hit.connect(func(left: int) -> void: say(carousel, 168, SAY["hit%d" % left], 1.5))
	carousel.beaten.connect(func() -> void:
		for t in things:
			if t is FairBall:
				t.gone = true
		_scene = "end"
		_clock = 0.0
		say(carousel, 168, SAY.fly, 2.2)
		Sound.play("gust")
		Sound.play("organ", 0.8))


# ---------------------------------------------------------------- kraj

func _ending() -> void:
	if _clock > 1.0 and _once("calm"):
		player.control = false
		player.auto_dir = 0.0
	if _clock > 2.0 and _once("colours"):
		Sound.play("color")
		wash.spread(1.0, player.position + Vector2(0, -36), 1.5)
		sky.fireworks = true
	if sky.fireworks and int(_clock * 1.7) != int((_clock - get_physics_process_delta_time()) * 1.7):
		Sound.play("firework", 0.35)
		var at := view.position + Vector2(randf_range(40.0, view.size.x - 40.0), randf_range(40.0, 150.0))
		fx.burst(at, 30, FairSky.SPARKS[randi() % 4], 190.0, 130.0, 3, 1.1)
	if _clock > 2.6 and _once("falls"):                 # pozivnica pada odozgo
		card = add_thing(Figure.new(tex("invite"), 48, player.position + Vector2(44, -330), [0], 1.0, 30))
		card.always = true
	if card and _clock < 5.2:
		var low := player.position + Vector2(44 + sin(_clock * 4.0) * 16.0 * clampf(5.0 - _clock, 0.0, 1.0), -30)
		card.position = Vector2(low.x, move_toward(card.position.y, low.y, 150.0 * get_physics_process_delta_time()))
	if _clock > 4.9 and _once("card_says"):
		player.facing = 1
		Sound.play("flip")
		say(player, 84, SAY.card, 2.6)
	if _clock > 7.6 and _once("gallery"):
		say(player, 84, SAY.gallery, 2.4)
	if _clock > 10.1 and _once("petar"):
		player.front = true
		say(player, 84, SAY.petar, 2.5)
	if _clock > 12.7 and _once("done"):
		Sound.play("win")
		fx.burst(player.position + Vector2(0, -64), 34, Art.WARM, 140.0, 90.0, 2, 1.2)
		hud.card("Day 11 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
	if _clock > 15.9 and _once("home"):
		finish()


## U kojoj je zoni polje x (za provere).
func zone_at(x: float) -> Vector2:
	return (ARENA if _said.get("boss", false) and x > ARENA.x else Vector2(0, END)) * T
