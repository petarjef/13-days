extends Level
## 6. dan: krovovi nocu. Profesor je pogasio svetla, a Jovana samo danas ima naocare: na dugme ih stavlja i skida.
## Sa njima vidi zvezdane platforme, a bez njih ves na zici lici na most i drzi. Kroz reflektor mora bez naocara, jer stakla bljesnu.
## Redom: krov trznog centra, zvezde, ves, sajla, toranj, basta na krovu (checkpoint i teleskop), reflektori, druga sajla, sova, zora.
## Tajni artefakt su pistaci: kroz naocare se kod teleskopa vide numerisane zvezde, a ko ih pokupi redom dobije sazvezdje i kesu sa neba.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "Fresh air. A moon.\nAnd no mannequins.",
	"professor": "LIGHTS OUT!\nNobody studies in the dark.",
	"blind": "I cannot see a thing.\nWhere are my glasses?",
	"better": "Much better.\nWas that always there?",
	"eyes": "Eyes. Why are\nthere eyes?",
	"cat": "Hello, you.",
	"bridge": "With glasses: laundry.\nWithout them: a bridge.",
	"close": "I will not look\ntoo closely, then.",
	"cable": "This is a terrible idea.",
	"both": "On. Off. On. Off.\nI can do this.",
	"beam": "If that light catches\nmy glasses, he will see me.",
	"spotted": "THERE YOU ARE!",
	"check": "Somebody has a garden\nup here. How lovely.",
	"scope": "A telescope!\nAre those stars... numbered?",
	"faded": "They faded.\nOnce more, from number one.",
	"nut": "Is that a pistachio?\nIn the sky?",
	"bag": "Best midnight snack ever.",
	"boss": "WHO? WHO?\nWHO IS NOT IN BED?",
	"idea": "Only one of them is real.\nThe rest is paper.",
	"lamp": "And now the light\nis back. Great.",
	"win": "Good night, owl.",
	"stars": "There you are.\nAll of you.",
	"dawn": "Is that the sun already?",
	"coffee": "I need a coffee.\nA very big one.",
}
const END := 322.0
const CHECK := 187.6
const SCOPE := 196.0
const ARENA := Vector2(276, 296)
const STARS := Vector2(196.6, 2.0)              # sredina sazvezdja

static var intro_seen := false

## Da li nosi naocare i koliko se vec "izostrilo" (0 do 1). Ovo citaju Glimpse, Bat, Beam, StarMap i Owl.
var specs := false
var see := 0.0
var has_specs := false                          # pre mraka ih ne koristi
var star_map: StarMap
var owl: Owl
var beams: Array[Beam] = []
var _scene := "play"
var _clock := 0.0
var _windows: Array[Vector3] = []               # x, y, vrsta
var _win_art := Node2D.new()
var _win_pic: Texture2D = preload("res://assets/day06/win.png")
var _hint := Node2D.new()
var _used := 0                                  # koliko puta je pritisla dugme
var _bag: Sprite2D
var _bag_v := 0.0
var _night: NightSky
var _plain: Texture2D
var _wearing: Texture2D


func _init() -> void:
	backdrop.free()
	_night = NightSky.new()
	backdrop = _night


func _build() -> void:
	art = "day06"
	for n: String in ["roof_a", "roof_b", "roof_c"]:
		floor_art[n] = [tex(n), tex(n + "_edge")]
	_pits.visible = false
	zone = Vector2(0, END) * T
	_plain = Jovana.SHEET
	_wearing = tex("jovana")
	_win_art.z_index = 1
	_win_art.draw.connect(_draw_windows)
	add_child(_win_art)
	_hint.z_index = 65
	_hint.draw.connect(_draw_hint)
	add_child(_hint)
	wall(-1, 1, -60)
	wall(END, 1, -60)
	_first_roofs()
	_tower()
	_garden()
	_lights_part()
	_arena()
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # tajni: pred sovom
		player.position = Vector2((ARENA.x + 0.6 if far else CHECK + 2.0) * T, 8 * T)
		wash.amount = 0.65 if far else 0.4
		_said["half"] = far
		_night.stars = 0.25
		has_specs = true
		_used = 9
		_put_on(true, false)
		for k: String in ["professor", "blind", "better", "eyes", "cat", "bridge", "close", "cable", "both", "check"]:
			_said[k] = true
	else:
		player.position = Vector2(5.6 * T, BASE)
		wash.amount = 1.0
		_said["start"] = intro_seen
		intro_seen = true


