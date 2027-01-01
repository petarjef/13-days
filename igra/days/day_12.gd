extends Level
## 12. dan: galerija. Profesor je poslednje boje zakljucao u slike, a Jovana uskace u njih.
## Redom: sala (masine, oklopi, laseri), SKICA koju gumica brise za njom (checkpoint), viseca umetnost preko rupe,
## AKVAREL u kome nosi samo mrlja iste boje, DAMA koja moli za pomoc (po izboru) i Profesorov portret (pred njim je tajni checkpoint).
## Ko ispadne iz slike, samo se vrati u salu ispred nje. Tajni artefakt je prsten: daje ga Dama kad joj se slika sastavi.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "So this is where\nhe keeps the colours.",
	"exhibits": "Wait. That one is me.\nThey are all me.",
	"frame": "There is a draught\ncoming out of this one.",
	"fell": "I fell out\nof the picture.",
	"sketch": "I am in a drawing.\nAnd somebody is drawing the way.",
	"eraser": "And somebody\nis erasing it!",
	"one": "That is one.",
	"hang": "Modern art.\nHolds one person.",
	"water": "Still wet.\nPlease do not run, paint.",
	"red": "Only red holds red.\nSo I need to be red.",
	"green": "Yellow and blue...\nthat makes green.",
	"purple": "Purple now. Red and blue,\nand not one drop of yellow.",
	"two": "That is two.",
	"psst": "Psst. You,\nin the nice shoes.",
	"help": "Would you help a lady?\nMy picture is falling apart.",
	"photo": "Everyone just\ntakes a photo.",
	"oil": "Four pieces of me fell off.\nThe ground cracks. Be quick.",
	"all": "That is all of me.\nNow put me back together.",
	"back": "There I am.\nThank you, dear.",
	"gift": "Take this. It has waited\nfor the right hand.",
	"fits": "It fits.",
	"lady": "Five hundred years, and\nyou are the first who stopped.",
	"admire": "ADMIRE ME! THE FINEST\nWORK IN THE COLLECTION!",
	"nice": "The frame is nice.",
	"hint": "He leans out, I land\non top of the frame.",
	"hit2": "THAT FRAME\nWAS AN ORIGINAL!",
	"hit1": "YOU WILL NEVER\nHANG ME!",
	"stuck": "I AM STUCK!\nI AM A STILL LIFE!",
	"exam": "SEE YOU AT THE EXAM!\nEIGHT SHARP!",
	"slip": "'Day 13. The exam.\nBring your own pencil.'",
	"pencil": "I do not even\nhave a pencil.",
}
const END := 138.0
const HALL := Vector2(0, END)
const ARENA := Vector2(112.0, 134.0)
## Slike: soba u koju se ulazi, gde se u njoj stoji na pocetku i gde visi ram u sali.
const ROOMS := {
	"sketch": [Vector2(198, 276), 201.5, 36.6],
	"water": [Vector2(288, 394), 290.8, 81.0],
	"oil": [Vector2(400, 440), 420.0, 95.5],
}

static var intro_seen := false

var sky: GalleryWall
var frames: Dictionary[String, Figure] = {}
var doors: Dictionary[String, Alley] = {}
var gates: Array[Bars] = []
var solved: Dictionary[String, bool] = {}
var path: PencilPath
var coat: WetPaint
var boss: FrameBoss
var easel: Alley
var puzzle: PortraitPuzzle
var slip: Figure
var pieces := 0
var _scene := "play"
var _clock := 0.0


func _init() -> void:
	backdrop.free()
	sky = GalleryWall.new()
	backdrop = sky


