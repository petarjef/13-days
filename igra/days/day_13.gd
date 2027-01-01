extends Level
## 13. dan: poslednji ispit, pa Jovana zavrsava faks. Hodnik fakulteta (trake koje crvena olovka precrtava, dezurne kamere, petice, grafikon),
## posle njega checkpoint, usmeni ispit po izboru (buket za diplomu sa kapicom), skripte koje padaju i prave stepenice, pa sala 13 (tajni checkpoint) i robot.
## Petar joj dobacuje olovku, a stiklira ona. Na kraju Profesor prvi put dobije desetku, sve boje se vrate, a on prizna da je i ona polozila.
## Napolju svi bacaju kapice. Ko ima artefakt, kapicu nosi na glavi, a buket u ruci.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "My last exam ever.\nPass this and I graduate.",
	"student": "You again! Is it\nstill Monday?",
	"monday": "Not for long.",
	"professor": "YOUR LAST EXAM BEGINS!\nI NEED EVERY COLOUR FOR IT!",
	"again": "We only just\nput them back!",
	"pen": "He is grading\nthe floor?!",
	"proctor": "EYES ON YOUR OWN PAPER!\nNOBODY MOVES!",
	"mannequin": "So now I am\nthe mannequin.",
	"five": "A five on legs. I have had\nthat nightmare before.",
	"chart": "My semester as a chart.\nSleep is the short one.",
	"check": "Made it. Now, where\nis that hall?",
	"door": "Oral exam. Extra credit?\nI do like extra credit.",
	"clerk": "Number 13! Your last one.\nNo books. Just your own days.",
	"how": "Five questions. Stand on\nthe right answer, dear.",
	"right1": "Correct!",
	"right2": "Correct again!",
	"right3": "Three in a row.\nVery good, dear.",
	"right4": "One more.\nNo pressure.",
	"right5": "Full marks! I have something\nfor our graduate.",
	"wrong": "Hm. That was\nsomebody else's day.",
	"fell": "I was there!\nI should know this.",
	"flowers": "Flowers and a cap! Now\nI really have to pass.",
	"scripts": "HERE IS YOUR\nREADING LIST!",
	"stairs": "Finally, those scripts\nare taking me somewhere.",
	"hall": "Hall 13. The last door.\nDeep breath.",
	"boss": "NINE HUNDRED SCRIPTS!\nONE ROBOT! NO RETAKES!",
	"without": "And me without\na pencil.",
	"petar": "Jovana! You forgot\nsomething!",
	"tick": "The box! When the hand\nis stuck, jump on it!",
	"hit2": "THAT WAS A\nTRICK QUESTION!",
	"next": "Next one is on his shoulder!\nLet the hand lift you!",
	"hit1": "WHO TAUGHT\nYOU THAT?!",
	"you": "You did.",
	"last": "The last one is on top!\nClimb onto the robot!",
	"down": "PENCILS DOWN!\nPENCILS DOOOWN...",
	"robot": "MY ROBOT...\nALL MY SCRIPTS...",
	"why": "Why so many exams,\nProfessor?",
	"never": "I TOOK EVERY EXAM THERE IS.\nNOBODY EVER GAVE ME A TEN.",
	"book": "Not once? Give me\nthat book.",
	"ten": "A TEN?\nFOR ME?",
	"pass": "THEN YOU PASS TOO.\nCONGRATULATIONS, GRADUATE!",
	"out": "NO MORE EXAMS! EVERYBODY\nOUT INTO THE SUN!",
	"went": "So? How did it go?",
	"gave": "I gave him a ten.\nAnd I graduated!",
	"ours": "And there is your dog.\nAnd your penguin.",
	"all": "You all came!",
	"plans": "So. Any plans\nfor day fourteen?",
	"none": "No exams. No professors.\nNo clocks.",
	"coffee": "Coffee?",
	"biggest": "The biggest one, please.",
}
const END := 150.0
const HALL := Vector2(0, END)
const ARENA := Vector2(200.0, 220.5)
const ORAL := Vector2(300.0, 320.6)
const SPRING := Vector2(240.0, 286.0)
const ROBOT := 216.8 * T
const UPPER := 3.0              # red gornjeg sprata
const ORAL_DOOR := 107.0
const HALL_DOOR := 145.0