# ---------------------------------------------------------------- slaganje

func _roof(x0: float, x1: float, row: float, kind: String) -> void:
	ground(x0, x1, row, kind)
	var r := RandomNumberGenerator.new()
	r.seed = int(x0 * 7)
	var y := row * T + 46
	while y < BOTTOM + 20:
		var n := int((x1 - x0) * T / 62.0)
		var step := (x1 - x0) * T / n
		for i in n:
			_windows.append(Vector3(x0 * T + step * (i + 0.5) - 13, y, [2, 0, 2, 1, 2, 3][r.randi() % 6] if y > row * T + 50 or r.randf() < 0.6 else 2))
		y += 66


func _draw_windows() -> void:
	for w in _windows:
		if w.x > view.position.x - 30 and w.x < view.end.x and w.y < view.end.y and w.y > view.position.y - 40:
			_win_art.draw_texture_rect_region(_win_pic, Rect2(w.x, w.y, 26, 36), Rect2(w.z * 26, 0, 26, 36))


## Zvezdana platforma: tu je samo sa naocarima.
func _star(x: float, row: float, w := 2.4) -> void:
	add_thing(Glimpse.new(x * T, row * T, w * T, true))


## Ves na zici: bez naocara je most.
func _line(x: float, row: float, kind := "a") -> void:
	add_thing(Glimpse.new(x * T, row * T, {"a": 96.0, "b": 128.0, "c": 224.0}[kind], false, "line_" + kind))


func _bat(x: float, row: float, dx := 0.0, dy := 8.0, pace := 1.0) -> void:
	add_thing(Bat.new(x * T, row * T, dx * T, dy, pace))


func _chimney(x: float, row: float) -> void:
	prop("chimney", x, row, 6)
	_body(Rect2(x * T + 4, row * T - 70, 32, 70))


func _cable(from: Vector2, to: Vector2, count: int) -> void:
	var c: Cable = add_thing(Cable.new(from * T, to * T))
	for x: Vector2 in [from, to]:                   # stub na kome je sajla
		var foot := floor_y(x.x * T, x.y * T)
		if foot != INF:
			_pole(x.x - 6.0 / T, x.y, foot / T)
	for i in count:
		var x := lerpf(c.a.x, c.b.x, (i + 1.4) / (count + 1.0))
		coins.append(Vector2(x, c.height(x) + 34))


func _pole(x: float, top: float, foot: float) -> void:
	var s := prop("pole", x, 9, 0)
	s.region_enabled = true
	s.region_rect = Rect2(0, 1, 12, 62)
	s.position.y = top * T
	s.scale.y = (foot - top) * T / 62.0


func _vent(x: float, row: float) -> void:
	box(x, row - 1, "vent")


func _first_roofs() -> void:
	_roof(0, 15, 9, "roof_a")
	prop("hut", 1.0, 9, 1)
	_vent(9.6, 9)
	coin_row(6.8, 7.9, 3)
	prop("horn", 12.6, 9, 3)
	_star(16.8, 8.5)
	coin_row(17.4, 7.2, 2)
	_roof(21, 34, 8, "roof_b")
	prop("antenna", 22.4, 8, 1)
	_bat(27.4, 7.3, 0.0, 8.0)
	coin_arc(25.4, 29.4, 5.0, 1.2, 5)
	prop("dish", 31.2, 8, 2)
	_star(35.6, 7.2)
	_star(39.6, 6.3)
	coin_row(36.2, 6.0, 2)
	coin_row(40.2, 5.1, 2)
	_bat(50.4, 5.3, 1.2, 6.0, 1.3)
	_roof(45.4, 57, 6, "roof_c")
	prop("flowers", 47.0, 6, 2)
	_vent(53.4, 6)
	coin_row(50.2, 4.9, 3)
	# ves koji bez naocara lici na most
	_line(58.9, 6.0, "b")
	coin_row(59.6, 4.9, 3)
	_roof(65, 74.4, 6, "roof_a")
	_chimney(69.4, 6)
	coin_row(69.4, 2.9, 2, 0.7)
	_star(75.8, 5.6)
	_line(80.0, 5.0)
	coin_row(76.4, 4.4, 2)
	coin_row(80.6, 3.8, 3, 0.8)
	_roof(85.2, 91, 4, "roof_b")
	prop("dish", 85.6, 4, 2)
	_cable(Vector2(88.4, 0.2), Vector2(113.6, 5.0), 9)
	_bat(98.2, 4.1, 0.0, 6.0)
	_bat(106.4, 5.7, 0.0, 6.0)
	_roof(110.4, 121, 8, "roof_c")
	_vent(117.0, 8)


