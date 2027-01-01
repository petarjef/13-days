extends Level
## 10. dan: kisa se zaledila preko noci i ceo grad je klizaliste. Petar je poneo klizaljke i klizi s njom.
## Redom: prvi led, pingvini, tanak led, Profesor posipa so, Sneske, skakaonice, kucica sa kakaom (checkpoint),
## zajednicki skok, siroka pukotina (Petar je zavrti i baci), ledenice, bezanje od rolbe, druga pukotina i vece na ledu.
## Tajni artefakt su dve karte za klizanje: tri puta zaredom skoci u istom trenutku kad i Petar.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"ice": "The whole city is ice!\nI brought your skates.",
	"skates": "I can skate. Stopping\nis the hard part.",
	"go": "You first. I am\nright behind you.",
	"pile": "Snow. Soft, but rude.",
	"penguin": "Since when do we\nhave penguins?",
	"thin": "Thin ice! Do not stop.",
	"professor": "SLIDING IS NOT WALKING!\nI AM SALTING EVERYTHING!",
	"salted": "He salted the colours\noff. Again.",
	"ramp": "Go fast and do not\nask questions.",
	"check": "Two hot chocolates,\nplease!",
	"cocoa": "Warm hands first,\nthen more ice.",
	"duet": "Jump when I jump.\nThree in a row. Ready?",
	"one": "One! Again.",
	"two": "Two! Now without counting.\nWatch me.",
	"early": "Too early! From the top.",
	"late": "Too late! From the top.",
	"alone": "I jumped all alone.\nOnce more?",
	"three": "Three! You read\nmy mind.",
	"tickets": "I have something\nfor you.",
	"got": "Two tickets. And there\nis no date on them.",
	"date": "Any day you want.\nThey are only for us.",
	"crack": "Too wide to jump.\nGive me your hand!",
	"how": "Jump when the arrow\npoints over there!",
	"again": "Wrong way! Once more.",
	"wow": "I FLEW! How will\nyou get here?",
	"around": "There was a bridge.\nYours looked more fun.",
	"chase": "NOBODY SLIDES ON MY WATCH!\nSALT! SALT! SALT!",
	"run": "Skate! I will wait for you\nat the big crack!",
	"hand": "Your hand! Now!",
	"brake": "WHERE IS THE BRAKE?",
	"sunk": "THE SALT MELTED\nMY OWN ICE...",
	"hop": "Thanks for the\nbridge, Professor!",
	"let_go": "You let go of my hand.",
	"fly": "Only so you\ncould fly.",
	"lights": "What are those lights?",
	"park": "An amusement park.\nTomorrow?",
}
const END := 438.0
const CHECK := 204.0
const DUET := 224.0             # gde Petar stane za zajednicki skok
const CRACK := [Vector2(245, 257), Vector2(393, 406)]
const CHASE := 309.0
const GAP := 300.0              # koliko najvise rolba zaostane

static var intro_seen := false

var petar: Skater
var rolba: Rolba
var sky: WinterSky
var snow: Rain
var _scene := "play"
var _clock := 0.0
var _walls: Array[StaticBody2D] = []
var _flying := false            # baci je preko pukotine, jos nije doskocila
var _glide := 0.0
# zajednicki skok
var _done := 0                  # koliko puta zaredom
var _duo := "off"               # off, count, hop, rest, over
var _duo_clock := 0.0
var _duo_wait := 1.5            # posle koliko Petar skoci
var _jumped := -9.0             # kad je Jovana skocila, po _duo_clock
var _ticks := 0
var _flakes := Node2D.new()
var _flake: Texture2D = preload("res://assets/day10/flake.png")


func _init() -> void:
	backdrop.free()
	sky = WinterSky.new()
	backdrop = sky


