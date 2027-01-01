extends Level
## 8. dan: san o oblacima. Jovana zaspi u bioskopu i probudi se na oblaku, sa plastom na ledjima.
## Samo danas: dok drzi Space i pada, lebdi, a vetar je nosi dok lebdi.
## Redom: sedista na oblaku, meki oblaci, prvi let, stub vetra, vetar u ledja, ovce, krevet (checkpoint i kravica), munje, vetar u celo, beg od oluje, kisa.
## Tajni artefakt je plisana kravica na balonu: vetar je odnese cim joj se pridje, a ko je stigne pre kraja puta, uhvati je.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "Did I fall asleep\nat the cinema?",
	"cape": "I have a cape.\nBest dream ever.",
	"soft": "These ones are\nvery soft. Too soft.",
	"professor": "NO DREAMING BEFORE MY EXAM!\nI WILL BLOW IT ALL AWAY!",
	"far": "That is far.\nGood thing I have a cape.",
	"float": "I am flying!\nWell. Falling slowly.",
	"up": "Going up!",
	"sheep1": "One sheep...",
	"sheep2": "Two sheep...",
	"sheep3": "Three. I am already\nasleep, thank you.",
	"check": "A bed. In a dream.\nThat is very me.",
	"cow": "Is that a cow?\nOn a balloon?",
	"run": "Hey! Come back here\nwith that cow!",
	"lost": "She flew off. Maybe\nthe wind brings her back.",
	"back": "There she is again.",
	"got": "Got you. You are\ncoming home with me.",
	"bolt": "Those clouds\nlook angry.",
	"head": "Now the wind is\nagainst me too?",
	"chase": "ENOUGH! WAKE UP\nAND STUDY!",
	"five": "Five more minutes!",
	"nowhere": "NOWHERE LEFT TO RUN!",
	"who": "Who said anything\nabout running?",
	"leak": "WAIT... AM I LEAKING?",
	"rain": "So that is where\nrain comes from.",
	"land": "Soft landing.",
	"awake": "Wet shoes. Yes.\nI am awake.",
}
const END := 372.0
const CHECK := 174.6
const STREET := Vector2(400, 432)

static var intro_seen := false

var sky: DreamSky
var rain: Rain
var cow: Cow
var prof: StormProf
var bolts: Array[Bolt] = []
var sheep: Array[Sheep] = []
var _scene := "play"
var _clock := 0.0
var _floated := 0.0             # koliko je ukupno lebdela (za savet na pocetku)
var _hint := Node2D.new()
var _isle_art: Texture2D = preload("res://assets/day08/isle.png")


func _init() -> void:
	backdrop.free()
	sky = DreamSky.new()
	backdrop = sky


func _build() -> void:
	art = "day08"
	_pits.visible = false
	zone = Vector2(0, END) * T
	player.wear_cape(tex("jovana"), tex("cape"))
	player.opened.connect(func() -> void: Sound.play("cape", 0.6))
	rain = Rain.new(self)
	add_child(rain)
	_hint.z_index = 65
	_hint.draw.connect(_draw_hint)
	add_child(_hint)
	prof = add_thing(StormProf.new())
	wall(-1, 1, -60)
	_first_clouds()
	_winds()
	_sheep_part()
	_bed()
	_angry_part()
	_chase_part()
	_street()
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # tajni: pred beg od oluje
		player.position = Vector2(276.6 * T, -5 * T) if far else Vector2((CHECK + 1.6) * T, 2 * T)
		wash.amount = 0.65 if far else 0.4
		sky.storm = 0.15 if far else 0.0
		_floated = 9.0
		for k: String in ["soft", "professor", "far", "float", "up", "check"]:
			_said[k] = true
		if far:
			for k: String in ["cow", "bolt", "head", "half"]:
				_said[k] = true
	else:
		player.position = Vector2(4.6 * T, 9 * T)
		_said["start"] = intro_seen
		intro_seen = true


# ---------------------------------------------------------------- slaganje