func _tower() -> void:
	_star(122.6, 7.2)
	_line(126.8, 6.5)
	_star(131.8, 5.8)
	_line(136.0, 5.2)
	for x: Array in [[123.2, 6.0], [127.6, 5.3], [132.4, 4.6], [136.8, 4.0]]:
		coin_row(x[0], x[1], 2)
	_roof(141, 153, 5, "roof_a")
	prop("tank", 142.2, 5, 1)
	coin_row(145.6, 3.9, 4)
	_bat(146.4, 4.3, 1.0, 6.0, 1.2)
	beams.append(add_thing(Beam.new(151.2 * T, -3.4 * T, 60, 128, 4.6, 330.0)))
	_pole(151.0, -3.0, 5)
	_star(154.0, 3.0)
	_line(156.4, 0.9)
	_roof(160.4, 169, -1.2, "roof_b")
	coin_row(154.6, 1.8, 2)
	coin_row(162.0, -2.3, 3)
	prop("antenna", 160.8, -1.2, 1)
	_cable(Vector2(166.4, -5.0), Vector2(187.0, 3.6), 9)
	_bat(173.6, 0.8, 0.0, 6.0)
	_bat(179.6, 3.2, 0.0, 6.0)


## Basta na krovu: checkpoint, i teleskop kroz koji se vidi sazvezdje.
func _garden() -> void:
	_roof(183.6, 207, 8, "roof_c")
	prop("bulbs", 185.4, 5.0, 2)
	prop("bulbs", 200.4, 5.0, 2)
	for x: float in [185.4, 190.3, 200.4, 205.3]:
		_pole(x - 0.1, 4.1, 8)
	prop("flowers", 185.8, 8, 2)
	prop("flowers", 191.2, 8, 2)
	prop("flowers", 203.0, 8, 2)
	prop("scope", SCOPE - 1.0, 8, 3)
	var at := STARS * T
	var list: Array[Vector2] = [Vector2(-96, 100), Vector2(-120, 26), Vector2(-52, -52), Vector2(52, -52), Vector2(120, 26), Vector2(96, 100), Vector2(0, 34)]
	star_map = add_thing(StarMap.new(at, list))
	star_map.finished.connect(_nut_found)
	star_map.faded.connect(func() -> void: say(player, 84, SAY.faded, 2.4))
	if has_artifact:
		star_map.next = list.size()
		star_map.done = true
	_star(191.8, 5.4, 2.6)
	_star(198.8, 5.4, 2.6)
	_star(195.2, 3.4, 2.8)