static var intro_seen := false

var sky: ExamWall
var pen: RedPen
var chart: BarChart
var scripts: ScriptFall
var oral: OralExam
var oral_door: Alley
var boss: RobotBoss
var petar: Petar
var prof: Figure
var clerk: Figure
var _scene := "play"
var _clock := 0.0
var _petar_at := Vector2.ZERO
var _torso: Node
var _dressed := false            # kapica na glavi i buket u ruci (samo ko ima artefakt)
var _dress := Node2D.new()
var _cap_pic: Texture2D = preload("res://assets/day13/cap.png")
var _hand_pic: Texture2D = preload("res://assets/day13/bouquet_hand.png")


func _init() -> void:
	backdrop.free()
	sky = ExamWall.new()
	backdrop = sky


func _build() -> void:
	art = "day13"
	floor_art = {"walk": [tex("ground"), tex("edge")], "grass": [load("res://assets/day04/grass.png"), load("res://assets/day04/grass_edge.png")]}
	pit_art = tex("ground")
	zone = HALL * T
	_dress.z_index = player.z_index + 1
	_dress.draw.connect(_draw_dress)
	add_child(_dress)
	wall(-1, 1)
	wall(END, 1)
	_corridor()
	_upstairs()
	_oral()
	_arena()
	_spring()
	if Progress.checkpoint == DayCard.day:
		wash.amount = 0.0
		for k: String in ["start", "student", "monday", "professor", "again", "pen", "proctor", "mannequin", "five", "chart", "check"]:
			_said[k] = true
		if Progress.secret:                         # pred robotom
			for k: String in ["door", "scripts", "stairs", "hall"]:
				_said[k] = true
			zone = ARENA * T
			player.position = Vector2(202.4 * T, 9 * T)
		else:
			player.position = Vector2(102.4 * T, 9 * T)
	else:
		player.position = Vector2(3.0 * T, 9 * T)
		_said["start"] = intro_seen
		intro_seen = true
	if has_artifact:
		oral_door.open = false
	_snap_camera()


# ---------------------------------------------------------------- hodnik

func _corridor() -> void:
	ground(-2, 24.4)
	prop("sign", 5.2, 9, 1)
	prop("speaker", 14.4, 4.6, 1)
	add_thing(Figure.new(load("res://assets/day02/student_a.png"), 48, Vector2(10.4 * T, BASE), [0, 0, 0, 1, 2, 1], 2.5))
	coin_row(16.0, 7.9, 4)
	var list: Array[Vector2] = []
	for q: Vector2 in [Vector2(26.6, 8.6), Vector2(30.6, 7.7), Vector2(34.6, 8.4), Vector2(38.6, 7.4), Vector2(42.4, 8.3)]:
		list.append(q * T)
		coins.append(q * T + Vector2(0, -44))
	pen = add_thing(RedPen.new(list, [4, 3, 2, 1, 0]))
	ground(44.6, 62.6)
	prop("speaker", 46.4, 4.6, 1)
	_proctor(52.4, 48.0, 57.0, 0.4)
	_desk(50.2)
	_desk(54.6)
	ground(65.4, 80.4)
	_proctor(67.6, 59.0, 70.2, 1.6)
	_desk(60.6)
	coin_arc(62.6, 65.4, 7.4, 20.0, 3)
	add_thing(Five.new(72.0 * T, 74.8 * T))
	add_thing(Five.new(75.8 * T, 79.2 * T))
	coin_row(74.0, 6.4, 3)
	chart = add_thing(BarChart.new([
		[82.9 * T, "WORK", [20.0, 64.0, 36.0, 84.0]],
		[86.6 * T, "STRESS", [92.0, 30.0, 110.0, 60.0]],
		[90.3 * T, "COFFEE", [58.0, 124.0, 70.0, 140.0]],
		[94.0 * T, "FUN", [120.0, 52.0, 130.0, 66.0]],
		[97.7 * T, "SLEEP", [18.0, 34.0, 12.0, 26.0]]]))
	for i in 4:
		coins.append(Vector2((84.75 + i * 3.7) * T, 3.6 * T))
	ground(100.2, 124)