func _build() -> void:
	art = "day12"
	floor_art = {"walk": [tex("ground"), tex("edge")], "ink": [tex("ink_ground"), tex("ink_edge")],
		"wash": [tex("wash_ground"), tex("wash_edge")], "oil": [tex("oil_ground"), tex("oil_edge")]}
	pit_art = tex("ground")
	zone = HALL * T
	wash.amount = 0.0
	wall(-1, 1)
	_hall()
	_gap()
	_lady()
	_arena()
	_sketch()
	_water()
	_oil()
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # pred Profesorovim portretom
		player.position = Vector2((ARENA.x + 0.6 if far else 43.4) * T, 9 * T)
		_mark("sketch", true)
		for k: String in ["start", "exhibits", "frame", "sketch", "eraser", "one"]:
			_said[k] = true
		if far:
			_mark("water", true)
			for k: String in ["hang", "water", "red", "green", "purple", "two", "psst", "help", "photo"]:
				_said[k] = true
	else:
		player.position = Vector2(3.0 * T, 9 * T)
		_said["start"] = intro_seen
		intro_seen = true
	if has_artifact:
		_mark("oil", true)
	_snap_camera()


# ---------------------------------------------------------------- sala

func _hall() -> void:
	ground(-2, 49)
	prop("sign", 6.0, 8.2, 1)
	_exhibit(0, 10.2)
	_exhibit(1, 14.4)
	_exhibit(2, 18.6)
	_exhibit(3, 26.0)
	_exhibit(4, 32.2)
	add_thing(Polisher.new(10.6 * T, 17.4 * T))
	coin_row(13.0, 7.9, 4)
	add_thing(Armour.new(22.4 * T))
	add_thing(Laser.new(27.2 * T, 0.0))
	add_thing(Laser.new(30.2 * T, 1.3))
	coin_row(28.0, 7.9, 3, 0.7)
	_frame("sketch", "frame_a", 112)
	gates.append(add_thing(Bars.new(40.6 * T)))
	_exhibit(5, 45.4)


func _exhibit(i: int, x: float) -> void:
	add_thing(Figure.new(tex("exhibits"), 92, Vector2(x * T, 208), [i], 1.0, 1))


func _frame(key: String, pic: String, w: int) -> void:
	var x: float = ROOMS[key][2] * T
	frames[key] = add_thing(Figure.new(tex(pic), w, Vector2(x, 238), [0], 1.0, 1))
	var door: Alley = add_thing(Alley.new(x))
	door.sound = "enter"
	door.hint = Vector2(0, -92)
	door.entered.connect(func() -> void: _enter(key))
	doors[key] = door


func _gap() -> void:
	add_thing(HangingArt.new(52.8 * T, 7.9 * T, 40.0, 0.0))
	add_thing(HangingArt.new(57.4 * T, 7.0 * T, 44.0, 1.6))
	add_thing(HangingArt.new(62.0 * T, 7.9 * T, 40.0, 3.0))
	coin_row(52.0, 6.2, 2)
	coin_row(57.0, 5.3, 2)
	coin_row(61.6, 6.2, 2)
	ground(65.2, END + 2)
	_exhibit(6, 68.6)
	add_thing(Polisher.new(66.4 * T, 71.4 * T))
	add_thing(Armour.new(73.6 * T))
	add_thing(Laser.new(77.0 * T, 0.6, 30.0))
	coin_row(69.0, 7.9, 3)
	_frame("water", "frame_b", 112)
	gates.append(add_thing(Bars.new(85.4 * T)))


func _lady() -> void:
	_exhibit(7, 88.8)
	prop("bench", 91.4, 9, 2)
	_frame("oil", "frame_c", 112)
	frames.oil.frames = [1]
	prop("stand", 92.9, 9, 2)
	prop("stand", 98.1, 9, 2)
	_exhibit(8, 101.0)
	_exhibit(9, 104.6)
	_exhibit(10, 108.2)
	coin_row(101.0, 7.9, 4)


func _arena() -> void:
	var spots: Array[Vector2] = [Vector2(116.6 * T, 5.9 * T), Vector2(123.0 * T, 4.4 * T), Vector2(129.4 * T, 5.9 * T)]
	boss = add_thing(FrameBoss.new(spots, 115.4 * T, 130.6 * T))
	for x: float in [119.8, 126.2]:
		prop("plinth", x, 9, 12)
		_body(Rect2(x * T - 18, BASE - 45, 36, 45))


# ---------------------------------------------------------------- slike iznutra

