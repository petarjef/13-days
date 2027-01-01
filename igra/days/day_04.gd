extends Level
## 4. dan: park. Profesor je dresirao golubove da kradu novcice, a ona samo danas moze da skoci jos jednom iz vazduha.
## Redom: livada, poplavljeno igraliste, krosnje, jezerce sa lokvanjima (checkpoint kod kolica sa kiflama), pa camac kojim vesla Petar.
## Tajni artefakt su braon mokasine: donosi ih mali gladni golub ako dobije kiflu iz gnezda lopova. Ko ga zgazi, ne dobije nista.

## Sve sto se u ovom danu kaze. Slobodno menjaj, \n je novi red.
const SAY := {
	"start": "Fresh air, finally.\nI feel so light!",
	"twice": "So light that I could\njump again in the air.",
	"professor": "DO NOT FEED THE PIGEONS!\nThey work for me now.",
	"robbed": "Hey! My coins!\nCome back here!",
	"back": "Thank you.\nThose are mine.",
	"goose": "Nice goose. Good goose...",
	"swings": "Who floods a playground?",
	"tree": "Up we go.",
	"wall": "I can see the whole park!",
	"check": "Smells like fresh rolls.",
	"hungry": "You are not stealing?\nYou must be hungry.",
	"nest": "Their secret nest! They\nwill not miss one roll.",
	"roll_lost": "The roll! They took it\nback to the nest.",
	"hurt": "Oh no. Sorry, little one!",
	"feed": "Here. All yours.",
	"gift": "For me?",
	"shoes": "They fit perfectly!",
	"ride": "Need a ride?",
	"petar": "Petar! Just in time.",
	"guard": "I will row.\nYou guard the coins!",
	"bridge": "Low bridge!\nJump over it!",
	"wait": "Take your time.\nI will wait.",
	"flock": "All my coins!",
	"shoo": "Hey! Leave her alone!",
	"saved": "Look at them run!",
	"thanks": "Thank you, Petar.",
	"anytime": "Any time.",
	"mall": "Next stop: the mall!",
}
const END := 398.0
const CHECK := 177.0
const STUMP := 187.0
const NEST := Vector2(206.2, -3.4)              # gde je kifla
const PIER := 268.0
const FAR_PIER := 366.0
const BRIDGES: Array[float] = [308.0, 342.0]
const BRIDGE_Y := 218.0
const LOOT := 3

static var intro_seen := false

var lake := Lake.new()
var little: Little
var boat: Boat
var petar: Petar
var flock: Flock
var roll: Sprite2D
var board: Node2D
var box_art: Sprite2D
var carrying := false
var double_jumps := 0
var _scene := "play"
var _clock := 0.0
var _safe := 0.0                                # posle kradje je kratko niko ne dira
var _taken := 0                                 # sta je jato uzelo
var _hint := Node2D.new()


func _build() -> void:
	art = "day04"
	floor_art = {"grass": [tex("grass"), tex("grass_edge")]}
	backdrop.mid = tex("treeline")
	add_child(lake)
	_pits.visible = false
	zone = Vector2(0, END) * T
	player.air_jumps = 1
	player.jumped_again.connect(func() -> void:
		double_jumps += 1
		Sound.play("jump2", 0.7)
		for i in 5:                                 # ispod stopala se razleti lisce
			fx.burst(player.position, 1, [Color("b4cf7c"), Color("f3c87c"), Color("e7a56a")][i % 3], 70.0, 150.0, 3, 0.45))
	wall(-1, 1, -40)
	wall(END, 1, -40)
	houses(0, 14, ["grove_a", "grove_b"])
	_groves(14, 270)
	_groves(FAR_PIER + 1, END)
	_meadow()
	_playground()
	_treetops()
	_pond()
	_shore()
	_lake()
	if Progress.checkpoint == DayCard.day:
		var far := Progress.secret                  # tajni: na molu, pred voznju kroz jato
		player.position = Vector2((PIER - 3.6 if far else CHECK + 3.0) * T, BASE)
		wash.amount = 0.65 if far else 0.35
		for k: String in ["professor", "twice", "goose", "swings", "tree", "wall", "check"]:
			_said[k] = true
	else:
		player.position = Vector2(4.6 * T, BASE)
		wash.amount = 1.0
		_said["start"] = intro_seen
		intro_seen = true