## Dva reflektora: zvezdane platforme traze naocare, a svetlo trazi da ih skine.
func _lights_part() -> void:
	_star(208.4, 7.2)
	_roof(212.4, 222, 7, "roof_a")
	prop("tank", 213.4, 7, 1)
	coin_row(217.2, 5.9, 4)
	beams.append(add_thing(Beam.new(221.0 * T, -2.6 * T, 38, 128, 5.4, 380.0)))
	_pole(220.8, -2.2, 7)
	_star(223.8, 6.4)
	_star(227.8, 5.8)
	coin_row(224.4, 5.2, 2)
	coin_row(228.4, 4.6, 2)
	_roof(231.8, 240, 6, "roof_b")
	_vent(233.4, 6)
	_bat(236.4, 5.3, 0.8, 6.0, 1.3)
	_star(241.4, 5.4)
	_line(245.4, 4.8)
	_star(250.4, 4.2)
	for x: Array in [[242.0, 4.2], [246.2, 3.6], [251.0, 3.0]]:
		coin_row(x[0], x[1], 2)
	beams.append(add_thing(Beam.new(247.0 * T, -4.2 * T, 122, 58, 6.4, 390.0)))
	_roof(254.4, 261, 4, "roof_c")
	_cable(Vector2(258.4, 0.0), Vector2(279.4, 4.2), 7)
	_bat(266.0, 3.6, 0.0, 14.0, 1.3)
	_bat(272.4, 4.9, 0.0, 14.0, 1.3)


func _arena() -> void:
	_roof(273, END, 8, "roof_a")
	var mid := (ARENA.x + ARENA.y) / 2 * T
	prop("tank", mid / T - 1.5, 8, 1)
	owl = add_thing(Owl.new(Vector2(mid, 8 * T - 122), 8 * T, ARENA.x * T, ARENA.y * T))
	owl.hurt.connect(_owl_hurt)
	owl.beaten.connect(_owl_done)
	var b := Beam.new((ARENA.y - 1.6) * T, -1.4 * T, 78, 168, 6.0, 640.0)
	b.on = false
	beams.append(add_thing(b))
	prop("flowers", 299.0, 8, 2)
	prop("dish", 303.4, 8, 2)
	coin_row(300.0, 6.9, 8)
	var sign := Node2D.new()                        # kafic dole na uglu, svetli kroz zoru
	sign.position = Vector2(316.6 * T, 8 * T - 92)
	sign.z_index = 2
	sign.draw.connect(func() -> void:
		var on := fmod(time, 3.7) > 0.16
		sign.draw_rect(Rect2(-64, -17, 128, 34), Art.INK)
		sign.draw_rect(Rect2(-62, -15, 124, 30), Color("7a3448"))
		sign.draw_rect(Rect2(-58, -11, 116, 22), Color("9c4a55") if on else Color("5b2a3c"))
		sign.draw_set_transform(Vector2.ZERO, 0.0, Vector2(2, 2))
		Art.text(sign, 1, -4, "COFFEE", Color("fdeab0") if on else Color("a07a78"), true, 1)
		sign.draw_set_transform(Vector2.ZERO)
		for x: int in [-50, 46]:
			sign.draw_rect(Rect2(x, 17, 4, 75), Color("555e80")))
	add_child(sign)


# ---------------------------------------------------------------- naocare

func _put_on(on: bool, sound := true) -> void:
	specs = on
	player.wear(_wearing if on else _plain)
	if sound:
		_used += 1
		Sound.play("specs_on" if on else "specs_off")
		if on:
			fx.burst(player.position + Vector2(player.facing * 4, -50), 4, Color.WHITE, 40.0, 0.0, 1, 0.3)
	else:
		see = 1.0 if on else 0.0


func _physics_process(delta: float) -> void:
	if has_specs and player.control and not player.dead and Input.is_action_just_pressed("move_up"):
		_put_on(not specs)
	see = move_toward(see, 1.0 if specs else 0.0, delta * 7.0)
	super(delta)
	_night.sharp = see if has_specs and owl.state != "done" else 1.0
	_win_art.queue_redraw()
	_hint.queue_redraw()


## Taster iznad glave dok ne nauci dugme.
func _draw_hint() -> void:
	if not has_specs or _used >= 2 or player.dead or not player.control or Settings.is_phone():
		return
	if _used == 1 and not _said.get("bridge", false):
		return
	var at := player.position.round() + Vector2(0, -92 + roundf(sin(time * 5.0) * 1.5))
	for b in _bubbles:
		if b._life > 0.0:
			at.x += player.facing * -34
			at.y += 40
			break
	_hint.draw_set_transform(at, 0.0, Vector2(2, 2))
	if Settings.movement == Settings.WASD:
		Art.key(_hint, -5, -6, "W")
	else:
		Art.arrow_key(_hint, -5, -6, "up")
	_hint.draw_set_transform(Vector2.ZERO)


