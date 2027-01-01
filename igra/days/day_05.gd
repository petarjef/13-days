extends Level
## 5. dan: trzni centar. Profesor je preko razglasa ozivio manekene: pomeraju se samo kad ih Jovana ne gleda.
## Redom: ulaz, prva roletna, pokretne stepenice na sprat i na krov, lift, trake na kasama, sala u kojoj svetla trepere, butik, bos.
## Tajni artefakt je kaput: kosta PRICE novcica u butiku No. 13. Ko nije skupio dovoljno, ne moze da ga kupi.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "Five minutes of shopping.\nI deserve it.",
	"professor": "ATTENTION, SHOPPERS!\nEverything must go. Especially you.",
	"moved": "Wait. Was that mannequin\nstanding there before?",
	"rule": "So you only move when\nI am not looking.",
	"stairs": "Wrong way, stairs!",
	"lift": "Come on, lift...\nBoth of them. Eyes open.",
	"sky": "Almost on the roof already.",
	"check": "That was not\nmy good side.",
	"belts": "Items in the bagging area.\nMe.",
	"dark": "No, no, no.\nNot the lights!",
	"butik": "Oh. That coat.",
	"poor": "%d coins? I only have %d.",
	"bought": "Worth every coin.",
	"boss": "BIG SALE!\nMIND YOUR HEAD.",
	"idea": "Mind yours.",
	"clean": "Clean-up on aisle... all of them.",
	"closed": "THE MALL IS NOW CLOSED.\nALL DOORS ARE LOCKED.",
	"roof": "Then I am going\nover the roofs.",
}
const PRICE := 40
const CHECK := 157.0
const BUTIK := 249.0
const ARENA := Vector2(280, 300)
const END := 334.0
const DARK := Vector2(208, 241)                 # gde svetla trepere

static var intro_seen := false

## Da li su manekeni ozivili i da li gori svetlo. Ovo citaju Doll i BigDoll.
var alive := false
var lit := true
var boss: BigDoll
var sale: BigDoll.Sale
var pushes: Array[BigDoll.Push] = []
var first_gate: Shutter
var boss_gate: Shutter
var lift: LiftDoor
var coat: Sprite2D
var _scene := "play"
var _clock := 0.0
var _speaker: Node2D
var _paying := 0
var _pay_wait := 0.0
var _still := 0.0               # koliko dugo stoji ispred kaputa
var _dark_clock := 0.0
var _flash := 0.0
var _tag := Node2D.new()
var _white := CanvasLayer.new()                 # bljesak foto kabine


func _build() -> void:
	art = "day05"
	floor_art = {"mall": [tex("mall"), tex("mall_edge")]}
	pit_art = tex("mall")
	zone = Vector2(0, END) * T
	wall(-1, 1, -40)
	wall(END, 1, -40)
	_walls()
	_entrance()
	_upstairs()
	_belts()
	_dark_hall()
	_butik()
	_arena()
	_exit()
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # tajni: pred velikim manekenom
		player.position = Vector2((ARENA.x + 0.6 if far else CHECK + 3.2) * T, BASE)
		wash.amount = 0.65 if far else 0.35
		_said["half"] = far
		alive = true
		for k: String in ["professor", "moved", "rule", "stairs", "lift", "sky", "check"]:
			_said[k] = true
	else:
		player.position = Vector2(4.6 * T, BASE)
		wash.amount = 1.0
		_said["start"] = intro_seen
		intro_seen = true


# ---------------------------------------------------------------- slaganje

const NAMES := {"m_shoes": ["SOLE MATES", 45], "m_toys": ["TOY BOX", 45], "m_dress": ["TWIRL", 45], "m_scent": ["EAU LA LA", 45], "m_books": ["READ ME", 45],
	"m_sweets": ["SUGAR RUSH", 45], "m_closed": ["COMING SOON", 45], "m_door": ["CITY MALL", 50], "m_butik": ["No. 13", 46]}


## Red izloga na jednom spratu, od polja x0 dok ne predje x1.
func _shops(x0: float, x1: float, row: float, names: Array[String]) -> void:
	var i := 0
	var x := x0
	while x < x1 - 0.1:
		var n := names[i % names.size()]
		prop(n, x, row, -8)
		if NAMES.has(n):
			_sign(Vector2((x + 3) * T, row * T - 236 + NAMES[n][1]), NAMES[n][0], Art.PAPER if n != "m_butik" else Color("f6db94"))
		x += 6.0
		i += 1