# ---------------------------------------------------------------- slaganje

func _groves(x0: float, x1: float) -> void:
	var names: Array[String] = ["grove_a", "grove_c", "grove_b", "grove_d"]
	var i := int(x0)
	var x := x0
	while x < x1:
		prop(names[i % 4], x, 9.44, -8)
		x += 7.0
		i += 1


func _pigeon(x: float, y: float) -> Pigeon:
	var p: Pigeon = add_thing(Pigeon.new(x, y))
	p.robbed.connect(_robbed)
	p.dropped.connect(_dropped)
	return p


func _birds(row: float, spots: Array[float]) -> void:
	for x in spots:
		_pigeon(x * T, row * T)


func _hover(x: float, row: float, wide := 1.2) -> void:
	_pigeon(x * T, row * T).hover((x - wide) * T, (x + wide) * T)


func _goose(from: float, to: float, y := BASE) -> void:
	add_thing(Goose.new((from + to) / 2 * T, from * T, to * T, y))


## Grana ili krosnja na koju se skace odozdo. inset je koliko lisca visi sa strane.
func _perch(pic: String, x: float, row: float, inset := 5.0) -> void:
	var t := tex(pic)
	prop(pic, x, row, 6).position.y = row * T - 6
	_body(Rect2(x * T + inset, row * T, t.get_width() - inset * 2, 8), true)


## Deblo od reda row do zemlje. Sredina je na polju x.
func _trunk(x: float, row: float, pic := "trunk_thin", z := -3) -> void:
	var t := tex(pic)
	var y := row * T
	while y < BASE:
		var s := prop(pic, x - t.get_width() / 2.0 / T, 9, z)
		s.position.y = y
		if y + 64 > BASE:
			s.region_enabled = true
			s.region_rect = Rect2(0, 0, t.get_width(), BASE - y)
		y += 64


## Krosnja sa svojim deblom.
func _top(pic: String, x: float, row: float) -> void:
	_trunk(x + tex(pic).get_width() / 2.0 / T, row + 1.0)
	_perch(pic, x, row, 9.0)


func _block(pic: String, x: float, row := 9.0) -> void:
	var s := prop(pic, x, row, 6)
	var t := s.texture
	_body(Rect2(x * T, row * T - t.get_height() + 1, t.get_width(), t.get_height()))


## Dva Space tastera ispred zive ograde, jedan pa drugi.
func _draw_hint() -> void:
	if double_jumps > 0 or Settings.is_phone():
		return
	var k := fmod(time, 1.6)
	for i in 2:
		var down := 1.0 if (k > 0.25 + i * 0.4 and k < 0.5 + i * 0.4) else 0.0
		_hint.draw_set_transform(Vector2(-81 + i * 84, -30 + down * 2), 0.0, Vector2(2, 2))
		Art.key(_hint, 0, 0, "SPACE", 38)
	_hint.draw_set_transform(Vector2.ZERO)