func _build() -> void:
	art = "day10"
	floor_art = {"walk": [tex("ground"), tex("edge")]}
	pit_art = tex("ground")
	zone = Vector2(0, END) * T
	snow = Rain.new(self)
	snow.amount = 0.0
	snow.snow = 0.7
	add_child(snow)
	_flakes.z_index = 40
	_flakes.draw.connect(_draw_flakes)
	add_child(_flakes)
	player.skates = true
	player.top = 290.0
	player.wear(tex("jovana"))
	player.jumped.connect(func() -> void: _jumped = _duo_clock)
	petar = add_thing(Skater.new(8.5 * T))
	petar.always = true
	petar.flip = true
	petar.released.connect(_released)
	rolba = add_thing(Rolba.new())
	rolba.position = Vector2(127.5 * T, BASE)
	wall(-1, 1)
	_scenery()
	_first_ice()
	_salt_street()
	_ramps()
	_rink()
	_icicles()
	_chase_street()
	_lake()
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # drugi, tajni: pred bezanje od rolbe
		player.position = Vector2((CHASE - 1.0 if far else CHECK + 1.0) * T, 9 * T)
		wash.amount = 0.65 if far else 0.4
		for k: String in ["ice", "go", "pile", "penguin", "thin", "professor", "salted", "ramp", "check"]:
			_said[k] = true
		if far:
			_said["colour"] = true
			_said["over0"] = true
			_said["how"] = true
			_duo = "over"
		_with_petar()
	else:
		player.position = Vector2(4.5 * T, 9 * T)
		if intro_seen:
			_said["ice"] = true
			_with_petar()
		intro_seen = true


## Petar je vec uz nju i klizi za njom.
func _with_petar() -> void:
	petar.position = player.position + Vector2(-44, 0)
	petar.start_follow()


# ---------------------------------------------------------------- slaganje

func _scenery() -> void:
	var names := ["house_b", "house_a", "house_d", "house_c", "house_e", "house_a", "house_b", "house_d"]
	for part: Vector2 in [Vector2(-3, 196), Vector2(258, 300)]:
		var x := part.x * T
		var i := 0
		while x < part.y * T:
			var s := prop(names[i % names.size()], x / T, 9, -8)
			s.modulate = Color(0.93, 0.96, 1.0)
			x += s.texture.get_width()
			i += 1
	for part: Vector2 in [Vector2(203, 244), Vector2(300, END + 2)]:       # park i jezero: borovi
		var x := part.x
		var i := 0
		while x < part.y:
			var s := prop("pine" if i % 3 != 1 else "pine_small", x, 9, -7)
			s.modulate = Color(0.86, 0.92, 1.0) if i % 2 else Color(0.95, 0.98, 1.0)
			x += [2.3, 1.9, 3.1, 2.6][i % 4]
			i += 1
	for x: float in [6.0, 24.0, 47.0, 63.0, 80.0, 108.0, 131.0, 176.0, 200.0, 232.0, 260.0, 283.0, 298.0, 411.0, 424.0]:
		prop("lamp", x, 9, 1)
	for x: float in [11.5, 73.0, 210.5, 234.5]:
		prop("bench", x, 9, 2)
	prop("fountain", 15.0, 9, 1)
	for x: float in [2.0, 27.0, 36.0, 60.0, 106.0, 118.0, 157.0, 212.0, 240.0, 292.0, 409.0, 430.0]:
		prop("drift", x, 9, 3)


func _penguin(x: float, a: float, b: float, v := 120.0) -> void:
	add_thing(Penguin.new(x * T, BASE, a * T, b * T, v))


func _pile(x: float) -> void:
	add_thing(SnowPile.new(x * T))


func _first_ice() -> void:
	ground(-2, 30)
	coin_row(18.0, 7.9, 5)
	coin_arc(29.6, 34.4, 7.4, 1.0, 5)
	ground(34, 53)
	_pile(43.5)
	coin_row(43.0, 6.2, 2)
	coin_arc(52.6, 57.4, 7.4, 1.0, 4)
	ground(57, 84)
	_penguin(67.0, 62.0, 70.0)
	_penguin(79.0, 72.5, 81.0, 140.0)
	coin_row(70.5, 7.9, 3)
	for x: float in [88.1, 94.5, 100.9]:          # razmak je tacno jedan pun skok
		add_thing(ThinIce.new(x * T, BASE))
		coin_row(x + 1.1, 7.7, 2)