func _proctor(x: float, from: float, to: float, phase: float) -> void:
	var p: Proctor = add_thing(Proctor.new(x * T, from * T, to * T, phase))
	p.seen.connect(func() -> void: shake(3.0, 0.2))


func _desk(x: float) -> void:
	prop("desk", x - 0.97, 9, 7)
	_body(Rect2(x * T - 27, BASE - 40, 54, 40))


# ---------------------------------------------------------------- skripte i gornji sprat

func _upstairs() -> void:
	_door("door_oral", ORAL_DOOR, 9.0)
	oral_door = _alley(ORAL_DOOR, 9.0, func() -> void:
		_travel(301.8, ORAL * T, 9.0, func() -> void:
			player.velocity = Vector2.ZERO
			oral.begin()))
	coin_row(109.4, 7.9, 3)
	prop("speaker", 113.0, 2.2, 1)
	var list: Array[Vector2] = []
	for q: Vector2 in [Vector2(122.5, 7.5), Vector2(119.5, 7.5), Vector2(116.5, 7.5), Vector2(122.5, 6.0), Vector2(119.5, 6.0), Vector2(122.5, 4.5)]:
		list.append(q * T)
	scripts = add_thing(ScriptFall.new(list, 111.4 * T, UPPER * T))
	ground(124, END + 2, UPPER)
	add_thing(Five.new(127.0 * T, 130.0 * T, UPPER * T))
	coin_row(127.0, UPPER - 1.1, 4)
	prop("desk", 133.0, UPPER, 7)
	_body(Rect2(134.0 * T - 27, UPPER * T - 40, 54, 40))
	add_thing(Five.new(136.2 * T, 139.6 * T, UPPER * T))
	_door("door_hall", HALL_DOOR, UPPER)
	_alley(HALL_DOOR, UPPER, func() -> void:
		_travel(202.4, ARENA * T, 9.0, func() -> void: player.velocity = Vector2.ZERO))


func _door(pic: String, x: float, row: float) -> void:
	prop(pic, x - 1.44, row, 1)


func _alley(x: float, row: float, what: Callable) -> Alley:
	var a: Alley = add_thing(Alley.new(x * T))
	a.position.y = row * T
	a.sound = "unlock"
	a.hint = Vector2(0, -92)
	a.entered.connect(what)
	return a


# ---------------------------------------------------------------- usmeni ispit

func _oral() -> void:
	wall(299, 1)
	wall(ORAL.y, 1)
	ground(299, 303.2)
	ground(315.6, 322)
	var tiles: Array[Vector2] = [Vector2(305.3 * T, BASE), Vector2(309.4 * T, BASE), Vector2(313.5 * T, BASE)]
	oral = add_thing(OralExam.new(tiles))
	oral.answered.connect(_answered)
	prop("teacher_desk", 316.4, 9, 21)
	clerk = add_thing(Figure.new(load("res://assets/day02/clerk.png"), 48, Vector2(318.5 * T, BASE - 26.0), [0], 3.0, 20))
	clerk.flip = true


func _answered(right: bool, left: int) -> void:
	if not right:
		say(clerk, 80, SAY.wrong, 1.6)
		return
	say(clerk, 80, SAY["right%d" % (OralExam.COUNT - left)], 2.0 if left else 2.4)
	if left:
		return
	_scene = "wait"                                 # sve tacno
	player.control = false
	player.stop()
	Sound.play("full_marks")
	var flowers := Sprite2D.new()
	flowers.texture = tex("bouquet")
	flowers.position = Vector2(317.2 * T, BASE - 80)
	flowers.z_index = 22
	add_child(flowers)
	fx.burst(flowers.position, 24, Color("cdb6ea"), 130.0, 120.0, 3, 0.8)
	_later(2.4, func() -> void:
		take_artifact(flowers.position)
		hud.toast("", 0.0)
		flowers.visible = false
		var close := Reveal.new(tex("bouquet_big"), get_canvas_transform() * flowers.position, 40.0)
		add_child(close)
		close.closed.connect(func() -> void:
			hud.toast("Secret artifact found")
			say(player, 84, SAY.flowers, 2.2)
			_later(2.4, func() -> void:
				_scene = "play"
				oral_door.open = false
				_travel(ORAL_DOOR, HALL * T, 9.0, func() -> void: player.velocity = Vector2.ZERO))))