func _sketch() -> void:
	wall(197, 1)
	ground(197, 206, 9, "ink")
	var list: Array[Vector3] = []
	for q: Vector3 in [Vector3(207.8, 212, 9), Vector3(213.6, 217, 8), Vector3(218.6, 222, 6.8), Vector3(223.6, 228.4, 7.8), Vector3(230, 233, 6.4), Vector3(234.7, 238, 5.1),
			Vector3(239.6, 244.4, 6.7), Vector3(246, 249, 8), Vector3(250.6, 255.4, 6.8), Vector3(257, 260, 5.6), Vector3(261.6, 264.4, 7.4)]:
		list.append(q * T)
	path = add_thing(PencilPath.new(list))
	ground(266, 278, 9, "ink")
	wall(276, 1)
	_orb("sketch", 271.0)
	for i in [1, 2, 4, 5, 7, 9]:
		coin_row((list[i].x + list[i].y) / 2 / T - 0.5, list[i].z / T - 1.2, 2)


func _doodles() -> void:
	for f in path.foes:
		if is_instance_valid(f):
			f.gone = true
	path.foes.clear()
	for i: int in [3, 6, 8]:
		var q := path.spans[i]
		var d: Doodle = add_thing(Doodle.new(q.x + 50.0, q.y - 18.0, q.z))
		d.visible = false
		path.add_foe(d)


func _orb(key: String, x: float) -> void:
	var o: Orb = add_thing(Orb.new(x * T))
	o.taken.connect(func() -> void: _leave(key, true))


func _blots(c: int, list: Array) -> void:
	for q: Vector2 in list:
		add_thing(Blot.new(q.x * T, q.y * T, c, coat))
		coins.append(Vector2(q.x * T, q.y * T - 50))


func _water() -> void:
	coat = add_thing(WetPaint.new())
	wall(287, 1)
	ground(287, 298, 9, "wash")
	add_thing(PaintPuddle.new(295.2 * T, 0, coat))
	_blots(0, [Vector2(300.8, 8.2), Vector2(305.2, 7.1), Vector2(309.6, 6.3)])
	ground(312.4, 321, 9, "wash")
	add_thing(PaintPuddle.new(314.7 * T, 3, coat, 66.0))   # cista voda ispira ono sto je donela
	add_thing(PaintPuddle.new(318.8 * T, 2, coat))
	_blots(2, [Vector2(323.8, 8.1), Vector2(328.4, 7.0), Vector2(333.0, 7.9)])
	add_thing(WaterDrip.new(326.1 * T, 96.0, coat))
	ground(335.8, 347, 9, "wash")
	add_thing(PaintPuddle.new(338.1 * T, 3, coat, 66.0))
	add_thing(PaintPuddle.new(341.8 * T, 1, coat))
	add_thing(PaintPuddle.new(344.8 * T, 2, coat))
	_blots(4, [Vector2(349.8, 8.1), Vector2(354.4, 6.9), Vector2(359.0, 7.9)])
	add_thing(WaterDrip.new(352.1 * T, 92.0, coat, 0.8))
	ground(361.8, 376, 9, "wash")
	add_thing(PaintPuddle.new(364.1 * T, 3, coat, 66.0))
	add_thing(PaintPuddle.new(367.6 * T, 0, coat))
	add_thing(PaintPuddle.new(370.6 * T, 1, coat))
	add_thing(PaintPuddle.new(373.6 * T, 2, coat))
	_blots(5, [Vector2(378.6, 8.1), Vector2(383.2, 7.0)])
	add_thing(WaterDrip.new(380.9 * T, 92.0, coat, 1.2))
	ground(386, 396, 9, "wash")
	wall(394, 1)
	_orb("water", 390.5)