func _meadow() -> void:
	ground(0, 22, 9, "grass")
	prop("gate", 0.9, 9, 1)
	var sign_art := Node2D.new()
	sign_art.position = Vector2(0.9 * T + 90, BASE - 124)
	sign_art.z_index = 2
	sign_art.draw.connect(func() -> void:
		sign_art.draw_rect(Rect2(-37, -5, 74, 17), Art.INK)
		sign_art.draw_rect(Rect2(-36, -4, 72, 15), Color("3e5a52"))
		sign_art.draw_rect(Rect2(-36, -4, 72, 1), Color("6f9484"))
		Art.text(sign_art, 0, 0, "CITY PARK", Art.PAPER, true, 1))
	add_child(sign_art)
	prop("lamp", 8.4, 9, 1)
	coin_row(9.0, 7.9, 3)
	_block("hedge", 14.0)
	_hint.position = Vector2(10.8 * T, BASE - 126)
	_hint.z_index = 64
	_hint.draw.connect(_draw_hint)
	add_child(_hint)
	coin_arc(12.6, 17.4, 4.4, 1.7, 5)
	coin_arc(21.4, 28.2, 7.2, 2.6, 6)               # potok: jednim skokom se ne stize
	prop("reeds", 20.9, 9.1, 1)
	ground(27.6, 52, 9, "grass")
	prop("bench", 29.2, 9, 1)
	prop("board", 33.0, 9, 1)
	board = Node2D.new()
	board.position = Vector2(33.0 * T + 56, BASE - 90)
	add_child(board)
	coin_row(38.6, 8, 5)
	_birds(9, [42.0, 44.4, 46.2])
	_block("hedge_low", 49.0)
	ground(52, 59, 6.6, "grass")
	coin_row(53.6, 5.6, 4)
	_birds(6.6, [57.0])
	ground(59, 74, 9, "grass")
	prop("lamp", 61.0, 9, 1)
	_goose(63.5, 72.6)
	coin_row(66.2, 5.2, 4)
	_hover(77.0, 7.6)
	coin_arc(73.4, 80.8, 5.6, 1.8, 6)
	ground(80.2, 90, 9, "grass")
	prop("bench", 82.0, 9, 1)
	_birds(9, [85.4, 87.6])
	coin_row(82.4, 6.0, 4)


## Igraliste pod vodom: tri ljuljaske, svaka u svom ritmu.
func _playground() -> void:
	for i in 3:
		add_thing(Swing.new((94.6 + i * 6.9) * T, 122, [0.0, 2.2, 4.2][i]))
		coin_row(93.6 + i * 6.9, 6.2, 3)
	prop("reeds", 88.6, 9.1, 1)
	ground(112.4, 192, 9, "grass")
	prop("reeds", 112.2, 9.1, 1)
	_goose(115.4, 123.6)
	coin_row(117.5, 5.2, 4)


## Velika lipa, pa krosnje. Dole je trava: ko padne, vrati se do lipe. Preko starog zida se ide samo gore.
func _treetops() -> void:
	prop("crown", 127.4, 0.6, -4)
	prop("crown", 126.4, -3.4, -5, true)
	_trunk(132.6, -4.0, "trunk", -6)
	for c: Vector2 in [Vector2(141, -3.0), Vector2(150.5, -1.6), Vector2(160.4, -3.4)]:    # krosnje iza onih po kojima trci
		prop("crown", c.x, c.y, -7, int(c.x) % 2 == 0).modulate = Color(0.93, 0.97, 1.0)
		_trunk(c.x + 5.1, c.y - 2.0, "trunk_thin", -8)
	_perch("branch", 127.4, 4.5)
	_perch("branch", 134.6, 0.4)
	_perch("branch", 127.6, -3.7)
	for c: Vector2 in [Vector2(128.2, 3.2), Vector2(135.4, -0.9), Vector2(128.4, -5.0)]:
		coin_row(c.x, c.y, 3, 0.8)
	_hover(131.6, -5.0, 1.0)
	_top("top_a", 134.4, -7.0)
	_top("top_b", 144.4, -6.2)
	_top("top_c", 153.8, -7.4)
	_top("top_d", 161.6, -6.0)
	coin_arc(140.0, 144.8, -8.4, 1.4, 4)
	coin_arc(149.0, 154.2, -8.0, 1.6, 4)
	coin_arc(157.6, 162.0, -8.6, 1.4, 4)
	_birds(-6.2, [147.6])
	add_thing(Squirrel.new(156.8 * T, -7.4 * T))
	_birds(-6.0, [165.4])
	coin_row(142, 8, 4, 1.4)
	_block("old_wall", 169.0)
	for i in 4:
		coins.append(Vector2(171.9 * T, (-2.0 + i * 2.4) * T))