func _sign(at: Vector2, text: String, color: Color, z := -7, size := 2) -> Node2D:
	var s := Node2D.new()
	s.position = at
	s.z_index = z
	s.scale = Vector2(size, size)
	s.draw.connect(func() -> void: Art.text(s, 1, -4, text, color, true, 1))
	add_child(s)
	return s


func _walls() -> void:
	var band := Node2D.new()                        # zid iza medjuspratova, da se kroz rupe ne vidi nebo
	band.z_index = -9
	band.draw.connect(func() -> void:
		for row: float in [1.0, -7.0]:
			var from := 96.0 if row < 0.0 else 0.0
			var to := 156.0 if row < 0.0 else END
			band.draw_rect(Rect2(from * T, row * T, (to - from) * T, 20), Color("b99f90"))
			band.draw_rect(Rect2(from * T, row * T + 14, (to - from) * T, 6), Color("8f7a74")))
	add_child(band)
	_shops(0, 150, 9, ["m_door", "m_window", "m_shoes", "m_wall", "m_dress", "m_toys", "m_scent", "m_wall", "m_books", "m_sweets", "m_closed"])
	_shops(150, END, 9, ["m_wall", "m_sweets", "m_shoes", "m_closed", "m_wall", "m_toys", "m_books", "m_closed", "m_scent", "m_dress", "m_wall", "m_shoes", "m_sweets", "m_closed", "m_closed", "m_toys"])
	_shops(0, END, 1, ["m_window", "m_books", "m_wall", "m_scent", "m_toys", "m_closed", "m_dress", "m_sweets", "m_wall", "m_shoes"])
	_shops(96, 156, -7, ["m_glass"])


func _doll(x: float, kind: int, from: float, to: float, row := 9.0) -> void:
	add_thing(Doll.new(x * T, row * T, kind, from * T, to * T))


func _stairs(x0: float, row0: float, x1: float, row1: float, v: float) -> Escalator:
	return add_thing(Escalator.new(Vector2(x0, row0) * T, Vector2(x1, row1) * T, v))


func _gift(x: float, row := 8.0) -> void:
	box(x, row, "gift_a" if int(x + row) % 2 else "gift_b")


func _entrance() -> void:
	ground(0, 150, 9, "mall")
	slab(0, 50, 1)
	prop("plant", 1.0, 9, 1)
	prop("plant", 6.6, 9, 1)
	prop("bench", 8.4, 9, 1)
	coin_row(9.0, 7.9, 4)
	_gift(16)
	_gift(20)
	_gift(21)
	_gift(21, 7)
	coin_row(20.0, 5.0, 3, 0.8)
	add_thing(Suitcase.new([Vector2(23.4, 9) * T, Vector2(29.6, 9) * T], 78.0, true))
	coin_arc(23.6, 29.4, 6.8, 1.0, 5)
	prop("podium", 32.0, 9, 1)
	_doll(32.6, 1, 31, 43.4)
	_speaker = Node2D.new()
	_speaker.position = Vector2(36.4 * T, 52 + 34)
	add_child(_speaker)
	prop("speaker", 36.4 - 23.0 / T, 2.75, 1)
	coin_row(38.0, 7.9, 4)
	first_gate = add_thing(Shutter.new(44.4 * T, 3.4))
	prop("plant", 47.0, 9, 1)