func _oil() -> void:
	wall(399, 1)
	wall(440, 1)
	ground(415.6, 424.4, 9, "oil")
	prop("easel", 420.0, 9, 2)
	easel = add_thing(Alley.new(420.0 * T))
	easel.open = false
	easel.sound = "flip"
	easel.hint = Vector2(0, -92)
	easel.entered.connect(_puzzle)
	for s: float in [-1.0, 1.0]:                    # dve iste staze, levo i desno od stafelaja
		for i in 5:
			_flake(420.0 + s * (5.0 + i), 9.0)
		ground(minf(420.0 + s * 9.6, 420.0 + s * 12.4), maxf(420.0 + s * 9.6, 420.0 + s * 12.4), 9, "oil")
		for i in 4:
			_flake(420.0 + s * (14.2 + i), 7.5)
		for i in 3:
			_flake(420.0 + s * (13.0 - i), 5.5)
		plat(420.0 + s * 8.2 - 1.3, 4.1, "gilt")
		_piece(420.0 + s * 11.0, 9.0, 0 if s < 0.0 else 2)
		_piece(420.0 + s * 8.2, 4.1, 1 if s < 0.0 else 3)


func _flake(x: float, row: float) -> void:
	add_thing(FlakeFloor.new(x * T, row * T))


func _piece(x: float, row: float, kind: int) -> void:
	var p: PicturePiece = add_thing(PicturePiece.new(x * T, row * T, kind))
	p.taken.connect(func() -> void:
		pieces += 1
		hud.toast("Pieces: %d of 4" % pieces, 1.4)
		if pieces == 4:
			easel.open = true
			_later(0.9, func() -> void:
				if _room() == "oil":
					say(easel, 152, SAY.all, 2.8)))


# ---------------------------------------------------------------- ulazak i izlazak iz slike

func _room() -> String:
	for k: String in ROOMS:
		var z: Vector2 = ROOMS[k][0]
		if player.position.x > (z.x - 1.0) * T and player.position.x < (z.y + 1.0) * T:
			return k
	return "hall"


## U sali je ispod poda mrak, na skici prazan papir, u akvarelu voda, a u ulju golo platno.
func _draw_pits() -> void:
	var r := Rect2(view.position.x, BASE + 8.0, view.size.x, 200.0)
	match sky.room:
		"hall":
			super()
		"water":
			_pits.draw_rect(Rect2(r.position + Vector2(0, 14), r.size), Color("8fc0e0"))
			for i in int(view.size.x / 16.0) + 2:
				var x := floorf(view.position.x / 16.0) * 16.0 + i * 16.0
				var y := roundf(sin(x * 0.05 + time * 2.0) * 2.0)
				_pits.draw_rect(Rect2(x, BASE + 20.0 + y, 16, 3), Color("cfe8f4"))
				_pits.draw_rect(Rect2(x + 5.0, BASE + 40.0 + y * 2.0, 9, 2), Color("aed4ea"))
		"oil":
			_pits.draw_rect(r, Color("d9cdb2"))
			for i in int(view.size.x / 8.0) + 2:
				_pits.draw_rect(Rect2(floorf(view.position.x / 8.0) * 8.0 + i * 8.0, r.position.y, 1, r.size.y), Color("c6b898"))
			_pits.draw_rect(Rect2(r.position, Vector2(r.size.x, 3)), Color("8c7c5c"))


## Koliko je boja u sali.
func _colours() -> float:
	return 0.65 if solved.has("water") else 0.35 if solved.has("sketch") else 0.0


func _enter(key: String) -> void:
	var r: Array = ROOMS[key]
	_travel(r[1], r[0] * T, 9.0, func() -> void:
		wash.amount = 1.0
		player.velocity = Vector2.ZERO
		if key == "sketch":
			path.reset()
			_doodles())


func _leave(key: String, done: bool) -> void:
	if _travelling:
		return
	if done:
		Sound.play("color")
		solved[key] = true
	else:
		Sound.play("poof")
	_travel(ROOMS[key][2], HALL * T, 9.0, func() -> void:
		player.velocity = Vector2.ZERO
		coat.colour = -1
		if done:
			wash.amount = 0.0 if key == "sketch" else 0.35 if key == "water" else _colours()
			_later(0.5, func() -> void: _mark(key))
		else:
			wash.amount = _colours()
			_later(0.4, func() -> void: say(player, 84, SAY.fell, 1.8)))