func _salt_street() -> void:
	ground(106.5, 140)
	add_thing(Snowman.new(136.0 * T, BASE))
	_pile(131.0)
	ground(140, 152.4, 7.6)
	add_thing(Snowman.new(145.4 * T, 7.6 * T, 1.0))
	coin_row(147.0, 6.4, 3)
	coin_arc(152.0, 156.6, 6.4, 0.8, 4)


func _ramps() -> void:
	ground(156, 164.8)
	add_thing(SnowRamp.new(162.4 * T, BASE))
	coin_arc(165.0, 173.0, 4.0, 2.2, 7)
	ground(170.0, 189.4)
	_penguin(178.0, 176.0, 181.0, 90.0)
	add_thing(SnowRamp.new(184.6 * T, BASE, 840.0))
	coin_arc(186.6, 193.0, 2.6, 0.9, 5)
	ground(189.4, 199, 4.8)
	coin_row(195.0, 3.7, 3)


func _rink() -> void:
	ground(199, CRACK[0].x)
	prop("hut", 205.4, 9, 2)
	coin_row(214.0, 7.9, 4)
	coin_row(236.0, 7.9, 4)
	coin_arc(247.0, 258.5, 2.2, 1.4, 8)


func _icicles() -> void:
	ground(CRACK[0].y, 288)
	for x: float in [264.0, 276.0]:
		prop("beam", x, 1.9, 5)
		for i in 2:
			add_thing(Icicle.new((x + 1.4 + i * 3.1) * T, 1.8 * T))
	_penguin(273.0, 270.5, 275.5, 110.0)
	_pile(284.5)
	coin_row(266.0, 7.9, 3)
	coin_row(278.0, 7.9, 3)
	add_thing(ThinIce.new(292.6 * T, BASE))
	coin_row(293.7, 7.7, 2)


func _chase_street() -> void:
	ground(298, 331)
	for x: float in [320.0, 327.5]:
		_pile(x)
	coin_row(322.6, 7.9, 3)
	coin_arc(330.6, 334.4, 7.3, 0.6, 3)
	ground(334, 352)
	_pile(339.5)
	_penguin(348.0, 345.0, 349.5, 60.0)
	coin_row(342.0, 7.9, 2)
	ground(354.8, 370)
	_pile(359.0)
	add_thing(SnowRamp.new(365.0 * T, BASE))
	coin_arc(367.4, 375.0, 3.6, 2.0, 7)
	ground(373, CRACK[1].x)
	_pile(383.0)
	coin_arc(395.0, 407.0, 2.2, 1.4, 8)


func _lake() -> void:
	ground(CRACK[1].y, END + 2)
	prop("bench", 419.0, 9, 2)


# ---------------------------------------------------------------- dogadjaji

func _story(delta: float) -> void:
	_clock += delta
	var x := player.position.x / T
	_skate_sound(delta)
	_roll(x)
	if _duo != "off" and _duo != "over":
		_duet(delta)
	match _scene:
		"talk":
			if _clock > 0.8 and _once("professor_says"):
				say(rolba, 158, SAY.professor, 2.8)
			if _clock > 3.5:
				_salted()
		"hand":
			_hand(delta)
		"end":
			_ending(delta)
		"wait":
			pass
		_:
			_way(x)


func _skate_sound(delta: float) -> void:
	_glide += delta * absf(player.velocity.x) / 290.0
	if player.is_on_floor() and _glide > 0.5 and not player.dead:
		_glide = 0.0
		Sound.play("skate", 0.22)
		fx.burst(player.position + Vector2(-player.facing * 8.0, -1), 2, Color.WHITE, 50.0, 200.0, 2, 0.3)