## Ostrvo od oblaka: x je leva ivica, tiles sirina (neparan broj, najmanje 3), row visina na kojoj se hoda.
func _isle(x: float, tiles: int, row: float) -> void:
	var w := tiles * T
	floors.append({"x0": x * T + 6, "x1": x * T + w - 6, "y": row * T, "kind": "isle"})
	_body(Rect2(x * T + 6, row * T, w - 12, 12), true)
	var n := Node2D.new()
	n.position = Vector2(x * T, row * T - 8)
	n.z_index = 4
	n.draw.connect(func() -> void:
		n.draw_texture_rect_region(_isle_art, Rect2(0, 0, 48, 72), Rect2(0, 0, 48, 72))
		for i in (w - 96) / 64:
			n.draw_texture_rect_region(_isle_art, Rect2(48 + i * 64, 0, 64, 72), Rect2(48 + (i * 2 % 3) * 64, 0, 64, 72))
		n.draw_texture_rect_region(_isle_art, Rect2(w - 48, 0, 48, 72), Rect2(240, 0, 48, 72)))
	add_child(n)


func _soft(x: float, row: float, kind := "l") -> void:
	add_thing(SoftCloud.new(x * T, row * T, kind))


func _grump(x: float, row: float, span := 2.0, phase := 0.0) -> void:
	add_thing(Grump.new(x * T, row * T, (x - span) * T, (x + span) * T, phase))


## Vetar koji se oseca samo pod plastom. push.y manje od nule dize. Stub je dovoljno sirok da ga prodje i ko sve vreme drzi desno.
func _wind(x0: float, x1: float, row0: float, row1: float, push: Vector2, blow := 0.0, calm := 0.0, phase := 0.0) -> Draft:
	var d := Draft.new(Rect2(x0 * T, row0 * T, (x1 - x0) * T, (row1 - row0) * T), push, blow, calm, phase)
	d.cape_only = true
	return add_thing(d)


func _bolt(x: float, row: float, low: float, seconds := 2.8, phase := 0.0) -> void:
	bolts.append(add_thing(Bolt.new(x * T, row * T, low * T, seconds, phase)))


func _sheep(x: float, row: float, n: int, dx := 0.0) -> void:
	sheep.append(add_thing(Sheep.new(x * T, row * T, n, dx * T)))


func _first_clouds() -> void:
	_isle(0, 15, 9)
	prop("seats", 1.4, 9, 6)
	coin_row(8.4, 7.9, 4)
	_isle(18, 9, 8.6)
	coin_arc(14.6, 18.6, 7.2, 1.0, 4)
	_soft(29.0, 8.2)
	_soft(34.0, 7.7, "s")
	_soft(38.2, 7.2)
	coin_row(30.0, 7.0, 2)
	coin_row(34.8, 6.5, 1)
	coin_row(39.2, 6.0, 2)
	_isle(43.6, 11, 7.5)
	_isle(62, 11, 7.5)                          # prvi let: rupa je 7,4 polja, a plastom moze oko 11
	coin_arc(55.8, 61.0, 5.0, 1.4, 6)
	_grump(68.8, 7.5, 1.8)
	_soft(75.0, 7.0, "s")
	_isle(79, 7, 7.5)


func _winds() -> void:
	_wind(87.2, 92.8, -1.6, 10.5, Vector2(0, -290))
	for i in 6:
		coins.append(Vector2(89.8 * T, (7.0 - i * 1.3) * T))
	_isle(94, 9, 0.5)
	_grump(98.8, 0.5, 2.0, 1.2)
	_wind(103.4, 119.0, -7.0, 4.0, Vector2(170, 0))
	coin_arc(105.6, 116.4, -2.0, 0.6, 8)
	_isle(117.4, 13, 1)


func _sheep_part() -> void:
	_sheep(126.0, 1, 1, 1.4)
	_isle(130.8, 7, -4.5)
	coin_row(128.8, -3.6, 1)
	coin_row(133.0, -5.6, 4)
	_isle(142.2, 3, -4)
	_sheep(143.7, -4, 2)
	_isle(149.4, 3, -4)
	_sheep(150.9, -4, 3)
	coin_arc(144.6, 149.8, -9.4, 0.8, 4)
	_isle(156, 9, -9)
	prop("nightlamp", 161.6, -9, 3)
	coin_row(158.0, -10.1, 3)
	for i in 6:
		coins.append(Vector2((165.6 + i * 1.1) * T, (-9.0 + i * 1.5) * T))