## Dva sprata: gore stepenicama koje pomazu, pa stepenicama koje idu nizbrdo. Rupe na spratu imaju tende ispod.
func _upstairs() -> void:
	_stairs(50, 9, 66, 1, 66.0)
	for i in 6:
		coins.append(Vector2(53 + i * 2.2, 6.0 - i * 1.1) * T)
	slab(66, 78, 1)
	_doll(72.4, 0, 66.6, 77.4, 1)
	coin_row(69.0, -0.1, 3)
	add_thing(Tent.new(80 * T, 7.7 * T))
	coin_arc(77.6, 82.4, -0.6, 1.6, 5)
	slab(82, 92, 1)
	_gift(84.6, 0)
	_doll(88.6, 2, 82.6, 91.4, 1)
	add_thing(Tent.new(94.4 * T, 7.7 * T))
	coin_arc(91.6, 97.2, -0.8, 1.8, 5)
	slab(97, 104, 1)
	# dole, ako padne pored tende
	coin_row(71, 7.9, 5)
	coin_row(84, 7.9, 5)
	add_thing(Suitcase.new([Vector2(84, 9) * T, Vector2(90, 9) * T], 80.0, true))
	wall(100, 1, 1.6, 9)
	prop("shutter", 99.8, 9, 2)
	# nizbrdo: kofer na svakih par sekundi
	_stairs(104, 1, 120, -7, -70.0)
	add_thing(Suitcase.Row.new([Vector2(122.4, -7) * T, Vector2(120, -7) * T, Vector2(104, 1) * T, Vector2(97.2, 1) * T, Vector2(96.6, 1) * T], 125.0, 3.0))
	for i in 4:
		coins.append(Vector2(107.4 + i * 3.2, -2.6 - i * 1.6) * T)
	slab(120, 150, -7)
	coin_row(123, -8.1, 4)
	_doll(127.4, 0, 120.6, 149, -7)
	_doll(146.0, 1, 120.6, 149, -7)
	lift = add_thing(LiftDoor.new(137 * T, -7 * T, 5.4))
	lift.entered.connect(func() -> void: _travel(153.4, zone, 9.0, func() -> void: player.velocity = Vector2.ZERO))
	prop("plant", 131.0, -7, 1)
	prop("plant", 141.4, -7, 1)
	wall(150, 1, -20, 9)


func _belts() -> void:
	slab(150, 206, 1)
	var arrived: LiftDoor = add_thing(LiftDoor.new(153.4 * T, BASE, 0.0))
	arrived.charge = 1.0
	arrived.open = 1.0
	arrived.used = true
	ground(150, 172, 9, "mall")
	prop("booth", CHECK - 1.6, 9, 1)
	_sign(Vector2((CHECK - 1.6) * T + 54, BASE - 109), "PHOTO", Color("a3353c"), 2, 1)
	prop("bench", 162.4, 9, 1)
	coin_row(162.8, 7.9, 4)
	_gift(168)
	_gift(169)
	_gift(169, 7)
	# trake na kasama, iznad magacina
	_stairs(173.2, 9, 179.2, 9, 84.0)
	coin_row(174.6, 7.6, 4)
	_stairs(182.0, 9, 188.4, 9, -90.0)
	coin_row(183.4, 7.6, 4)
	coin_arc(179.8, 181.6, 6.2, 0.4, 3)
	coin_arc(189.0, 190.6, 5.8, 0.4, 3)
	add_thing(Suitcase.Row.new([Vector2(187.5, 9) * T, Vector2(182.2, 9) * T, Vector2(181.8, 9) * T], 96.0, 3.4))
	_stairs(191.0, 7.6, 196.6, 7.6, 110.0)
	coin_row(192.2, 6.2, 4)
	_stairs(199.6, 8.4, 204.4, 8.4, -76.0)
	coin_arc(196.4, 200.0, 5.4, 1.2, 4)
	coin_row(201.0, 7.0, 3)


## Sala u kojoj svetla trepere: u mraku se manekeni pomeraju i kad ih gleda.
func _dark_hall() -> void:
	ground(206, 262, 9, "mall")
	slab(206, 209.4, 1)
	slab(224, END - 21, 1)
	add_thing(Tent.new(212.4 * T, 7.7 * T, 960.0))
	slab(214, 222, 2)
	coin_row(214.8, 0.8, 9, 0.8)
	coin_row(215.2, 0.3, 8, 0.8)
	wall(224, 1, -40, 1.5)                          # gornjim spratom ne moze dalje: dole kroz rupu, nazad u salu
	prop("shutter", 224.1, 1, 2)
	prop("shutter_box", 223.95, -5.4, 3)
	_doll(216.4, 1, 210.6, 239.0)
	_gift(220)
	_doll(224.0, 0, 221.2, 239.0)
	coin_row(222.4, 7.9, 4)
	_gift(228)
	_gift(229)
	_gift(229, 7)
	coin_row(228.2, 5.0, 3, 0.8)
	_doll(234.6, 2, 230.2, 239.0)
	coin_row(232.0, 7.9, 4)
	coin_row(236.6, 7.9, 3)
	add_thing(Shutter.new(240.2 * T, 3.0))