func _way(x: float) -> void:
	var floor_now := player.is_on_floor()
	if _clock > 0.5 and _once("ice"):
		_scene = "wait"
		player.control = false
		say(petar, 88, SAY.ice, 2.4)
		_later(2.5, func() -> void: say(player, 84, SAY.skates, 2.2))
		_later(4.0, func() -> void:
			_scene = "play"
			player.control = true)
		_later(4.8, func() -> void:
			say(petar, 88, SAY.go, 1.8)
			petar.start_follow())
	if x > 38.0 and floor_now and _once("pile"):
		say(player, 84, SAY.pile, 1.8)
	if x > 58.0 and floor_now and _once("penguin"):
		say(player, 84, SAY.penguin, 1.9)
	if x > 80.0 and floor_now and _once("thin"):
		say(petar, 88, SAY.thin, 2.0)
	if x > 115.0 and floor_now and _once("professor"):
		_scene = "talk"
		_clock = 0.0
		player.control = false
		player.facing = 1
		rolba.position.x = player.position.x + 225.0
		rolba.state = "stand"
		rolba.mood = 1
		Sound.play("rolba", 0.8)
	if x > 156.0 and floor_now and _once("ramp"):
		say(petar, 88, SAY.ramp, 2.0)
	if x > CHECK and floor_now and Progress.checkpoint != DayCard.day:
		checkpoint(Vector2((CHECK + 1.0) * T, BASE - 70))
		wash.spread(0.4, player.position + Vector2(0, -36))
		if _once("check"):
			_later(0.2, func() -> void: say(petar, 88, SAY.check, 1.6))
			_later(1.9, func() -> void: say(player, 84, SAY.cocoa, 1.8))
	if not has_artifact and _duo == "off" and x > DUET - 5.5 and x < DUET + 3.0 and floor_now and _done == 0:
		_duet_start()
	for i in 2:
		var far: float = CRACK[i].x - (8.0 if _said.get("how", false) else 4.6)
		if x > far and x < CRACK[i].x and floor_now and not _said.get("over%d" % i, false) and (i == 0 or _said.get("chase", false)):
			_give_hand(i)
		if _flying and x > CRACK[i].y and x < CRACK[i].y + 40.0 and floor_now and _once("over%d" % i):
			_flying = false
			if i == 0:
				_first_crack()
			else:
				_second_crack()
	if x > CRACK[0].y + 6.0 and x < CHASE and floor_now and _once("colour"):
		Sound.play("color")
		wash.spread(0.65, player.position + Vector2(0, -36))
	if x > CHASE and floor_now and _once("chase"):
		_chase()


func _salted() -> void:
	_scene = "play"
	rolba.mood = 0
	rolba.speed = 420.0
	rolba.state = "drive"
	Sound.play("gust", 0.8)
	wash.spread(0.0, rolba.position + Vector2(-70, -60))
	_later(1.1, func() -> void:
		player.control = true
		say(player, 84, SAY.salted, 1.9))
	_later(2.6, func() -> void: rolba.state = "hide")


## Rolba gazi sve sto joj se nadje na putu.
func _roll(x: float) -> void:
	if rolba.state != "drive":
		return
	for t in things:
		if t.position.x < rolba.front() and t.position.x > rolba.position.x:
			if t is SnowPile:
				(t as SnowPile).burst()
			elif t is Penguin and (t as Penguin).beaten <= 0.0:
				(t as Penguin).stomped()
	if rolba.gap == INF:
		return
	var stop: float = (CRACK[1].x - 11.5) * T
	if not _said.get("over1", false) and not _flying:
		if x > CRACK[1].x - 8.0 and rolba.position.x > stop:       # ne zali se u njih dok se drze za ruke
			rolba.position.x = stop
			rolba.speed = 0.0


