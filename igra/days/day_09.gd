extends Level
## 9. dan: poplavljena ulica. Jovana nema kisobran, ali ima zeleni sal: u vazduhu, blizu kuke, skok znaci zakaci se i ljuljaj.
## Redom: prva kuka, zabe, kombi koji prska, sahtovi, stajaliste (checkpoint), vunena nit, kisobrani, brod od papira i Profesor pod kisobranom.
## Tajni artefakt je novi sal: nit vune mora da se provuce preko svih sest kuka odjednom. Ko stane na zemlju, nit mu pukne.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "Still raining. And no\numbrella. Of course.",
	"hook": "My scarf could catch that hook.\nJump, then jump again.",
	"first": "Ha! Best scarf ever.",
	"professor": "COLOURS WASH OFF IN THE RAIN!\nREAD CHAPTER NINE!",
	"after": "Nobody reads\nchapter nine.",
	"wave": "Please do not\nsplash me.",
	"lid": "Flying manholes.\nPerfectly normal street.",
	"check": "A bus stop. Dry, at last.",
	"lady": "Oh dear, my yarn! The storm\nhung it all over the hooks.",
	"lady_how": "Bring it in one piece, please.\nNo landing until the last hook!",
	"snap": "It snapped! I must not\ntouch the ground.",
	"whole": "The whole thread!\nIn one piece!",
	"lady_bus": "I took the bus, dear.\nBuses love me.",
	"lady_wait": "Only bits of it? You can\nswing back. I will wait.",
	"lady_knit": "All of it! Hold on,\nthis will be quick.",
	"lady_gift": "There. Nobody gets cold\nin my street.",
	"got": "It is so soft.\nThank you!",
	"brolly": "That umbrella is\nlooking at me.",
	"boat": "A boat made of\na failed exam. Nice.",
	"boss": "NO SWIMMING IN MY SQUARE!\nAND NO SWINGING!",
	"hint": "I need to land on\nthat umbrella.",
	"hit2": "MY GOOD UMBRELLA!",
	"hit1": "THAT WAS A GIFT\nFROM MYSELF!",
	"flip": "IT IS INSIDE OUT!\nI HATE WIIIIND...",
	"cold": "The rain stopped.\nAnd it is freezing.",
	"last": "Frozen streets. I know\nwhat we can do tomorrow.",
}
const END := 346.0
const CHECK := 137.4
const ARENA := Vector2(306, 327)

static var intro_seen := false

var water := StreetWater.new()
var rain: Rain
var sky: DreamSky
var prof: RainProf
var yarn: Yarn
var boat: PaperBoat
var hooks: Array[Hook] = []
var lady: Figure
var lady_far: Figure
var puddles: Array[Sprite2D] = []
var _scene := "play"
var _clock := 0.0
var _wires := Node2D.new()
var _lines: Array[PackedVector2Array] = []


func _init() -> void:
	backdrop.free()
	sky = DreamSky.new()
	sky.street = true
	sky.storm = 0.45
	backdrop = sky


func _build() -> void:
	art = "day09"
	floor_art = {"walk": [tex("ground"), tex("edge")]}
	_pits.visible = false
	zone = Vector2(0, END) * T
	add_child(water)
	rain = Rain.new(self)
	rain.amount = 0.8
	add_child(rain)
	_wires.z_index = 6
	_wires.draw.connect(_draw_wires)
	add_child(_wires)
	player.scarf = true
	prof = add_thing(RainProf.new(3.6 * T))
	wall(-1, 1)
	_row_of_houses()
	_first_street()
	_van_street()
	_lids()
	_yarn_street()
	_umbrellas()
	_boat_ride()
	_square()
	_wires.queue_redraw()
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # tajni: pred Profesorom pod kisobranom
		player.position = Vector2((ARENA.x + 1.6 if far else CHECK + 1.5) * T, 9 * T)
		wash.amount = 0.65 if far else 0.4
		for k: String in ["hook", "first", "professor", "after", "wave", "lid", "check"]:
			_said[k] = true
		if far:
			for k: String in ["lady", "lady_wait", "colour", "brolly", "boat"]:
				_said[k] = true
	else:
		player.position = Vector2(4.5 * T, 9 * T)
		_said["start"] = intro_seen
		intro_seen = true


# ---------------------------------------------------------------- slaganje

func _row_of_houses() -> void:
	var names := ["house_b", "house_a", "house_d", "house_c", "house_e", "house_a", "house_b", "house_d"]
	var x := -3.0 * T
	var i := 0
	while x < (END + 4.0) * T:
		var s := prop(names[i % names.size()], x / T, 9, -8)
		s.modulate = Color(0.70, 0.77, 0.93)
		x += s.texture.get_width()
		i += 1