## Krevet na oblaku: checkpoint. Iznad njega ide put kojim vetar nosi kravicu, pa ko padne, padne na meko.
func _bed() -> void:
	_isle(170, 33, 2)
	prop("bed", 176.4, 2, 3)
	prop("nightlamp", 174.6, 2, 2)
	_wind(195.4, 200.0, -7.4, 2.8, Vector2(0, -290))
	_soft(190.4, -5.4)
	_soft(185.6, -5.4)
	_soft(180.8, -5.4)
	_wind(172.8, 177.4, -14.6, -3.2, Vector2(0, -290))
	_soft(180.0, -12.4)
	_soft(184.8, -12.4)
	_soft(189.6, -12.4)
	_soft(194.4, -12.4)
	var path: Array[Vector2] = [Vector2(188.6, 0.2), Vector2(195.4, -0.2), Vector2(197.6, -2.0), Vector2(197.6, -6.6), Vector2(194.0, -7.4), Vector2(178.0, -7.0), Vector2(175.0, -8.2), Vector2(175.2, -13.4), Vector2(178.6, -14.2), Vector2(198.0, -13.8), Vector2(203.0, -18.0)]
	for i in path.size():
		path[i] *= T
	cow = Cow.new(path)
	cow.took_off.connect(func() -> void:
		if _once("run"):
			say(player, 84, SAY.run, 2.0))
	cow.lost.connect(func() -> void: say(player, 84, SAY.lost, 2.6))
	cow.returned.connect(func() -> void:
		if _once("back"):
			say(player, 84, SAY.back, 1.8))
	cow.caught.connect(_got_cow)
	if not has_artifact:
		add_thing(cow)


func _angry_part() -> void:
	_soft(204.6, 1.8)
	_soft(209.0, 1.6, "s")
	_isle(212.6, 11, 2)
	_bolt(216.4, -3.6, 2)
	_bolt(220.6, -3.6, 2, 2.8, 1.4)
	coin_row(217.6, 0.9, 3)
	_wind(224.0, 238.0, -7.0, 7.0, Vector2(-120, 0), 1.3, 1.9)
	_soft(225.6, 1.8)
	_soft(230.6, 1.4)
	coin_row(226.6, 0.6, 2)
	coin_row(231.6, 0.2, 2)
	_isle(235.4, 7, 1.2)
	_grump(240.2, 1.2, 1.0)
	_wind(242.8, 248.8, -8.0, 3.5, Vector2(0, -290))
	for i in 5:
		coins.append(Vector2(245.5 * T, (0.0 - i * 1.3) * T))
	_isle(249.6, 9, -6)
	_bolt(254.4, -11.4, -6, 2.6)
	_wind(258.4, 275.0, -13.0, -0.5, Vector2(150, 0))
	_bolt(263.0, -13.4, 4, 3.0)
	_bolt(268.6, -13.4, 4, 3.0, 1.0)
	coin_arc(260.0, 271.4, -8.0, 0.4, 7)


func _chase_part() -> void:
	_isle(273, 13, -5)
	_soft(287.6, -5.0)
	_soft(292.2, -5.3, "s")
	_soft(295.8, -5.0)
	coin_row(288.4, -6.2, 2)
	coin_row(296.6, -6.2, 2)
	_isle(300.4, 7, -5)
	_grump(304.6, -5, 1.2)
	_wind(307.6, 323.0, -12.0, 0.0, Vector2(150, 0))
	coin_arc(309.6, 319.0, -7.4, 0.5, 7)
	_isle(320.6, 5, -4)
	_wind(325.8, 331.6, -12.6, -2.4, Vector2(0, -300))
	_isle(332.4, 7, -10.5)
	_soft(340.6, -10.5)
	_soft(345.2, -10.2, "s")
	_soft(348.8, -9.8)
	coin_row(341.4, -11.6, 2)
	coin_row(349.6, -10.9, 2)
	_isle(353.2, 11, -9.5)