# ---------------------------------------------------------------- zajednicki skok

func _duet_start() -> void:
	_duo = "come"
	_duo_clock = 0.0
	petar.stay()
	petar.position.x = maxf(petar.position.x, player.position.x - 380.0)
	petar.goal = DUET * T
	petar.pace = 300.0


func _duet(delta: float) -> void:
	_duo_clock += delta
	_flakes.queue_redraw()
	var away := absf(player.position.x - petar.position.x)
	if away > 7.0 * T or player.position.x > (DUET + 7.0) * T:     # otisla je: nista, moze i kasnije
		_duo = "off"
		_done = 0
		petar.front = false
		petar.start_follow()
		_flakes.queue_redraw()
		return
	match _duo:
		"come":
			if petar.goal == INF:
				petar.front = true
				if _duo_clock > 0.9 and player.is_on_floor():
					if _once("duet"):
						say(petar, 88, SAY.duet, 2.6)
						_count(2.9)
					else:
						_count(0.5)
		"count":
			_counting()
		"hop":
			if _duo_clock > _duo_wait + 0.42:
				_judge()
		"rest":
			if _duo_clock > 2.1:
				_count(0.0)


## Posle before sekundi krece brojanje: 3, 2, 1, skok. Treci put nema brojanja, samo mahne pa skoci.
func _count(before: float) -> void:
	_duo = "count"
	_duo_clock = -before
	_ticks = 0
	_jumped = -9.0
	_duo_wait = [1.8, 1.35, randf_range(1.3, 2.3)][_done]
	petar.waving = false


func _counting() -> void:
	var step := _duo_wait / 3.0
	if _done < 2:
		if _ticks < 3 and _duo_clock > _ticks * step:
			say(petar, 88, str(3 - _ticks), step)
			_ticks += 1
			Sound.play("count", 0.8)
	elif _duo_clock > 0.0:
		petar.waving = _duo_clock < _duo_wait - 0.32        # spusti ruku pa skoci
	if _jumped > 0.0 and _jumped < _duo_wait - _window():
		_miss(SAY.early)
	elif _duo_clock >= _duo_wait:
		_duo = "hop"
		petar.hop()
		if _done < 2:
			say(petar, 88, "Hop!", 0.5)


func _window() -> float:
	return 0.2 if _done < 2 else 0.1


func _judge() -> void:
	var late := 0.24 if _done < 2 else 0.4                # bez brojanja treba vremena da reaguje
	if _jumped < 0.0:
		_miss(SAY.alone)
	elif _jumped > _duo_wait + late:
		_miss(SAY.late)
	else:
		_done += 1
		Sound.play("together", 0.9)
		for who: Node2D in [player, petar]:
			fx.burst(who.position + Vector2(0, -50), 12, Color("e2f6ff"), 90.0, 80.0, 2, 0.8)
		if _done == 3:
			_tickets()
		else:
			say(petar, 88, SAY.one if _done == 1 else SAY.two, 1.6)
			_duo = "rest"
			_duo_clock = 0.0 if _done == 2 else 0.4


func _miss(what: String) -> void:
	_done = 0
	_duo = "rest"
	_duo_clock = -0.2
	petar.waving = false
	say(petar, 88, what, 1.8)


func _draw_flakes() -> void:
	if _duo in ["off", "over", "come"]:
		return
	var c := Vector2(DUET * T, BASE - 168.0)
	for i in 3:
		Thing.paint(_flakes, _flake, 20, 1 if i < _done else 0, c + Vector2(-36 + i * 26, sin(time * 3.0 + i) * 2.0))