## Sa usmenog se ne gine: ko pogresi, nadje se ispred vrata i moze ponovo.
func lose() -> void:
	if player.position.x < (ORAL.x - 1.0) * T:
		super()
	elif not _travelling:
		Sound.play("poof")
		_travel(ORAL_DOOR, HALL * T, 9.0, func() -> void:
			player.velocity = Vector2.ZERO
			_later(0.4, func() -> void: say(player, 84, SAY.fell, 1.8)))


# ---------------------------------------------------------------- sala 13

func _arena() -> void:
	wall(ARENA.x - 1.0, 1)
	wall(ARENA.y, 1)
	ground(ARENA.x - 1.0, ARENA.y + 1.0)
	boss = add_thing(RobotBoss.new(ROBOT, 207.2 * T))
	_torso = _body(Rect2(ROBOT - 76, BASE - 182, 220, 182))
	_petar_at = Vector2(203.4 * T, 4.9 * T)
	prop("ledge_back", 201.6, 4.9, 6)
	prop("ledge", 201.6, 4.9 + 0.5, 30)
	petar = add_thing(Petar.new(_petar_at.x - 60.0, _petar_at.y))
	petar.visible = false


func _start_boss() -> void:
	_scene = "ready"
	_clock = 0.0
	if Progress.checkpoint == DayCard.day and Progress.secret:         # vec je gubila: bez price, Petar odmah baca
		_clock = 5.4
		for k: String in ["boss", "without", "petar"]:
			_said[k] = true
	secret_checkpoint()
	player.control = false
	player.stop()
	player.facing = 1
	boss.ticked.connect(func(left: int) -> void:
		say(boss, 250, SAY["hit%d" % left], 1.8)
		if left == 1:
			_later(1.4, func() -> void: say(player, 84, SAY.you, 1.3))
		_later(1.9, _throw)
		_later(2.4, func() -> void: say(petar, 84, SAY["next" if left == 2 else "last"], 3.2)))
	boss.beaten.connect(func() -> void:
		for t in things:
			if t is ExamPage:
				t.gone = true
		_scene = "end"
		_clock = 0.0)


## Petar dobaci olovku tamo gde moze da se uzme.
func _throw() -> void:
	if player.dead or boss.hp <= 0 or boss.pencil:
		return
	petar.waving = true
	_later(0.9, func() -> void: petar.waving = false)
	Sound.play("swish", 0.7)
	boss.pencil = add_thing(Pencil.new(petar.position + Vector2(20, -50), randf_range(205.5, 211.0) * T))


func _intro() -> void:
	if _clock > 0.5 and _once("boss"):
		say(boss, 250, SAY.boss, 2.6)
	if _clock > 3.3 and _once("without"):
		say(player, 84, SAY.without, 1.8)
	if _clock > 5.0 and _once("arrives"):
		petar.visible = true
		petar.goal = _petar_at.x
		Sound.play("creak", 0.6)
	if _clock > 5.7 and _once("petar"):
		player.facing = -1 if petar.position.x < player.position.x else 1
		say(petar, 84, SAY.petar, 2.0)
	if _clock > 7.2 and _once("first"):
		_throw()
	if _clock > 7.9 and _once("fight"):
		_scene = "boss"
		player.control = true
		boss.start()
		_later(0.6, func() -> void:
			if _once("tick"):
				say(petar, 84, SAY.tick, 3.4))


# ---------------------------------------------------------------- kraj