## Prava ulica na kisi, gde se probudi. Ovde krece 9. dan.
func _street() -> void:
	ground(STREET.x - 2, STREET.y + 2)
	houses(STREET.x - 2, STREET.y + 2, ["house_b", "house_a", "house_d"])
	prop("lamp", 408, 9, 1)
	prop("lamp", 423, 9, 1)
	prop("bench", 418.5, 9, 2)


# ---------------------------------------------------------------- dogadjaji

func _physics_process(delta: float) -> void:
	super(delta)
	if player.gliding:
		_floated += delta
	_hint.queue_redraw()


## Taster iznad glave dok ne nauci da lebdi.
func _draw_hint() -> void:
	if _floated > 1.0 or player.dead or not player.control or Settings.is_phone() or _scene != "play":
		return
	var x := player.position.x / T
	if x < 51.0 or x > 66.0 or prof.state != "hide" and prof.state != "leave":
		return
	var at := player.position.round() + Vector2(0, -92)
	for b in _bubbles:
		if b._life > 0.0:
			at += Vector2(player.facing * -40, 44)
			break
	_hint.draw_set_transform(at, 0.0, Vector2(2, 2))
	Art.key(_hint, -22, -6, "HOLD" if int(time * 1.2) % 3 == 2 else "SPACE", 44)
	_hint.draw_set_transform(Vector2.ZERO)


func _story(delta: float) -> void:
	_clock += delta
	var x := player.position.x / T
	match _scene:
		"talk":
			if _clock > 3.0:
				_blow()
		"chase":
			if x > 359.0 and player.is_on_floor():
				_edge()
		"edge":
			_last_words()
		"fall":
			_fall()
		"home":
			_go_home()
		_:
			if x < 170.0:
				_first_half(x)
			else:
				_second_half(x)


func _first_half(x: float) -> void:
	if _clock > 0.7 and _once("start"):
		say(player, 84, SAY.start, 2.4)
	if _clock > 3.4 and x < 28.0 and _once("cape"):
		say(player, 84, SAY.cape, 2.4)
	if x > 27.6 and x < 40.0 and player.is_on_floor() and _once("soft"):
		say(player, 84, SAY.soft, 2.2)
	if x > 48.0 and player.is_on_floor() and _once("professor"):
		_scene = "talk"
		_clock = 0.0
		player.control = false
		player.stop()
		player.facing = 1
		prof.show_at(Vector2(56.2 * T, 5.4 * T))
		Sound.play("thunder", 0.8)
		shake(3.0, 0.4)
		say(prof, 96, SAY.professor, 2.9)
	if x > 62.2 and x < 72.0 and player.is_on_floor() and _once("float"):
		say(player, 84, SAY.float, 2.4)
	if x > 88.0 and player.gliding and player.lift != INF and _once("up"):
		say(player, 84, SAY.up, 1.4)
	for s in sheep:
		if s.counted and _once("sheep%d" % s.number):
			say(player, 84, SAY["sheep%d" % s.number], 1.8)


## Profesor dune: boje nestanu, a on ode.
func _blow() -> void:
	_scene = "play"
	prof.state = "blow"
	Sound.play("gust")
	Sound.play("slam", 0.4)
	wash.spread(0.0, prof.position)
	create_tween().tween_property(sky, "storm", 0.35, 1.2)
	_later(1.1, func() -> void:
		prof.state = "leave"
		player.control = true
		if _once("far"):
			say(player, 84, SAY.far, 2.6))


func _second_half(x: float) -> void:
	if x > CHECK - 2.0 and x < 203.0 and player.is_on_floor() and Progress.checkpoint != DayCard.day:
		checkpoint(Vector2(CHECK * T, 2 * T - 60))
		wash.spread(0.4, player.position + Vector2(0, -36))
		create_tween().tween_property(sky, "storm", 0.15, 1.0)
		if _once("check"):
			_later(0.4, func() -> void: say(player, 84, SAY.check, 2.4))
	if x > 181.0 and x < 190.0 and not has_artifact and cow.state == "tied" and player.is_on_floor() and _once("cow"):
		say(player, 84, SAY.cow, 1.8)
	if x > 212.6 and player.is_on_floor() and _once("bolt"):
		say(player, 84, SAY.bolt, 2.0)
	if x > 224.6 and _once("head"):
		say(player, 84, SAY.head, 2.0)
	if x > 250.0 and player.is_on_floor() and _once("half"):
		Sound.play("color")
		wash.spread(0.65, player.position + Vector2(0, -36))
	if x > 277.4 and player.is_on_floor() and _once("chase"):
		_start_chase()