func _butik() -> void:
	prop("m_butik", BUTIK - 3.0, 9, -7)
	_sign(Vector2(BUTIK * T, BASE - 190), "No. 13", Color("f6db94"), -6)
	prop("counter", BUTIK + 1.2, 9, 2)
	prop("stand", BUTIK - 1.4, 9, 2)
	coat = prop("coat", BUTIK - 1.4 - 8.0 / T, 8.7, 28)
	coat.visible = not has_artifact
	_tag.position = Vector2((BUTIK - 0.5) * T, BASE - 128)
	_tag.z_index = 28
	_tag.draw.connect(_draw_tag)
	add_child(_tag)
	_white.layer = 9
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.color = Color(1, 1, 1, 0)
	_white.add_child(r)
	add_child(_white)
	coin_row(242.0, 7.9, 3)
	prop("plant", 243.6, 9, 1)
	prop("plant", 254.6, 9, 1)
	# jos dve trake pred bosa
	_stairs(263.2, 8.4, 268.8, 8.4, -92.0)
	coin_row(264.4, 7.0, 4)
	add_thing(Suitcase.Row.new([Vector2(267.9, 8.4) * T, Vector2(263.4, 8.4) * T, Vector2(263.0, 8.4) * T], 110.0, 3.0))
	_stairs(271.6, 7.4, 276.4, 7.4, 96.0)
	coin_row(272.4, 6.0, 4)


func _draw_tag() -> void:
	var text := "SOLD" if has_artifact else str(PRICE)
	_tag.draw_rect(Rect2(-24, -11, 48, 22), Art.INK)
	_tag.draw_rect(Rect2(-22, -9, 44, 18), Art.PAPER)
	_tag.draw_set_transform(Vector2(-6 if not has_artifact else 0, 0), 0.0, Vector2(2, 2) if not has_artifact else Vector2.ONE)
	Art.text(_tag, 1, -4, text, Color("a3353c"), true, 1)
	_tag.draw_set_transform(Vector2.ZERO)
	if not has_artifact:
		_tag.draw_texture_rect_region(COIN, Rect2(6, -7, 14, 14), Rect2(0, 0, 14, 14))


## Sala: dva balkona sa dugmetom, reklama iznad sredine.
func _arena() -> void:
	ground(278, END, 9, "mall")
	var mid := (ARENA.x + ARENA.y) / 2 * T
	var spot := Node2D.new()                        # krug na podu ispod reklame
	spot.position = Vector2(mid, BASE)
	spot.z_index = 1
	spot.draw.connect(func() -> void:
		for i in 7:
			spot.draw_rect(Rect2(-60 + i * 18, 1, 10, 3), Color("c9545a")))
	add_child(spot)
	boss = add_thing(BigDoll.new(mid, ARENA.x * T, ARENA.y * T))
	boss.hurt.connect(_boss_hurt)
	boss.beaten.connect(_boss_done)
	sale = add_thing(BigDoll.Sale.new(mid, 128, boss))
	for side in 2:
		var x := ARENA.x + 0.2 if side == 0 else ARENA.y - 0.2 - 4.7
		prop("balcony", x, 6.4, 6).position.y = 6.4 * T
		_body(Rect2(x * T, 6.4 * T, 150, 10), true)
		var b: BigDoll.Push = add_thing(BigDoll.Push.new((ARENA.x + 3.9 if side == 0 else ARENA.y - 3.9) * T, 6.4 * T))
		b.pressed.connect(sale.drop)
		pushes.append(b)
	boss_gate = add_thing(Shutter.new((ARENA.y + 0.3) * T, 1.0))
	boss_gate.locked = true
	prop("speaker", ARENA.x + 3.0, 2.75, 1)


func _exit() -> void:
	prop("plant", 303.0, 9, 1)
	_stairs(306, 9, 322, 1, 66.0)
	slab(322, END, 1)
	prop("roof_door", 328.6, 1, 1)
	var plate := Node2D.new()
	plate.position = Vector2(329.6 * T, 32 - 110)
	plate.z_index = 2
	plate.draw.connect(func() -> void:
		plate.draw_rect(Rect2(-32, -11, 64, 22), Art.INK)
		plate.draw_rect(Rect2(-30, -9, 60, 18), Color("2f6b52")))
	add_child(plate)
	_sign(Vector2(329.6 * T, 32 - 110), "ROOF", Color("f2ead8"), 2, 2)
	for i in 5:
		coins.append(Vector2(309 + i * 2.4, 6.0 - i * 1.2) * T)


# ---------------------------------------------------------------- dogadjaji

func _physics_process(delta: float) -> void:
	super(delta)
	_tag.queue_redraw()
	(_white.get_child(0) as ColorRect).color.a = _flash * 0.85