func _pond() -> void:
	prop("rolls", CHECK - 1.6, 9, 1)
	var shop := Node2D.new()
	shop.position = Vector2((CHECK - 1.6) * T + 70, BASE - 47)
	shop.z_index = 2
	shop.draw.connect(func() -> void: Art.text(shop, 0, 4, "FRESH ROLLS", Color("a2424a"), true, 1))
	add_child(shop)
	prop("lamp", 183.0, 9, 1)
	prop("stump", STUMP - 29.0 / T, 9, 3)
	little = add_thing(Little.new(Vector2(STUMP * T, BASE - 31)))
	little.box_at = Vector2((STUMP - 2.6) * T, BASE)
	little.hurt_him.connect(func() -> void: say(player, 84, SAY.hurt, 2.6))
	little.brought.connect(_box_is_here)
	box_art = prop("shoebox", STUMP - 2.6 - 22.0 / T, 9, 29)
	box_art.visible = false
	prop("reeds", 190.4, 9.1, 1)
	for x: float in [193.0, 197.8, 202.4, 213.4, 218.0, 222.6]:
		add_thing(Lily.new(x * T))
		coins.append(Vector2((x + 1.25) * T, 7.4 * T))
	# ostrvce sa gnezdom lopova na vrhu
	ground(206.4, 211.6, 9, "grass")
	_trunk(208.6, -2.6)
	_perch("branch", 206.8, 4.6)
	_perch("branch", 212.4, 0.6)
	coin_row(207.6, 3.4, 3, 0.8)
	coin_row(213.2, -0.6, 3, 0.8)
	_perch("top_a", 204.4, NEST.y, 9.0)
	prop("nest", NEST.x - 1.75, NEST.y + 0.2, 7)
	roll = prop("roll", 0, 9, 29)
	roll.centered = true
	roll.position = _nest()
	roll.visible = not has_artifact
	_birds(NEST.y, [208.6, 209.6])
	_hover(216.8, 6.6)
	_hover(221.6, 6.2)
	if has_artifact:
		little.state = "happy"


func _nest() -> Vector2:
	return Vector2(NEST.x, NEST.y) * T + Vector2(0, -30)


func _shore() -> void:
	ground(226.6, 247, 9, "grass")
	prop("reeds", 226.2, 9.1, 1)
	_goose(230.4, 238.4)
	coin_row(232.6, 5.2, 4)
	_trunk(244.4, 4.6)
	_perch("branch", 242.8, 5.4)
	add_thing(Squirrel.new(244.4 * T, 5.4 * T))
	_hover(250.0, 7.2)
	coin_arc(246.6, 253.4, 5.6, 1.8, 6)
	ground(253, 262, 7.4, "grass")
	prop("bench", 254.2, 7.4, 1)
	_birds(7.4, [257.6, 259.2, 260.8])
	coin_row(255, 5.0, 5)
	ground(262, PIER, 9, "grass")
	prop("lamp", 263.4, 9, 1)
	_pier(PIER)


func _pier(x: float) -> void:
	prop("pier", x, 9, 2).position.y = BASE
	_body(Rect2(x * T, BASE, 192, 12), true)


func _lake() -> void:
	boat = add_thing(Boat.new(PIER * T + 192 + Boat.HALF + 6))
	boat.goal = FAR_PIER * T - Boat.HALF - 6
	for x in BRIDGES:
		prop("bridge", x, 9, 24).position.y = BRIDGE_Y - 29
		_body(Rect2(x * T + 2, BRIDGE_Y, 220, 25))
		coin_row(x + 1.6, 5.6, 5, 0.9)
	_goose(BRIDGES[1] + 3.0, BRIDGES[1] + 6.2, BRIDGE_Y)
	for x: float in [299.0, 330.0, 336.0]:
		add_thing(Swan.new(x * T))
	_pier(FAR_PIER)
	ground(FAR_PIER + 6, END, 9, "grass")
	prop("reeds", FAR_PIER + 5.6, 9.1, 1)
	prop("lamp", FAR_PIER + 9, 9, 1)
	prop("gate", END - 12.4, 9, 1)