func _start_chase() -> void:
	secret_checkpoint()
	_scene = "wait"
	player.control = false
	player.stop()
	player.facing = -1
	prof.start(view.position.x - 40.0)
	prof.speed = 60.0
	Sound.play("thunder")
	shake(4.0, 0.5)
	create_tween().tween_property(sky, "storm", 0.7, 1.0)
	say(prof, 96, SAY.chase, 1.9)
	_later(1.7, func() -> void:
		_scene = "chase"
		player.control = true
		player.facing = 1
		prof.speed = 176.0
		say(player, 84, SAY.five, 1.5))


func _got_cow() -> void:
	var at := player.position + Vector2(0, -40)
	take_artifact(at)
	hud.toast("", 0.0)
	player.control = false
	player.stop()
	var close := Reveal.new(tex("cow_big"), get_canvas_transform() * at, 38.0)
	add_child(close)
	close.closed.connect(func() -> void:
		player.control = true
		hud.toast("Secret artifact found")
		say(player, 84, SAY.got, 2.6))


# ---------------------------------------------------------------- kraj

## Poslednji oblak: on je stigao, a ona nema kud. Osim dole.
func _edge() -> void:
	_scene = "edge"
	_clock = 0.0
	prof.state = "stop"
	player.control = false
	player.auto_dir = 1.0 if player.position.x < 360.6 * T else 0.0
	Sound.play("thunder")


func _last_words() -> void:
	if player.auto_dir and player.position.x > 360.6 * T:
		player.auto_dir = 0.0
		player.facing = -1
	prof.edge = move_toward(prof.edge, player.position.x - 120.0, 4.0)
	prof.position.x = prof.edge - 84.0
	prof.position.y = lerpf(prof.position.y, player.position.y - 50.0, 0.05)
	if _clock > 0.5 and _once("nowhere"):
		say(prof, 96, SAY.nowhere, 2.0)
	if _clock > 2.7 and _once("who"):
		player.facing = -1
		say(player, 84, SAY.who, 2.2)
	if _clock > 5.0 and _once("leak"):
		prof.state = "leak"
		rain.amount = 0.7
		Sound.play("splash", 0.7)
		say(prof, 96, SAY.leak, 2.4)
	if _clock > 6.6 and _once("colors"):
		Sound.play("color")
		wash.spread(1.0, player.position + Vector2(0, -36), 1.4)
	if _clock > 7.8:
		_scene = "fall"
		_clock = 0.0
		player.facing = 1
		player.auto_dir = 1.0
		player.auto_glide = true


func _fall() -> void:
	if player.position.x > 365.4 * T and _once("rain"):
		say(player, 84, SAY.rain, 2.4)
	if _clock > 4.4 and _once("street"):
		_travel(412.0, STREET * T, 0.4, func() -> void:
			player.control = false
			player.auto_dir = 0.0
			prof.state = "hide"
			sky.street = true
			sky.storm = 0.55
			rain.amount = 1.0
			_scene = "home"
			_clock = 0.0)


func _go_home() -> void:
	if not player.is_on_floor():
		_clock = 0.0
		return
	if _once("land"):
		player.auto_dir = 0.0
		player.auto_glide = false
		Sound.play("splash", 0.4)
		fx.burst(player.position, 12, Color("9fc4ea"), 90.0, 300.0, 2, 0.5)
		say(player, 84, SAY.land, 1.8)
	if _clock > 2.2 and _once("awake"):
		player.front = true
		say(player, 84, SAY.awake, 2.4)
	if _clock > 4.4 and _once("card"):
		Sound.play("win")
		fx.burst(player.position + Vector2(0, -64), 34, Art.WARM, 140.0, 90.0, 2, 1.2)
		hud.card("Day 8 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
	if _clock > 7.6 and _once("home"):
		finish()


## U kojoj je zoni polje x (za provere).
func zone_at(x: float) -> Vector2:
	return (STREET if x > END else Vector2(0, END)) * T