func _ending() -> void:
	if _clock > 0.2 and _once("down"):
		player.control = false
		player.auto_dir = 0.0
		_bubble(Vector2(ROBOT, BASE - 236), SAY.down, 1.8)
	if _clock > 1.5 and _once("heap"):
		Sound.play("collapse")
		shake(9.0, 0.9)
		boss.gone = true
		_torso.queue_free()                         # da ne ostane da stoji u vazduhu
		prop("heap", 211.6, 9, 22)
		for i in 5:
			fx.burst(Vector2((212.6 + i * 1.8) * T, BASE - 40), 16, Color("f6f1e4"), 260.0, 240.0, 4, 1.2)
		prof = add_thing(Figure.new(tex("prof_sit"), 90, Vector2(214.8 * T, BASE), [0], 1.0, 23))
		prof.always = true
	if _clock > 3.0 and _once("robot"):
		say(prof, 104, SAY.robot, 2.2)
	if _clock > 4.2 and _once("closer"):
		player.auto_dir = 1.0 if player.position.x < 210.8 * T else -1.0
	if _clock > 4.2 and player.auto_dir != 0.0 and absf(player.position.x - 210.8 * T) < 8.0:
		player.auto_dir = 0.0
		player.facing = 1
	if _clock > 7.4 and _once("why"):
		player.auto_dir = 0.0
		player.facing = 1
		say(player, 84, SAY.why, 2.2)
	if _clock > 9.9 and _once("never"):
		say(prof, 104, SAY.never, 3.4)
	if _clock > 13.6 and _once("book"):
		say(player, 84, SAY.book, 2.0)
	if _clock > 15.6 and _once("writes"):
		prof.frames = [1]
		Sound.play("scribble")
		_later(0.3, func() -> void: Sound.play("scribble"))
		_scene = "wait"
		_later(0.8, func() -> void:
			var close := Reveal.new(tex("ten"), get_canvas_transform() * (prof.position + Vector2(-6, -28)), 26.0)
			close.home = get_canvas_transform() * (prof.position + Vector2(-6, -28))
			add_child(close)
			close.closed.connect(func() -> void:
				_scene = "ten"
				_clock = 0.0))


## Desetka, sve boje i izlazak.
func _ten() -> void:
	if _clock > 0.2 and _once("ten"):
		prof.frames = [2]
		say(prof, 104, SAY.ten, 1.8)
	if _clock > 1.8 and _once("colours"):
		prof.frames = [3, 2]
		Sound.play("color")
		Sound.play("cheer")
		wash.spread(1.0, prof.position + Vector2(0, -40), 1.6)
		for i in 7:
			_later(i * 0.25, func() -> void:
				for c: String in ["f2c744", "4f86d0", "d9534f", "8f6bb8", "57a663"]:
					fx.burst(Vector2(randf_range(201.0, 220.0) * T, randf_range(40.0, 170.0)), 7, Color(c), 150.0, 120.0, 3, 1.2))
	if _clock > 3.4 and _once("pass"):
		say(prof, 104, SAY["pass"], 2.8)
		Sound.play("full_marks")
		_dressed = has_artifact
		fx.burst(player.position + Vector2(0, -70), 26, Color("fbe3a0"), 130.0, 120.0, 3, 0.9)
	if _clock > 6.4 and _once("out"):
		Sound.play("school")
		say(prof, 104, SAY.out, 2.8)
	if _clock > 7.6 and _once("comes"):
		petar.position = Vector2(200.4 * T, BASE)
		petar.goal = player.position.x - 46.0
	if _clock > 9.6 and _once("went"):
		player.facing = -1
		petar.goal = INF
		petar.flip = false
		say(petar, 84, SAY.went, 1.8)
	if _clock > 11.4 and _once("gave"):
		say(player, 84, SAY.gave, 2.0)
	if _clock > 14.0 and _once("leave"):
		_scene = "wait"
		_travel(246.0, SPRING * T, 9.0, func() -> void:
			player.control = false
			petar.position = Vector2(244.6 * T, BASE)
			_scene = "walk"
			_clock = 0.0)


# ---------------------------------------------------------------- napolju

func _spring() -> void:
	ground(SPRING.x - 2.0, SPRING.y + 2.0, 9, "grass")
	var facade := prop("faculty", 237.6, 9, -4)
	facade.texture = load("res://assets/day01/faculty.png")
	facade.position.y = BASE - 279
	for q: Array in [["lilac_a", 255.0], ["lilac_b", 262.4], ["lilac_a", 269.0], ["lilac_b", 276.0], ["lilac_a", 281.6]]:
		prop(q[0], q[1], 9, -2)
	var banner := prop("banner", 263.6, 3.4, 1)
	for x: float in [264.0, 272.6]:                 # uzice do krosnji
		var s := prop("pole", x, 9, -3)
		s.region_enabled = true
		s.region_rect = Rect2(0, 1, 12, 62)
		s.position.y = banner.position.y + 8
		s.scale.y = (BASE - s.position.y) / 62.0
	# svi koje je usput srela
	_friend("day01/dog", 64, 255.6, [0, 1, 2, 1], 5.0)
	_friend("day02/student_a", 48, 257.8, [1, 2], 5.0)
	_friend("day04/pigeon", 44, 259.6, [0, 1, 0, 0], 3.0)
	_friend("day09/lady", 48, 261.6, [2, 0], 1.5)
	_friend("day06/cat", 46, 263.4, [0, 1, 2, 2], 1.0)
	_friend("day10/penguin", 56, 265.4, [2], 1.0)
	_friend("day02/student_b", 48, 275.6, [1, 2], 4.0)
	_friend("day08/cow", 38, 277.4, [0], 1.0)
	_friend("day02/clerk", 48, 279.2, [1, 2], 4.0)