# ---------------------------------------------------------------- golubovi i novcici

func _robbed(who: Pigeon) -> void:
	if _safe > 0.0:
		return
	_safe = 1.0
	Sound.play("steal")
	shake(1.5, 0.12)
	if carrying:
		who.has_roll = true
		carrying = false
		roll.visible = false
		if _once("roll_lost"):
			say(player, 84, SAY.roll_lost, 2.8)
		_later(4.0, func() -> void:                 # ako je niko ne stigne, kifla je opet u gnezdu
			if not carrying and not roll.visible and little.state == "sit" and not has_artifact:
				roll.position = _nest()
				roll.visible = true)
		return
	who.loot = mini(LOOT, coin_count)
	coin_count -= who.loot
	if who.loot > 0:
		fx.burst(player.position + Vector2(0, -34), 8, Color("f8dd8b"), 90.0, 200.0, 2, 0.5)
		if _once("robbed"):
			say(player, 84, SAY.robbed, 2.4)


func _dropped(who: Pigeon) -> void:
	if who.has_roll:
		_take_roll()
		return
	coin_count += who.loot
	Sound.play("coin")
	fx.burst(who.position, 10, Color("f8dd8b"), 90.0, 120.0, 2, 0.5)
	if _once("back"):
		say(player, 84, SAY.back, 2.0)


func _take_roll() -> void:
	carrying = true
	roll.visible = true
	Sound.play("checkpoint")
	fx.burst(roll.position, 12, Art.WARM, 80.0, 90.0, 2, 0.7)


# ---------------------------------------------------------------- dogadjaji

func _physics_process(delta: float) -> void:
	super(delta)
	lake.tick(delta, view)


func _story(delta: float) -> void:
	_clock += delta
	_safe = maxf(_safe - delta, 0.0)
	if player.position.x < 30 * T:
		_hint.queue_redraw()
	var x := player.position.x / T
	if not player.dead and not over and player.position.y > BASE + 34.0:
		Sound.play("splash")
		fx.burst(player.position, 26, Color("cfe9ef"), 170.0, 320.0, 3, 0.7)
		lose()
		return
	match _scene:
		"flock":
			_flock_scene()
		"home":
			_go_home()
		_:
			if x < CHECK - 2.0:
				_before_checkpoint(x)
			elif x < PIER - 4.0:
				_around_the_pond(x)
			else:
				_on_the_lake(x)
	if carrying:                                    # kifla ide uz nju
		var to := player.position + Vector2(-player.facing * 16.0, -34 + roundf(sin(time * 5.0) * 2.0))
		roll.position = roll.position.lerp(to, 1.0 - exp(-14.0 * delta))


func _before_checkpoint(x: float) -> void:
	if _clock > 0.7 and _once("start"):
		say(player, 84, SAY.start, 2.6)
	if x > 10.6 and x < 14.0 and _once("twice"):
		say(player, 84, SAY.twice, 3.6)
	if x > 32.0 and _once("professor"):
		wash.spread(0.0, board.position)
		Sound.play("coo")
		shake(2.0, 0.3)
		say(board, 6, SAY.professor, 3.6)
	if x > 60.4 and x < 70.0 and _once("goose"):
		say(player, 84, SAY.goose, 2.0)
	if x > 88.4 and x < 100.0 and _once("swings"):
		say(player, 84, SAY.swings, 2.2)
	if x > 125.6 and x < 130.0 and _once("tree"):
		say(player, 84, SAY.tree, 1.8)
	if x > 144.6 and player.position.y < -5 * T and _once("wall"):
		say(player, 84, SAY.wall, 2.2)