## Niz kuka na jednoj zici: [x, red] za svaku.
func _hooks(list: Array) -> Array[Hook]:
	var out: Array[Hook] = []
	var line := PackedVector2Array()
	line.append(Vector2((list[0][0] - 7.0) * T, (list[0][1] - 4.5) * T))
	for h: Array in list:
		var k := Hook.new(h[0] * T, h[1] * T)
		add_thing(k)
		out.append(k)
		line.append(k.position + Vector2(0, -44))
	line.append(Vector2((list[-1][0] + 7.0) * T, (list[-1][1] - 4.5) * T))
	_lines.append(line)
	hooks.append_array(out)
	return out


## Zica izmedju kuka, malo ulegnuta.
func _draw_wires() -> void:
	for line in _lines:
		for i in line.size() - 1:
			var last := line[i]
			for j in range(1, 9):
				var k := j / 8.0
				var q := line[i].lerp(line[i + 1], k) + Vector2(0, 7.0 * 4.0 * k * (1.0 - k))
				_wires.draw_line(last, q, Color("2a2840"), 2.0)
				last = q


func _puddle(x: float, big := false) -> void:
	puddles.append(prop("puddle_big" if big else "puddle", x, 9.16, 3))


func _frog(x: float, span := 3.0, phase := 0.0) -> void:
	add_thing(Frog.new(x * T, BASE, (x - span) * T, (x + span) * T, phase))


func _brolly(x: float, row: float, span := 4.0) -> void:
	add_thing(Brolly.new(x * T, row * T, (x - span) * T, (x + span) * T))


func _lid(x: float, top: float, phase := 0.0) -> void:
	add_thing(Geyser.new(x * T, 9.1 * T, top * T, phase))


func _first_street() -> void:
	ground(-2, 22)
	prop("lamp", 8, 9, 1)
	prop("bench", 11.5, 9, 2)
	_puddle(6.5)
	_puddle(14.5, true)
	coin_row(13.0, 7.9, 4)
	_hooks([[25.7, 2.9]])
	coin_arc(23.4, 28.2, 7.4, -0.5, 5)
	ground(29.5, 38)
	_frog(34.6, 2.4)
	_puddle(31)
	_hooks([[41.4, 2.9], [48.0, 2.9]])
	coin_row(44.0, 5.0, 2)


func _van_street() -> void:
	ground(51.5, 92)
	prop("lamp", 54, 9, 1)
	prop("bench", 62, 9, 2)
	prop("lamp", 74, 9, 1)
	prop("bin", 80, 9, 2)
	prop("lamp", 89, 9, 1)
	_puddle(56, true)
	_puddle(68, true)
	_puddle(77)
	_puddle(84, true)
	add_thing(Surge.new(65 * T, 92 * T))
	coin_row(70.0, 7.9, 3)
	box(81.6)
	coin_row(81.5, 5.9, 2)
	_frog(87.0, 2.0)
	ground(95.4, 101)
	coin_arc(92.2, 95.2, 7.4, 0.8, 4)


func _lids() -> void:
	_lid(103.8, 5.2)
	_lid(108.4, 4.2, 1.9)
	_hooks([[114.0, 0.9]])
	_lid(119.6, 5.0, 0.6)
	_lid(123.9, 5.0, 2.5)
	coin_row(103.5, 3.9, 1)
	coin_row(108.0, 2.9, 1)
	coin_row(116.6, 3.0, 2)
	coin_row(119.4, 3.7, 1)
	coin_row(123.6, 3.7, 1)


func _yarn_street() -> void:
	ground(126.5, 151)
	_frog(131.6, 2.4)
	prop("shelter", CHECK - 1.2, 9, 1)
	prop("lamp", 149, 9, 1)
	_puddle(129)
	_puddle(146.4, true)
	lady = add_thing(Figure.new(tex("lady"), 48, Vector2(143.6 * T, BASE), [0, 1], 4.0))
	var line := _hooks([[154.4, 2.9], [161.0, 2.9], [167.6, 2.9], [174.2, 2.9], [180.8, 2.9], [187.4, 2.9]])
	ground(156.6, 160.6)
	ground(170.0, 174.6)
	ground(183.0, 186.8)
	coin_row(158.0, 7.9, 2)
	coin_row(171.3, 7.9, 3)
	coin_row(184.2, 7.9, 2)
	ground(191, 214)
	prop("stall", 196.4, 9, 2)
	prop("lamp", 193, 9, 1)
	_puddle(203, true)
	lady_far = add_thing(Figure.new(tex("lady"), 48, Vector2(195.0 * T, BASE), [0, 1], 4.0))
	if not has_artifact:
		yarn = add_thing(Yarn.new(line))
		yarn.snapped.connect(func() -> void:
			if _once("snap"):
				say(player, 84, SAY.snap, 2.4))
		yarn.whole.connect(func() -> void: say(player, 84, SAY.whole, 2.2))