## Slika je resena: ram se oboji, resetka se digne i deo boja se vrati u grad.
func _mark(key: String, now := false) -> void:
	solved[key] = true
	doors[key].open = false
	frames[key].frames = [2] if key == "oil" else [1]
	if key != "oil":
		gates[0 if key == "sketch" else 1].open(now)
	if now:
		wash.amount = _colours()
		return
	match key:
		"sketch":
			wash.spread(0.35, frames[key].position + Vector2(0, -50))
			checkpoint(player.position + Vector2(0, -60))
			_later(0.6, func() -> void: say(player, 84, SAY.one, 1.6))
		"water":
			wash.spread(0.65, frames[key].position + Vector2(0, -50))
			_later(0.6, func() -> void: say(player, 84, SAY.two, 1.6))
		"oil":
			_later(0.4, func() -> void: say(frames.oil, 118, SAY.lady, 3.2))


## U slici se ne gubi zivot: samo ispadne iz rama.
func lose() -> void:
	var r := _room()
	if r == "hall":
		super()
	elif not _travelling:
		_leave(r, false)


# ---------------------------------------------------------------- Damina slika

func _puzzle() -> void:
	if puzzle or solved.has("oil"):
		return
	_scene = "wait"
	player.control = false
	player.stop()
	puzzle = PortraitPuzzle.new()
	add_child(puzzle)
	puzzle.solved.connect(_restored)


func _restored() -> void:
	puzzle = null
	easel.open = false
	var face := Sprite2D.new()                      # gotov portret na stafelaju
	face.texture = tex("portrait")
	face.scale = Vector2(0.62, 0.72)
	face.position = Vector2(420.0 * T, BASE - 150 + 69)
	face.z_index = 3
	_art.add_child(face)
	fx.burst(face.position, 24, Art.WARM, 130.0, 120.0, 3, 0.8)
	say(easel, 152, SAY.back, 2.2)
	_later(2.4, func() -> void: say(easel, 152, SAY.gift, 2.4))
	_later(4.8, func() -> void:
		var at := player.position + Vector2(10, -44)
		take_artifact(at)
		hud.toast("", 0.0)
		var close := Reveal.new(tex("ring_big"), get_canvas_transform() * at, 24.0)
		add_child(close)
		close.closed.connect(func() -> void:
			hud.toast("Secret artifact found")
			say(player, 84, SAY.fits, 1.8)
			_later(2.0, func() -> void:
				_scene = "play"
				_leave("oil", true))))


# ---------------------------------------------------------------- dogadjaji

func _story(delta: float) -> void:
	_clock += delta
	sky.room = _room()
	var x := player.position.x / T
	var floor_now := player.is_on_floor()
	match _scene:
		"ready":
			if _clock > 0.5 and _once("admire"):
				say(boss, BASE - boss.spots[1].y + 4, SAY.admire, 2.4)
			if _clock > 3.0 and _once("nice"):
				say(player, 84, SAY.nice, 1.5)
			if _clock > 4.5:
				_scene = "boss"
				player.control = true
				boss.start()
				if _once("hint"):
					say(player, 84, SAY.hint, 2.6)
		"end":
			_ending()
		"boss", "wait":
			pass
		_:
			if floor_now and not _travelling and player.control:
				_way(x)