func _story(delta: float) -> void:
	_clock += delta
	_flash = maxf(_flash - delta * 2.2, 0.0)
	var x := player.position.x / T
	if not player.dead and not over and player.position.y > BASE + 60.0:
		lose()
		return
	match _scene:
		"boss":
			_boss_fight()
		"home":
			_go_home()
		_:
			if x < 150.0:
				_first_half(x)
			else:
				_second_half(x)
	_lights(delta, x)
	_pay(delta)
	_tick_push()


func _first_half(x: float) -> void:
	if _clock > 0.7 and _once("start"):
		say(player, 84, SAY.start, 2.6)
	if x > 35.0 and _once("professor"):
		alive = true
		wash.spread(0.0, _speaker.position)
		Sound.play("dingdong")
		shake(2.0, 0.3)
		say(_speaker, 0, SAY.professor, 3.6)
	if x > 40.5 and _clock > 0.0 and _said.get("professor", false) and _once("moved"):
		_later(1.6, func() -> void: say(player, 84, SAY.moved, 2.6))
	if x > 45.4 and _once("rule"):
		say(player, 84, SAY.rule, 2.6)
	if x > 98.0 and player.position.y < 2 * T and _once("stairs"):
		say(player, 84, SAY.stairs, 1.8)
	if x > 121.0 and player.position.y < -5 * T and _once("sky"):
		say(player, 84, SAY.sky, 1.8)
	if x > 133.0 and player.position.y < -5 * T and _once("lift"):
		say(player, 84, SAY.lift, 2.8)


func _second_half(x: float) -> void:
	if x > CHECK - 1.2 and x < CHECK + 4.0 and player.is_on_floor() and Progress.checkpoint != DayCard.day:
		_flash = 1.0
		Sound.play("shelf")
		checkpoint(Vector2(CHECK * T, BASE - 60))
		wash.spread(0.35, Vector2(CHECK * T, BASE - 60))
		if _once("check"):
			_later(0.6, func() -> void: say(player, 84, SAY.check, 2.2))
	if x > 170.6 and x < 180.0 and _once("belts"):
		say(player, 84, SAY.belts, 2.4)
	if x > DARK.x and x < DARK.y and _once("dark"):
		_dark_clock = 2.1
		_later(0.5, func() -> void: say(player, 84, SAY.dark, 2.2))
	if x > 242.0 and _once("half"):
		Sound.play("color")
		wash.spread(0.65, player.position + Vector2(0, -36))
	if x > BUTIK - 4.0 and x < BUTIK + 4.0 and not has_artifact and _once("butik"):
		say(player, 84, SAY.butik, 1.6)
	if x > ARENA.x + 1.4 and _scene == "play" and boss.state == "wait" and player.is_on_floor():
		_start_boss()
	if boss.state == "done" and x > 326.0 and player.is_on_floor() and player.position.y < 2 * T and _scene == "play":
		_scene = "home"
		_clock = 0.0
		player.control = false
		player.auto_dir = 0.0


## Svetla: gore, zatrepere, pa se na kratko ugase.
func _lights(delta: float, x: float) -> void:
	if x > DARK.x and x < DARK.y and player.position.y > 3 * T and not player.dead:
		_dark_clock += delta
		var t := fmod(_dark_clock, 4.2)
		var was := lit
		lit = t < 3.1
		if t > 2.4 and t < 3.1:
			dark.amount = 0.55 if int(t * 16.0) % 2 else 0.0
			if _once("buzz%d" % int(_dark_clock / 4.2)):
				Sound.play("buzz", 0.7)
		else:
			dark.amount = 0.0 if lit else 1.0
		if was and not lit:
			Sound.play("slam", 0.4)
	else:
		lit = true
		dark.amount = move_toward(dark.amount, 0.0, delta * 4.0)
	dark.radius = 104.0


## Butik: stane kod kaputa, i ako ima dovoljno, novcici odu na kasu.
func _pay(delta: float) -> void:
	_pay_wait = maxf(_pay_wait - delta, 0.0)
	if _paying > 0:
		var n := mini(2, _paying)
		_paying -= n
		coin_count -= n
		if Engine.get_physics_frames() % 4 == 0:
			Sound.play("coin", 0.4)
		if _paying <= 0:
			_buy()
		return
	if has_artifact or not coat.visible or over or player.dead or absf(player.position.x - _tag.position.x) > 26.0 or absf(player.velocity.x) > 12.0 or not player.is_on_floor():
		_still = 0.0
		return
	_still += delta
	if _still < 0.35:                               # mora da zastane, da kupovina ne bude slucajna
		return
	if coin_count >= PRICE:
		_paying = PRICE
		player.control = false
		player.stop()
	elif _pay_wait <= 0.0:
		_pay_wait = 4.0
		say(player, 84, SAY.poor % [PRICE, coin_count], 2.6)