func _umbrellas() -> void:
	_brolly(208.0, 2.6, 4.6)
	coin_row(206.0, 7.9, 4)
	_hooks([[217.6, 2.9], [224.4, 1.9]])
	plat(229.0, 6.0, "gantry")
	_brolly(230.5, 0.4, 2.0)
	coin_row(229.6, 4.9, 3)
	plat(234.6, 3.4, "gantry")
	coin_row(235.2, 2.3, 3)
	_hooks([[240.6, -3.2]])
	plat(244.6, 1.2, "gantry")
	_hooks([[250.6, -4.2]])
	coin_row(245.2, 0.1, 3)
	for i in 5:
		coins.append(Vector2((254.6 + i * 0.8) * T, (1.0 + i * 1.5) * T))


func _boat_ride() -> void:
	ground(255, 269)
	prop("lamp", 257, 9, 1)
	_puddle(262)
	_frog(262.6, 3.0, 0.4)
	boat = add_thing(PaperBoat.new(271.6 * T, 302.0 * T, 8.8 * T))
	for i in 4:
		var frog: Leaper = add_thing(Leaper.new([278.6, 284.4, 291.6, 297.0][i] * T, BASE + 26, 128.0, [0.0, 0.9, 1.5, 0.3][i], 1.2))
		frog.boat = boat
	_brolly(290.0, 1.4, 5.0)
	coin_row(275.0, 6.6, 2)
	coin_row(281.0, 5.6, 2)
	coin_row(287.4, 6.6, 2)
	coin_row(294.0, 5.6, 2)


func _square() -> void:
	ground(304.4, END + 2)
	for x: float in [308.0, 325.0, 335.0]:
		prop("lamp", x, 9, 1)
	_puddle(310.5, true)
	_puddle(317)
	_puddle(321, true)
	_hooks([[310.0, 2.2], [316.5, 2.2], [323.0, 2.2]])


# ---------------------------------------------------------------- dogadjaji

func _physics_process(delta: float) -> void:
	super(delta)
	water.tick(delta, view)
	if player.position.y > BASE + 22.0 and not player.dead and _once("sink"):
		Sound.play("splash")
		fx.burst(Vector2(player.position.x, BASE + 14), 20, Color("e8f6fb"), 130.0, 300.0, 2, 0.6)


func _story(delta: float) -> void:
	_clock += delta
	var x := player.position.x / T
	match _scene:
		"talk":
			if _clock > 1.0 and _once("professor_says"):
				say(prof, 12, SAY.professor, 2.8)
			if _clock > 3.6:
				_washed()
		"ready":
			if _clock > 2.6:
				_scene = "boss"
				player.control = true
				prof.go("hover")
				_later(1.0, func() -> void: say(player, 84, SAY.hint, 2.2))
		"end":
			_ending()
		"boss", "wait":
			pass
		_:
			if x < 130.0:
				_first_half(x)
			else:
				_second_half(x)


func _first_half(x: float) -> void:
	if _clock > 0.7 and _once("start"):
		say(player, 84, SAY.start, 2.4)
	if x > 17.0 and _once("hook"):
		say(player, 84, SAY.hook, 3.4)
	if x > 29.5 and player.is_on_floor() and _once("first"):
		say(player, 84, SAY.first, 1.8)
	if x > 57.0 and player.is_on_floor() and _once("professor"):
		_scene = "talk"
		_clock = 0.0
		player.control = false
		player.stop()
		player.facing = 1
		prof.position = Vector2(62.5 * T, -5.0 * T)
		prof._y = 3.4 * T
		prof.go("talk")
		Sound.play("gust", 0.8)
	if x > 67.0 and _once("wave"):
		say(player, 84, SAY.wave, 1.8)
	if x > 98.0 and player.is_on_floor() and _once("lid"):
		say(player, 84, SAY.lid, 2.4)


func _washed() -> void:
	_scene = "play"
	Sound.play("splash")
	wash.spread(0.0, prof.position + Vector2(0, 60))
	_later(1.0, func() -> void:
		prof._y = -12.0 * T
		player.control = true
		say(player, 84, SAY.after, 1.8)
		_later(1.6, func() -> void: prof.go("hide")))