func _around_the_pond(x: float) -> void:
	if x > CHECK and x < CHECK + 6.0 and player.is_on_floor() and Progress.checkpoint != DayCard.day:
		checkpoint(Vector2((CHECK + 0.6) * T, BASE - 60))
		wash.spread(0.35, Vector2((CHECK + 0.6) * T, BASE - 60))
		if _once("check"):
			_later(0.5, func() -> void: say(player, 84, SAY.check, 2.2))
	if little.state == "sit" and not has_artifact:
		if x > STUMP - 4.2 and x < STUMP + 3.0 and player.is_on_floor() and not carrying and _once("hungry"):
			say(player, 84, SAY.hungry, 3.2)
		if not carrying and roll.visible and player.rect().grow(4).has_point(roll.position):
			_take_roll()
			if _once("nest"):
				say(player, 84, SAY.nest, 2.8)
		if carrying and absf(player.position.x - little.position.x) < 58.0 and player.is_on_floor() and player.position.y > BASE - 4.0:
			carrying = false
			roll.visible = false
			say(player, 84, SAY.feed, 1.8)
			little.feed()
	if box_art.visible and absf(player.position.x - box_art.position.x - 22) < 26.0 and player.position.y > BASE - 40.0:
		_open_box()
	if x > 228.0 and _once("half"):
		Sound.play("color")
		wash.spread(0.65, player.position + Vector2(0, -36))


func _box_is_here() -> void:
	box_art.visible = true
	Sound.play("land")
	fx.dust(little.box_at, 8)
	if absf(player.position.x - little.box_at.x) > 40.0:
		say(player, 84, SAY.gift, 2.0)


## Kutija se otvori i mokasine se vide izbliza.
func _open_box() -> void:
	box_art.visible = false
	take_artifact(little.box_at + Vector2(0, -20))
	hud.toast("", 0.0)
	player.control = false
	player.stop()
	var close := Reveal.new(tex("shoes_big"), get_canvas_transform() * (little.box_at + Vector2(0, -16)), 44.0)
	add_child(close)
	close.closed.connect(func() -> void:
		player.control = true
		hud.toast("Secret artifact found")
		say(player, 84, SAY.shoes, 2.4))


# ---------------------------------------------------------------- jezero

func _on_the_lake(x: float) -> void:
	if x > PIER - 3.0 and x < PIER + 5.0 and _once("ride"):
		secret_checkpoint()
		say(boat.anchor, 84, SAY.ride, 1.9)
		_later(2.0, func() -> void:
			if not boat.on:
				say(player, 84, SAY.petar, 2.0))
	if not boat.on and boat.aboard(player):
		boat.on = true
		Sound.play("paddle")
		_later(0.6, func() -> void: say(boat.anchor, 84, SAY.guard, 2.6))
	if not boat.on:
		return
	var b := boat.position.x / T
	# jata dolaze jedno po jedno, uvek sa strane na koju ona gleda
	for w: Array in [["w1", 284.0, 2], ["w2", 293.0, 2], ["w3", 319.0, 3], ["w4", 328.0, 2]]:
		if b > w[1] and _once(w[0]):
			_wave(w[2])
	var under := false
	for i in BRIDGES.size():
		var from := BRIDGES[i] * T
		var seat := boat.position.x + Boat.SEAT
		under = under or seat > from - 60.0 and seat < from + 250.0
		if boat.position.x + Boat.HALF > from - 190.0 and _once("bridge%d" % i):
			say(boat.anchor, 84, SAY.bridge, 2.4)
	boat.ducking = under
	if boat.lost_her and _once("wait"):
		say(boat.anchor, 84, SAY.wait, 2.2)
	if b > 354.0 and boat.aboard(player) and _once("flock"):
		_scene = "flock"
		_clock = 0.0
		boat.slow = 0.3
		player.control = false
		player.stop()
		for t in things:
			if t is Pigeon:
				t.scare()
		flock = add_thing(Flock.new(player.position))
		Sound.play("flock")
	if x > FAR_PIER + 1.0 and boat.petar and boat.arrived() and player.is_on_floor():
		boat.petar = false
		petar = add_thing(Petar.new(boat.position.x + Boat.HALF, BASE))
	if petar:
		if player.position.x > petar.position.x + 74.0:
			petar.goal = player.position.x - 52.0
	if x > END - 15.0 and player.is_on_floor():
		_say_goodbye()