func _buy() -> void:
	Sound.play("cash")
	coat.visible = false
	var at := _tag.position + Vector2(0, 74)
	take_artifact(at)
	hud.toast("", 0.0)
	var close := Reveal.new(tex("coat_big"), get_canvas_transform() * at, 62.0)
	add_child(close)
	close.closed.connect(func() -> void:
		player.control = true
		hud.toast("Secret artifact found")
		say(player, 84, SAY.bought, 2.4))


# ---------------------------------------------------------------- bos

func _start_boss() -> void:
	secret_checkpoint()
	_scene = "boss"
	_clock = 0.0
	zone = ARENA * T
	wall(ARENA.x - 1, 1, -10)
	player.control = false
	player.stop()
	player.facing = 1
	Sound.play("dingdong")
	var mic := Node2D.new()
	mic.position = Vector2(ARENA.x * T + 120, 96)
	add_child(mic)
	say(mic, 0, SAY.boss, 3.0)


func _boss_fight() -> void:
	if _clock > 3.0 and _once("fight"):
		boss.state = "hunt"
		player.control = true
		pushes[0].on = true
		say(player, 84, SAY.idea, 1.8)
	if boss.state != "done" and _said.get("fight", false):
		hud.meter = "BIG SALE"
		hud.meter_left = boss.hp


func _boss_hurt() -> void:
	wash.spread(minf(wash.amount + 0.1, 0.9), boss.position, 0.6)
	boss.guard = (ARENA.y - 4.0 if (3 - boss.hp) % 2 else ARENA.x + 4.0) * T
	var next := pushes[(3 - boss.hp) % 2]
	_later(2.4, func() -> void: next.on = true)
	# u pomoc stigne i mali maneken, sa strane na kojoj ona nije
	var left := player.position.x > boss.position.x
	_later(2.6, func() -> void:
		for t in things:
			if t is Doll and t.position.x > ARENA.x * T:
				t.gone = true
		_doll(ARENA.x + 1.2 if left else ARENA.y - 1.2, 2 - boss.hp % 3, ARENA.x + 0.4, ARENA.y - 0.4))


## Reklama promasi: isto dugme opet zasvetli.
func _tick_push() -> void:
	if _scene == "boss" and boss.state == "hunt" and sale.state == "up" and not pushes[0].on and not pushes[1].on and _said.get("fight", false):
		pushes[(3 - boss.hp) % 2].on = true


func _boss_done() -> void:
	_scene = "play"
	hud.meter = ""
	for b in pushes:
		b.on = false
	for t in things:
		if t is Doll and t.position.x > 260 * T:
			t.gone = true
			fx.burst(t.position + Vector2(0, -30), 16, Color("ead9c6"), 140.0, 260.0, 3, 0.8)
	alive = false
	zone = Vector2(ARENA.x, END) * T
	Sound.play("win")
	wash.spread(1.0, boss.position + Vector2(0, -50))
	boss_gate.release()
	_later(1.2, func() -> void: say(player, 84, SAY.clean, 2.4))


# ---------------------------------------------------------------- kraj

func _go_home() -> void:
	if _once("closed"):
		Sound.play("dingdong")
		player.stop()
		var mic := Node2D.new()
		mic.position = player.position + Vector2(-90, -150)
		add_child(mic)
		say(mic, 0, SAY.closed, 2.6)
	if _clock > 1.4:                                # svetla se gase
		dark.amount = minf((_clock - 1.4) * 0.8, 0.5)
		dark.radius = 130.0
	if _clock > 2.9 and _once("roof"):
		player.front = true
		say(player, 84, SAY.roof, 2.2)
	if _clock > 4.6 and _once("card"):
		Sound.play("win")
		fx.burst(player.position + Vector2(0, -64), 34, Art.WARM, 140.0, 90.0, 2, 1.2)
		hud.card("Day 5 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
	if _clock > 7.8 and _once("home"):
		finish()


## U kojoj je zoni polje x (za provere).
func zone_at(x: float) -> Vector2:
	return (ARENA if x > ARENA.x and x < ARENA.y else Vector2(0, END)) * T