func _second_half(x: float) -> void:
	if x > CHECK and player.is_on_floor() and Progress.checkpoint != DayCard.day:
		checkpoint(Vector2((CHECK + 1.0) * T, BASE - 70))
		wash.spread(0.4, player.position + Vector2(0, -36))
		if _once("check"):
			_later(0.3, func() -> void: say(player, 84, SAY.check, 1.7))
	if yarn and not yarn.done:
		if x > 141.2 and player.is_on_floor() and x < 150.0 and _once("lady"):
			say(lady, 84, SAY.lady, 2.8)
			_later(3.0, func() -> void:
				if player.position.x < 165.0 * T:
					say(lady, 84, SAY.lady_how, 3.0))
		if x > 192.4 and x < 199.0 and player.is_on_floor() and _once("lady_wait"):
			say(lady_far, 84, SAY.lady_wait, 2.8)
	if yarn and yarn.done and x > 192.2 and player.is_on_floor() and _once("knit"):
		_knit()
	if x > 191.0 and player.is_on_floor() and _once("colour"):
		Sound.play("color")
		wash.spread(0.65, player.position + Vector2(0, -36))
	if x > 202.6 and player.is_on_floor() and _once("brolly"):
		say(player, 84, SAY.brolly, 2.0)
	if boat.riding and _once("boat"):
		say(player, 84, SAY.boat, 2.4)
	if x > ARENA.x + 2.5 and player.is_on_floor() and _once("boss"):
		_boss()


## Baka je uplela sal dok trepnes.
func _knit() -> void:
	_scene = "wait"
	player.control = false
	player.stop()
	player.auto_dir = 0.0
	player.facing = 1
	say(lady_far, 84, SAY.lady_bus, 2.0)
	_later(2.1, func() -> void:
		say(lady_far, 84, SAY.lady_knit, 2.0)
		lady_far.fps = 22.0
		Sound.play("knit")
		_later(0.9, func() -> void: Sound.play("knit")))
	_later(4.2, func() -> void:
		lady_far.frames = [2]
		say(lady_far, 84, SAY.lady_gift, 2.2))
	_later(6.3, func() -> void:
		var at := lady_far.position + Vector2(14, -46)
		take_artifact(at)
		hud.toast("", 0.0)
		var close := Reveal.new(tex("scarf_big"), get_canvas_transform() * at, 26.0)
		add_child(close)
		close.closed.connect(func() -> void:
			_scene = "play"
			lady_far.fps = 4.0
			lady_far.frames = [0, 1]
			player.control = true
			hud.toast("Secret artifact found")
			say(player, 84, SAY.got, 2.2)))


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
	prof.x0 = ARENA.x * T
	prof.x1 = ARENA.y * T
	prof._y = 3.5 * T
	prof.position = Vector2(318.5 * T, -6.0 * T)
	prof.go("talk")
	Sound.play("gust")
	_later(0.7, func() -> void: say(prof, 12, SAY.boss, 2.0))
	prof.hit.connect(func(left: int) -> void: say(prof, 12, SAY["hit%d" % left], 1.5))
	prof.beaten.connect(func() -> void:
		for t in things:                            # nista vise ne sme da je povredi
			if t is Drop or t is Gush or t is Surge:
				t.gone = true
		_scene = "end"
		_clock = 0.0
		say(prof, 12, SAY.flip, 2.4)
		Sound.play("gust"))


# ---------------------------------------------------------------- kraj

func _ending() -> void:
	if _clock > 0.9 and _once("calm"):
		player.control = false
		player.auto_dir = 0.0
		Sound.play("color")
		wash.spread(1.0, player.position + Vector2(0, -36), 1.4)
		create_tween().tween_property(rain, "amount", 0.0, 1.6)
		create_tween().tween_property(rain, "snow", 1.0, 3.0)
		create_tween().tween_property(sky, "storm", 0.15, 2.0)
	if _clock > 3.4 and _once("cold"):
		prof.go("hide")
		player.front = true
		say(player, 84, SAY.cold, 2.2)
	if _clock > 4.6 and _once("freeze"):            # bare se zalede jedna po jedna
		Sound.play("freeze")
		for s in puddles:
			s.modulate = Color(1.35, 1.35, 1.3)
			if absf(s.position.x - player.position.x) < 400.0:
				fx.burst(s.position + Vector2(s.texture.get_width() / 2.0, 0), 8, Color.WHITE, 50.0, 60.0, 2, 0.7)
	if _clock > 5.8 and _once("last"):
		say(player, 84, SAY.last, 2.6)
	if _clock > 8.4 and _once("card"):
		Sound.play("win")
		fx.burst(player.position + Vector2(0, -64), 34, Art.WARM, 140.0, 90.0, 2, 1.2)
		hud.card("Day 9 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
	if _clock > 11.6 and _once("home"):
		finish()


## U kojoj je zoni polje x (za provere).
func zone_at(x: float) -> Vector2:
	return (ARENA if _said.get("boss", false) and x > ARENA.x else Vector2(0, END)) * T