func _tickets() -> void:
	_duo = "over"
	_scene = "wait"
	player.control = false
	player.auto_dir = 0.0
	_flakes.queue_redraw()
	_later(0.6, func() -> void: say(petar, 88, SAY.three, 1.8))
	_later(2.5, func() -> void:
		player.stop()
		player.facing = 1 if petar.position.x > player.position.x else -1
		petar.front = false
		petar.flip = player.facing == 1
		say(petar, 88, SAY.tickets, 1.6))
	_later(4.1, func() -> void:
		var at := petar.position + Vector2(-14 if petar.flip else 14, -40)
		take_artifact(at)
		hud.toast("", 0.0)
		var close := Reveal.new(tex("tickets_big"), get_canvas_transform() * at, 24.0)
		add_child(close)
		close.closed.connect(func() -> void:
			hud.toast("Secret artifact found")
			say(player, 84, SAY.got, 2.3)
			_later(2.4, func() -> void: say(petar, 88, SAY.date, 2.3))
			_later(3.6, func() -> void:
				_scene = "play"
				player.control = true
				petar.start_follow())))


# ---------------------------------------------------------------- pukotine: Petar je zavrti i baci

func _give_hand(i: int) -> void:
	_scene = "hand"
	_clock = 0.0
	_flying = false
	if _duo != "over":
		_duo = "off"
		_flakes.queue_redraw()
	if _walls.is_empty():
		_walls.append(wall(CRACK[i].x))
	player.control = false
	player.auto_dir = 0.0
	petar.stay()
	petar.waving = false
	petar.front = false
	if petar.position.x < player.position.x - 300.0:
		petar.position.x = player.position.x - 300.0
	petar.goal = (CRACK[i].x - 2.2) * T
	petar.pace = 520.0
	if i == 1:
		say(petar, 88, SAY.hand, 1.4)
	elif _once("crack"):
		say(petar, 88, SAY.crack, 2.2)


## Priblizi je Petru, pa krene okretanje.
func _hand(delta: float) -> void:
	if petar.spin:
		if _clock > 1.9 and not _said.get("how", false):
			_said["how"] = true
			say(petar, 88, SAY.how, 3.4)
		return
	if petar.goal != INF or not player.is_on_floor() and _clock < 1.0:
		return
	var to := petar.position + Vector2(-Skater.TURN, -3)
	player.velocity = Vector2.ZERO
	player.position = player.position.move_toward(to, 420.0 * delta)
	petar.flip = true
	if player.position.distance_to(to) < 1.0 and _clock > (1.3 if not _said.get("how", false) else 0.3):
		petar.begin_spin()


func _released(well: bool) -> void:
	_scene = "play"
	_clock = 0.0
	if not well:
		say(petar, 88, SAY.again, 1.5)
		return
	_flying = true
	for w in _walls:
		w.queue_free()
	_walls.clear()
	shake(2.0, 0.15)
	if _said.get("chase", false):                       # i rolba krece, pravo u pukotinu
		_later(0.35, func() -> void:
			rolba.mood = 2
			rolba.speed = 360.0
			say(rolba, 158, SAY.brake, 1.5))


func _first_crack() -> void:
	say(player, 84, SAY.wow, 2.0)
	_later(1.5, func() -> void:
		petar.position = Vector2(view.end.x + 30.0, BASE)
		petar.pace = 300.0
		petar.goal = player.position.x + 50.0
		Sound.play("skate", 0.5))
	_later(3.0, func() -> void:
		say(petar, 88, SAY.around, 2.4)
		petar.start_follow())


# ---------------------------------------------------------------- bezanje od rolbe

func _chase() -> void:
	secret_checkpoint()
	rolba.position = Vector2(player.position.x - 560.0, BASE)
	rolba.state = "drive"
	rolba.mood = 1
	rolba.speed = 262.0
	rolba.gap = 420.0
	create_tween().tween_property(rolba, "gap", GAP, 3.0)
	Sound.play("gust", 0.9)
	say(rolba, 158, SAY.chase, 2.2)
	petar.stay()
	petar.pace = 460.0
	petar.goal = (CRACK[1].x - 2.2) * T
	_later(2.3, func() -> void:
		rolba.mood = 0
		say(player, 84, SAY.run, 2.2))