func _wave(count: int) -> void:
	Sound.play("flap", 0.7)
	for i in count:
		var side := 1.0 if i % 2 == 0 else -1.0
		var at := Vector2(view.get_center().x + side * (view.size.x / 2 + 30 + i * 46), 96 + i * 26)
		_pigeon(at.x, at.y).attack(Vector2(-side * 130, 20))


## Celo jato joj uzme sve. Petar lupi veslom po vodi, golubovi se razbeze, a novcici padnu nazad.
func _flock_scene() -> void:
	if _clock > 1.1 and _clock < 2.4 and int(_clock * 20.0) != int((_clock - get_physics_process_delta_time()) * 20.0):
		var n := mini(ceili(maxi(coin_count, 1) / 6.0), coin_count)
		coin_count -= n
		_taken += n
		if n > 0:
			Sound.play("coin", 0.25)
	if _clock > 1.3 and _once("all"):
		say(player, 84, SAY.flock, 1.4)
	if _clock > 2.5 and _once("shoo"):
		_taken += coin_count
		coin_count = 0
		say(boat.anchor, 84, SAY.shoo, 1.8)
	if _clock > 3.3 and _once("slap"):
		Sound.play("splash")
		Sound.play("slam", 0.8)
		shake(5.0, 0.4)
		for s: float in [-1.0, 1.0]:
			fx.burst(boat.position + Vector2(s * 125.0, 0), 40, Color("cfe9ef"), 330.0, 420.0, 3, 1.1)
		flock.scatter()
		Sound.play("flock")
	if _clock > 4.0 and _once("colors"):
		wash.spread(1.0, player.position + Vector2(0, -40))
		Sound.play("win")
	if _clock > 3.6 and _taken > 0:                 # novcici padaju nazad u camac
		var n := ceili(_taken / 9.0)
		_taken -= n
		coin_count += n
		Sound.play("coin", 0.4)
		fx.burst(player.position + Vector2(randf_range(-50, 50), -120), 3, Color("f8dd8b"), 40.0, 420.0, 3, 0.8)
	if _clock > 5.0 and _taken <= 0:
		_scene = "play"
		boat.slow = 1.0
		player.control = true
		say(player, 84, SAY.saved, 2.0)


func _say_goodbye() -> void:
	_scene = "home"
	_clock = 0.0
	player.control = false
	player.stop()
	player.facing = -1
	if not petar:
		petar = add_thing(Petar.new(player.position.x - 200.0))
	petar.goal = player.position.x - 56.0
	say(player, 84, SAY.thanks, 1.9)


func _go_home() -> void:
	if _clock > 2.0 and _once("anytime"):
		petar.waving = true
		say(petar, 88, SAY.anytime, 1.6)
	if _clock > 3.7 and _once("mall"):
		player.front = true
		petar.waving = false
		petar.front = true
		say(player, 84, SAY.mall, 2.0)
	if _clock > 5.2 and _once("card"):
		Sound.play("win")
		fx.burst(player.position + Vector2(-26, -64), 34, Art.WARM, 140.0, 90.0, 2, 1.2)
		hud.card("Day 4 complete", "Secret artifact found!" if has_artifact else "The secret artifact is still out there.")
	if _clock > 8.4 and _once("home"):
		finish()


## U kojoj je zoni polje x (za provere). Ceo park je jedna.
func zone_at(_x: float) -> Vector2:
	return Vector2(0, END) * T