func _way(x: float) -> void:
	if _clock > 0.6 and x < 9.0 and _once("start"):
		say(player, 84, SAY.start, 2.4)
	if x > 13.6 and x < 30.0 and _once("exhibits"):
		say(player, 84, SAY.exhibits, 2.4)
	if x > 34.6 and x < 40.0 and _once("frame"):
		say(player, 84, SAY.frame, 2.4)
	if x > 46.4 and x < 50.0 and _once("hang"):
		say(player, 84, SAY.hang, 2.2)
	# skica i akvarel
	if x > 200.0 and x < 206.0 and _once("sketch"):
		say(player, 84, SAY.sketch, 2.6)
	if x > 213.0 and x < 262.0 and path.rubber > path.spans[0].x and _once("eraser"):
		say(player, 84, SAY.eraser, 1.8)
	if x > 290.0 and x < 298.0 and _once("water"):
		say(player, 84, SAY.water, 1.9)
		_later(2.1, func() -> void:
			if _room() == "water" and _once("red"):
				say(player, 84, SAY.red, 2.6))
	if x > 338.0 and x < 347.0 and _once("green"):
		say(player, 84, SAY.green, 2.4)
	if x > 364.0 and x < 376.0 and _once("purple"):
		say(player, 84, SAY.purple, 2.8)
	# Dama
	if not solved.has("oil"):
		if x > 90.6 and x < 100.0 and _once("psst"):
			frames.oil.frames = [0]
			say(frames.oil, 118, SAY.psst, 1.8)
		if x > 93.6 and x < 99.0 and _clock > 0.5 and _once("help"):
			_later(0.9, func() -> void: say(frames.oil, 118, SAY.help, 3.0))
		if x > 101.0 and x < 110.0 and _said.has("help") and _once("photo"):
			frames.oil.frames = [1]
			say(frames.oil, 118, SAY.photo, 2.2)
	if x > 400.0 and _once("oil"):
		say(easel, 152, SAY.oil, 3.2)
	# Profesorov portret
	if x > 107.6 and x < 112.0:
		secret_checkpoint()
	if x > ARENA.x + 1.6 and x < ARENA.y and _once("boss"):
		_boss()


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
	boss.hit.connect(func(left: int) -> void: say(boss, 190, SAY["hit%d" % left], 1.5))
	boss.beaten.connect(func() -> void:
		for t in things:
			if t is PaintBlob:
				t.gone = true
		_scene = "end"
		_clock = 0.0)


# ---------------------------------------------------------------- kraj

func _ending() -> void:
	if _clock > 0.9 and _once("still"):
		player.control = false
		player.auto_dir = 0.0
		_bubble_boss(SAY.stuck, 1.9)
	if _clock > 1.4 and _once("colours"):
		Sound.play("color")
		wash.spread(1.0, boss.mouth(), 1.5)
	if _clock > 2.9 and _once("exam"):
		_bubble_boss(SAY.exam, 2.2)
		zone = HALL * T
	if _clock > 5.4 and _once("falls"):                # cedulja koju je ispustio
		slip = add_thing(Figure.new(tex("slip"), 50, player.position + Vector2(44, -300), [0], 1.0, 30))
		slip.always = true
	if slip and _clock < 8.0:
		var low := player.position + Vector2(44 + sin(_clock * 4.0) * 16.0 * clampf(7.8 - _clock, 0.0, 1.0), -30)
		slip.position = Vector2(low.x, move_toward(slip.position.y, low.y, 150.0 * get_physics_process_delta_time()))
	if _clock > 7.7 and _once("slip"):
		player.facing = 1
		Sound.play("flip")
		say(player, 84, SAY.slip, 2.8)
	if _clock > 10.7 and _once("pencil"):
		player.front = true
		say(player, 84, SAY.pencil, 2.4)
	if _clock > 13.2 and _once("done"):
		Sound.play("win")
		fx.burst(player.position + Vector2(0, -64), 34, Art.WARM, 140.0, 90.0, 2, 1.2)
		hud.card("Day 12 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
	if _clock > 16.4 and _once("home"):
		finish()


func _bubble_boss(text: String, seconds: float) -> void:
	var at := Node2D.new()                          # oblacic ostaje gde je bio, a on odskakuce
	at.position = boss.mouth()
	add_child(at)
	say(at, 6, text, seconds)
	_later(seconds + 1.0, at.queue_free)


## U kojoj je zoni polje x (za provere).
func zone_at(x: float) -> Vector2:
	for k: String in ROOMS:
		var z: Vector2 = ROOMS[k][0]
		if x > z.x - 1.0 and x < z.y + 1.0:
			return z * T
	return (ARENA if _said.get("boss", false) and x > ARENA.x else HALL) * T