## Kapica prati glavu, a buket ruku, u svakom koraku hoda.
func _draw_dress() -> void:
	if not _dressed or player.dead:
		return
	var s := player._sprite
	var top: int = [4, 4, 3, 4, 3, 4, 5, 4, 4, 4, 3, 3][s.frame]           # gde u tom kadru pocinje kosa
	var side := 0 if player.front else -1 if s.flip_h else 1
	var at := player.position.round() + Vector2(side, top - 71)
	_dress.draw_texture(_cap_pic, at + Vector2(-15, -7))
	_dress.draw_texture(_hand_pic, player.position.round() + Vector2(-9 + (side * 11 if side else 12), -43))


## Kapice polete uvis i padnu nazad.
func _throw_caps() -> void:
	for i in 11:
		var c := Sprite2D.new()
		c.texture = _cap_pic
		c.z_index = 25
		c.position = Vector2((254.6 + i * 2.5) * T, BASE - 62)
		c.visible = false
		add_child(c)
		var high := randf_range(92.0, 150.0)
		var t := create_tween()
		t.tween_interval(randf() * 0.35)
		t.tween_callback(c.show)
		t.tween_property(c, "position:y", c.position.y - high, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(c, "rotation_degrees", [-90.0, 90.0, 180.0][i % 3], 0.55)
		t.tween_property(c, "position:y", BASE - 6.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(c, "rotation_degrees", [-180.0, 180.0, 360.0][i % 3], 0.8)


func _friend(pic: String, w: int, x: float, list: Array, fps: float) -> void:
	add_thing(Figure.new(load("res://assets/%s.png" % pic), w, Vector2(x * T, BASE), list, fps, 20))


func _walk() -> void:
	if _clock > 0.5 and _once("walks"):
		player.auto_dir = 0.55
	if player.auto_dir > 0.0:
		petar.goal = player.position.x - 42.0
		if int(_clock / 0.3) != int((_clock - get_physics_process_delta_time()) / 0.3):        # latice
			fx.burst(Vector2(view.position.x + randf() * view.size.x, 90.0 + randf() * 60.0), 2, Color("cdb6ea"), 40.0, 50.0, 3, 2.2)
	if player.position.x > 250.4 * T and _once("ours"):
		Sound.play("bark")
		say(petar, 84, SAY.ours, 2.6)
	if player.position.x > 258.6 * T and _once("all"):
		Sound.play("cheer")
		say(player, 84, SAY.all, 2.0)
		_throw_caps()
	if player.position.x > 270.4 * T and _once("stops"):
		player.auto_dir = 0.0
		player.stop()
		_clock = 100.0
	if _clock > 101.0 and _once("plans"):
		player.facing = -1
		petar.goal = INF
		petar.flip = false
		say(petar, 84, SAY.plans, 2.4)
	if _clock > 103.8 and _once("none"):
		say(player, 84, SAY.none, 2.6)
	if _clock > 106.8 and _once("coffee"):
		say(petar, 84, SAY.coffee, 1.5)
	if _clock > 108.8 and _once("biggest"):
		player.front = true
		petar.front = true
		say(player, 84, SAY.biggest, 2.6)
		Sound.play("together")
		for i in 9:
			_later(i * 0.2, func() -> void: fx.burst(player.position + Vector2(randf_range(-150, 110), -130.0 - randf() * 60.0), 7, [Color("cdb6ea"), Color("b79ad8"), Color("fbe3a0")][randi() % 3], 90.0, 60.0, 3, 2.0))
	if _clock > 111.8 and _once("done"):
		Sound.play("win")
		var all := Progress.artifacts.duplicate()
		if has_artifact and 13 not in all:
			all.append(13)
		hud.card("Day 13 complete", "All 13 artifacts! Open the chest." if all.size() >= Progress.DAYS else "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
	if _clock > 116.0 and _once("home"):
		finish()


# ---------------------------------------------------------------- dogadjaji

func _story(delta: float) -> void:
	_clock += delta
	_dress.queue_redraw()
	sky.outside = zone.x == SPRING.x * T
	var x := player.position.x / T
	match _scene:
		"ready":
			_intro()
		"end":
			_ending()
		"ten":
			_ten()
		"walk":
			_walk()
		"boss", "wait":
			pass
		_:
			if player.is_on_floor() and not _travelling and player.control:
				_way(x)


func _way(x: float) -> void:
	if _clock > 0.6 and x < 7.0 and _once("start"):
		say(player, 84, SAY.start, 2.4)
	if x > 8.4 and x < 13.0 and _once("student"):
		var s := _bubble(Vector2(10.4 * T, BASE - 84), SAY.student, 2.0)
		_later(2.0, func() -> void:
			if is_instance_valid(s) and not player.dead and _once("monday"):
				say(player, 84, SAY.monday, 1.4))
	if x > 15.0 and x < 24.4 and _once("professor"):
		_bubble(Vector2(15.0 * T, 3.0 * T), SAY.professor, 2.6)
		Sound.play("gust")
		wash.spread(0.0, Vector2(15.0 * T, 4.0 * T), 1.4)
		_later(2.7, func() -> void:
			if not player.dead and _once("again"):
				say(player, 84, SAY.again, 1.8))
	if x > 21.6 and x < 44.0 and _said.has("again") and _once("pen"):
		say(player, 84, SAY.pen, 1.8)
	if x > 44.8 and x < 58.0 and _once("proctor"):
		_bubble(Vector2(47.0 * T, 3.0 * T), SAY.proctor, 2.4)
		_later(2.5, func() -> void:
			if not player.dead and _once("mannequin"):
				say(player, 84, SAY.mannequin, 2.0))
	if x > 69.6 and x < 80.0 and _once("five"):
		say(player, 84, SAY.five, 2.4)
	if x > 79.2 and x < 100.0 and _once("chart"):
		say(player, 84, SAY.chart, 2.6)
	if x > 100.6 and x < 111.0 and Progress.checkpoint != DayCard.day:
		checkpoint(player.position + Vector2(0, -60))
		_later(1.7, func() -> void:
			if _once("check"):
				say(player, 84, SAY.check, 1.8))
	if x > 105.4 and x < 109.0 and not has_artifact and _said.has("check") and _once("door"):
		say(player, 84, SAY.door, 2.4)
	if x > 111.5 and x < 124.0 and _once("scripts"):
		_bubble(Vector2(113.6 * T, 1.6 * T), SAY.scripts, 1.8)
		_later(3.4, func() -> void:
			if not player.dead and player.position.y > 4.0 * T and _once("stairs"):
				say(player, 84, SAY.stairs, 2.4))
	if x > 141.6 and x < END and _once("hall"):
		say(player, 84, SAY.hall, 1.8)
	if x > ORAL.x and _once("clerk"):
		say(clerk, 80, SAY.clerk, 2.8)
		_later(2.9, func() -> void:
			if player.position.x > ORAL.x * T and oral.active and _once("how"):
				say(clerk, 80, SAY.how, 2.8))
	if x > ARENA.x and x < ARENA.y and _scene == "play":
		_start_boss()


## Oblacic koji ostaje na svom mestu, recimo iz zvucnika.
func _bubble(at: Vector2, text: String, seconds: float) -> Node2D:
	var n := Node2D.new()
	n.position = at
	add_child(n)
	say(n, 6, text, seconds)
	_later(seconds + 1.0, n.queue_free)
	return n


## U kojoj je zoni polje x (za provere).
func zone_at(x: float) -> Vector2:
	for z: Vector2 in [ARENA, SPRING, ORAL]:
		if x > z.x - 1.0 and x < z.y + 1.0:
			return z * T
	return HALL * T