## Reflektor je uhvatio odsjaj naocara.
func spotted(b: Beam) -> void:
	if over:
		return
	var from := Node2D.new()
	from.position = b.position + Vector2(0, 30)
	add_child(from)
	say(from, 0, SAY.spotted, 2.0)
	lose()


# ---------------------------------------------------------------- dogadjaji

func _story(delta: float) -> void:
	_clock += delta
	var x := player.position.x / T
	match _scene:
		"boss":
			_boss_fight()
		"home":
			_go_home(delta)
		_:
			if x < 183.0:
				_first_half(x)
			else:
				_second_half(x)
	_drop_bag(delta)
	# mrak: bez naocara vidi samo oko sebe
	var night := 0.0
	if has_specs and _scene != "home" and owl.state != "done":
		night = lerpf(0.94 if _used == 0 else 0.6, 0.0, see)
	dark.amount = move_toward(dark.amount, night, delta * 5.0)
	dark.radius = 92.0 if _used == 0 else 128.0


func _first_half(x: float) -> void:
	if _clock > 0.7 and _once("start"):
		say(player, 84, SAY.start, 2.6)
	if x > 10.6 and _once("professor"):
		var horn := Node2D.new()
		horn.position = Vector2(13.2 * T, BASE - 40)
		add_child(horn)
		say(horn, 0, SAY.professor, 2.8)
		Sound.play("dingdong", 0.6)
		wash.spread(0.0, horn.position)
		create_tween().tween_property(_night, "stars", 0.0, 0.8)
		_later(1.0, func() -> void:
			has_specs = true
			Sound.play("slam", 0.5))
		_later(2.9, func() -> void:
			if _used == 0:
				say(player, 84, SAY.blind, 3.0))
	if has_specs and _used == 1 and specs and _once("better"):
		say(player, 84, SAY.better, 2.4)
	if x > 23.0 and not _later_better() and _once("eyes"):
		say(player, 84, SAY.eyes, 2.0)
	if x > 54.4 and x < 65.0 and player.is_on_floor() and _once("bridge"):
		say(player, 84, SAY.bridge, 3.4)
	if _said.get("bridge", false) and not specs and x > 55.0 and x < 64.0 and _once("close"):
		say(player, 84, SAY.close, 2.2)
	if player.hang and _once("cable"):
		say(player, 84, SAY.cable, 1.8)
	if x > 118.6 and player.is_on_floor() and _once("both"):
		say(player, 84, SAY.both, 2.4)
	if x > 141.6 and _once("beam"):
		say(player, 84, SAY.beam, 3.2)


## Da "Much better" stigne da se procita pre sledece recenice.
func _later_better() -> bool:
	return _bubbles.any(func(b: Bubble) -> bool: return b._life > 0.4)


func _second_half(x: float) -> void:
	if x > CHECK - 2.0 and x < 206.0 and player.is_on_floor() and Progress.checkpoint != DayCard.day:
		checkpoint(Vector2(CHECK * T, 8 * T - 60))
		wash.spread(0.4, player.position + Vector2(0, -36))
		create_tween().tween_property(_night, "stars", 0.25, 1.0)
		if _once("check"):
			_later(0.4, func() -> void: say(player, 84, SAY.check, 2.6))
	if x > SCOPE - 2.4 and x < SCOPE + 3.0 and specs and not has_artifact and not star_map.done and _once("scope"):
		say(player, 84, SAY.scope, 2.8)
	if x > 231.0 and _once("half"):
		Sound.play("color")
		wash.spread(0.65, player.position + Vector2(0, -36))
	if x > ARENA.x + 1.4 and _scene == "play" and owl.state == "wait" and player.is_on_floor():
		_start_boss()
	if owl.state == "done" and x > 309.6 and player.is_on_floor() and _scene == "play":
		_scene = "home"
		_clock = 0.0
		player.control = false
		player.auto_dir = 0.0


# ---------------------------------------------------------------- pistaci