func _physics_process(delta: float) -> void:
	super(delta)
	if rolba.state == "drive" and rolba.gap != INF and rolba.position.x > (CRACK[1].x + CRACK[1].y) / 2 * T:
		rolba.position.x = (CRACK[1].x + CRACK[1].y) / 2 * T
		rolba.state = "sunk"
		rolba.gap = INF
		Sound.play("splash")
		Sound.play("icecrack", 0.9)
		shake(4.0, 0.4)
		fx.burst(rolba.position, 40, Color("e2f6ff"), 220.0, 300.0, 4, 1.0)


func _second_crack() -> void:
	_scene = "end"
	_clock = 0.0
	player.control = false
	player.auto_dir = 0.0


# ---------------------------------------------------------------- kraj

func _ending(delta: float) -> void:
	if _clock > 1.2 and _once("turn"):
		player.stop()
		player.facing = -1
		rolba.mood = 2
		say(rolba, 110, SAY.sunk, 2.2)
	if _clock > 3.2 and _once("bridge"):                # Petar predje preko rolbe
		petar.goal = INF
		petar.always = true
		var top := Vector2((CRACK[1].x + CRACK[1].y) / 2 * T + 44.0, BASE + 6.0)
		_arc(petar.position, top, 90.0, 0.55)
		_later(0.62, func() -> void:
			Sound.play("stomp", 0.6)
			_arc(top, Vector2((CRACK[1].y + 1.4) * T, BASE), 80.0, 0.5))
		_later(1.5, func() -> void:
			petar.pace = 200.0
			petar.goal = player.position.x - 46.0
			say(petar, 88, SAY.hop, 1.8))
	if _clock > 4.4 and _once("evening"):
		Sound.play("color")
		wash.spread(1.0, player.position + Vector2(0, -36), 1.5)
		create_tween().tween_property(sky, "evening", 1.0, 4.0)
		create_tween().tween_property(snow, "snow", 1.0, 3.0)
	if _clock > 6.6 and _once("together"):              # za ruke, polako, do svetla
		petar.holding = true
		player.top = 74.0
		player.auto_dir = 1.0
		petar.pace = 74.0
		petar.goal = 430.0 * T
	if petar.holding and player.auto_dir != 0.0:
		petar.position.x = player.position.x - 46.0
		if player.position.x > 424.0 * T:
			player.auto_dir = 0.0
			player.stop()
			petar.goal = INF
	if _clock > 7.4 and _once("let_go"):
		say(player, 84, SAY.let_go, 2.0)
	if _clock > 9.6 and _once("fly"):
		say(petar, 88, SAY.fly, 2.2)
	if _clock > 11.4 and _once("wheel"):
		create_tween().tween_property(sky, "wheel", 1.0, 1.6)
	if _clock > 12.6 and _once("lights"):
		say(player, 84, SAY.lights, 1.8)
	if _clock > 14.6 and _once("park"):
		say(petar, 88, SAY.park, 2.4)
	if _clock > 17.0 and _once("card"):
		player.auto_dir = 0.0
		Sound.play("win")
		fx.burst(player.position + Vector2(-20, -64), 34, Art.WARM, 140.0, 90.0, 2, 1.2)
		hud.card("Day 10 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
	if _clock > 20.2 and _once("home"):
		finish()


## Petar preleti od jedne tacke do druge u luku.
func _arc(from: Vector2, to: Vector2, height: float, time_s: float) -> void:
	petar._air = false
	petar.flip = false
	Sound.play("jump", 0.5)
	create_tween().tween_method(func(k: float) -> void:
		petar.position = from.lerp(to, k) + Vector2(0, -height * 4.0 * k * (1.0 - k)), 0.0, 1.0, time_s)


## U kojoj je zoni polje x (za provere).
func zone_at(_x: float) -> Vector2:
	return Vector2(0, END) * T