func _nut_found() -> void:
	Sound.play("color")
	_later(0.7, func() -> void:
		say(player, 84, SAY.nut, 2.4)
		_bag = prop("bag", STARS.x - 0.5, STARS.y - 3.0, 26))


## Kesa polako pada sa neba, ispod malog padobrana od zvezda.
func _drop_bag(delta: float) -> void:
	if not _bag:
		return
	_bag_v += delta
	var floor_at := 8.0 * T - 37.0
	_bag.position.y = minf(_bag.position.y + 74.0 * delta, floor_at)
	_bag.position.x = STARS.x * T - 17 + roundf(sin(_bag_v * 2.2) * 10.0) * (0.0 if _bag.position.y >= floor_at else 1.0)
	if Engine.get_physics_frames() % 6 == 0:
		fx.burst(_bag.position + Vector2(17, 0), 1, Color("e6faff"), 30.0, 40.0, 2, 0.7)
	if not has_artifact and not player.dead and Rect2(_bag.position, Vector2(34, 38)).grow(6).intersects(player.rect()):
		var at := _bag.position + Vector2(17, 19)
		_bag.queue_free()
		_bag = null
		take_artifact(at)
		hud.toast("", 0.0)
		player.control = false
		player.stop()
		var close := Reveal.new(tex("bag_big"), get_canvas_transform() * at, 34.0)
		add_child(close)
		close.closed.connect(func() -> void:
			player.control = true
			hud.toast("Secret artifact found")
			say(player, 84, SAY.bag, 2.4))


# ---------------------------------------------------------------- sova

func _start_boss() -> void:
	secret_checkpoint()
	_scene = "boss"
	_clock = 0.0
	zone = ARENA * T
	wall(ARENA.x - 1, 1, -40)
	wall(ARENA.y, 1, -40).name = "Gate"
	player.control = false
	player.stop()
	player.facing = 1
	Sound.play("hoot")
	var who := Node2D.new()
	who.position = owl.perch + Vector2(-128, -40)
	add_child(who)
	say(who, 0, SAY.boss, 2.6)


func _boss_fight() -> void:
	if _clock > 2.6 and _once("fight"):
		owl.start()
		player.control = true
	if owl.state == "fly" and _once("idea"):
		say(player, 84, SAY.idea, 2.6)
	if owl.state != "done" and _said.get("fight", false):
		hud.meter = "THE OWL"
		hud.meter_left = owl.hp


func _owl_hurt() -> void:
	wash.spread(minf(wash.amount + 0.1, 0.9), owl._at, 0.6)
	var b := beams[-1]
	if not b.on:
		b.on = true
		_later(1.4, func() -> void: say(player, 84, SAY.lamp, 2.4))


func _owl_done() -> void:
	_scene = "play"
	hud.meter = ""
	for b in beams:
		b.on = false
	get_node("Gate").queue_free()
	zone = Vector2(ARENA.x, END) * T
	Sound.play("win")
	wash.spread(1.0, owl._at + Vector2(0, -40))
	_later(0.9, func() -> void: say(player, 84, SAY.win, 2.0))
	_later(3.2, func() -> void:
		create_tween().tween_property(_night, "stars", 1.0, 1.6)
		Sound.play("color")
		say(player, 84, SAY.stars, 2.4))


# ---------------------------------------------------------------- kraj

func _go_home(delta: float) -> void:
	_night.dawn = minf(_night.dawn + delta * 0.4, 1.0)
	if _once("dawn_line"):
		player.stop()
		say(player, 84, SAY.dawn, 2.0)
	if _clock > 2.4 and _once("coffee"):
		player.front = true
		if specs:
			_put_on(false)
		say(player, 84, SAY.coffee, 2.4)
	if _clock > 4.6 and _once("card"):
		Sound.play("win")
		fx.burst(player.position + Vector2(0, -64), 34, Art.WARM, 140.0, 90.0, 2, 1.2)
		hud.card("Day 6 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
	if _clock > 7.8 and _once("home"):
		finish()


## U kojoj je zoni polje x (za provere).
func zone_at(x: float) -> Vector2:
	return (ARENA if x > ARENA.x and x < ARENA.y else Vector2(0, END)) * T
