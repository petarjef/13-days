class_name Level
extends Node2D
## Osnova za svaki dan: kamera, podloga, protivnici, novcici, checkpoint, artefakt, pauza i kraj.
## Dan nasledi ovo, u _build() slozi svet, a u _story() vodi dogadjaje. Mere su u poljima od 32 px.

const T := 32
const BASE := 288.0             # visina ulice
const BOTTOM := 360.0           # donja ivica slike
const GROUND := preload("res://assets/day01/ground.png")
const EDGE := preload("res://assets/day01/edge.png")
const COIN := preload("res://assets/day01/coin.png")
const NEAR := 460.0             # sve sto je dalje od kamere miruje
const PIECE := 16               # podloga se crta u komadima od ovoliko polja, pa se crta samo ono sto se vidi

var player := Jovana.new()
var cam := Camera2D.new()
var backdrop := Backdrop.new()
var wash := Wash.new()
var dark := Dark.new()
var fx := Fx.new()
var hud: Hud
## Granice kamere (x od, x do). Menja se kad se udje u drugu ulicu ili kod bosa.
var zone := Vector2(0, 6400)
var view := Rect2(0, 0, 640, 360)
var things: Array[Thing] = []
var floors: Array[Dictionary] = []      # x0, x1, y, kind
var coins: Array[Vector2] = []
var coin_count := 0
var has_artifact := false
var time := 0.0
var over := false
## Folder sa slikama tog dana. Sta tamo nema, uzima se iz day01.
var art := "day01"
## Slika poda po vrsti (ground/edge raspored) i slika onoga sto se vidi u rupama.
var floor_art: Dictionary[String, Array] = {}
var pit_art: Texture2D = GROUND
var slab_art: Texture2D

var _bubbles: Array[Bubble] = []
var _art := Node2D.new()
var _pits := Node2D.new()
var _coin_art := Node2D.new()
var _shake := 0.0
var _shake_px := 0.0
var _cam := Vector2.ZERO
var _look := 0.0
var _pause: PauseLayer
var _said: Dictionary[String, bool] = {}
var _travelling := false        # prelaz kroz vrata je u toku: niko ne moze da je povredi


func _ready() -> void:
	Settings.use_world_view(true)
	tree_exiting.connect(func() -> void: Settings.use_world_view(false))
	cam.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	_pits.draw.connect(_draw_pits)
	_pits.z_index = -6
	_coin_art.z_index = 24
	_coin_art.draw.connect(_draw_coins)
	hud = Hud.new(self)
	_pause = PauseLayer.new()
	for n: Node in [backdrop, _pits, _art, wash, dark, fx, _coin_art, player, cam, hud, _pause]:
		add_child(n)
	cam.make_current()
	player.jumped.connect(func() -> void:
		Sound.play("jump", 0.8)
		fx.dust(player.position, 4))
	player.landed.connect(func(speed: float) -> void:
		if speed > 260.0:
			Sound.play("land", 0.7)
			fx.dust(player.position))
	has_artifact = Progress.found == DayCard.day
	_build()
	_snap_camera()
	_tick_view(0.0)


## Dan ovde slaze svet.
func _build() -> void:
	pass


## Dan ovde vodi dogadjaje, jednom po koraku.
func _story(_delta: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	time += delta
	player.wind = 0.0
	player.lift = INF
	for t in things:
		if t.always or absf(t.position.x - view.get_center().x) < NEAR + t.reach:
			t.tick(delta)
	player.tick(delta)
	if not player.dead:
		for t in things:
			if not t.gone and not _travelling and (t.always or absf(t.position.x - player.position.x) < 320.0 + t.reach):
				t.touch(player)
				if player.dead:
					break
		_pick_coins()
		if player.position.y > BOTTOM + 40.0:
			lose()
	things = things.filter(func(t: Thing) -> bool:
		if t.gone:
			t.queue_free()
		return not t.gone)
	_story(delta)
	fx.tick(delta)
	_tick_view(delta)


# ---------------------------------------------------------------- kamera

func _snap_camera() -> void:
	_cam = _camera_target()


func _camera_target() -> Vector2:
	var s := get_viewport_rect().size
	var x := player.position.x + _look - s.x / 2
	x = clampf(x, zone.x, zone.y - s.x) if zone.y - zone.x >= s.x else (zone.x + zone.y - s.x) / 2
	return Vector2(x, minf(BOTTOM - s.y, player.position.y - 56.0 - s.y * 0.42))


func _tick_view(delta: float) -> void:
	_look = move_toward(_look, player.facing * 46.0 if player.control else 0.0, 70.0 * delta)
	var to := _camera_target()
	_cam.x = lerpf(_cam.x, to.x, 1.0 - exp(-9.0 * delta))
	# uspravno se kamera pomera tek kad stoji, da slika ne skakuce sa svakim skokom
	var hurry := player.is_on_floor() or player.lift != INF or player.position.y - 90.0 < _cam.y or to.y > _cam.y
	if hurry:
		var pull := 5.0 if player.velocity.y > -1000.0 else 15.0      # kad je para baci, kamera zuri za njom
		_cam.y = lerpf(_cam.y, to.y, 1.0 - exp(-pull * delta))
	_shake = maxf(_shake - delta, 0.0)
	var off := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake_px if _shake > 0.0 else Vector2.ZERO
	cam.position = (_cam + off).round()
	view = Rect2(cam.position, get_viewport_rect().size)
	backdrop.tick(delta, view)
	wash.tick(view)
	dark.tick(view, player.position + Vector2(0, -36))
	for i in range(_bubbles.size() - 1, -1, -1):
		if not _bubbles[i].tick(delta, view):
			_bubbles[i].queue_free()
			_bubbles.remove_at(i)
	_pits.queue_redraw()
	_coin_art.queue_redraw()


func shake(px: float, seconds: float) -> void:
	_shake_px = px
	_shake = seconds


# ---------------------------------------------------------------- dogadjaji

func say(who: Node2D, up: float, text: String, seconds := 2.6) -> Bubble:
	for old in _bubbles:            # uvek prica samo jedan, da se oblacici ne preklapaju
		old._life = 0.0
	var b := Bubble.new(who, up, text, seconds)
	add_child(b)
	_bubbles.append(b)
	return b


## Da li se ovo desava prvi put.
func _once(key: String) -> bool:
	if _said.get(key, false):
		return false
	_said[key] = true
	return true


func _later(seconds: float, what: Callable) -> void:
	get_tree().create_timer(seconds, false).timeout.connect(func() -> void:
		if is_inside_tree() and not over:
			what.call())


## Prelaz kroz vrata: zatamni, premesti je i promeni granice kamere. also se izvrsi dok je mrak.
func _travel(to: float, new_zone: Vector2, row := 9.0, also := Callable()) -> void:
	player.control = false
	player.auto_dir = 0.0
	_travelling = true
	while Wipe.busy:                                # prethodni prelaz se jos otvara: sacekaj ga, inace bi ovaj propao
		await get_tree().process_frame
	Wipe.through(func() -> void:
		_travelling = false
		player.position = Vector2(to * T, row * T)
		player.stop()
		player.facing = 1
		player.control = true
		zone = new_zone
		for b in _bubbles:                          # sto je receno u prethodnoj sobi, ostaje tamo
			b.queue_free()
		_bubbles.clear()
		if also.is_valid():
			also.call()
		_snap_camera())


func add_thing(t: Thing) -> Thing:
	t.level = self
	things.append(t)
	add_child(t)
	return t


## Jovana je izgubila zivot: kratka animacija, pa game over.
func lose() -> void:
	if over:
		return
	over = true
	Sound.play("hurt")
	player.die()
	shake(3.0, 0.2)
	await get_tree().create_timer(1.0).timeout
	GameOver.lose()


func checkpoint(at: Vector2) -> void:
	if Progress.checkpoint == DayCard.day:
		return
	Progress.reach_checkpoint(DayCard.day)
	Sound.play("checkpoint")
	fx.burst(at, 18, Art.WARM, 90.0, 120.0, 2, 0.8)
	hud.toast("Checkpoint")


## Checkpoint za koji igrac ne zna: nema zvuka, iskri ni natpisa. Vidi se tek kad izgubi.
## Svaki dan ga upise cim bos progovori ili krene bezanje, a _build() je onda stavi na korak od tog mesta.
func secret_checkpoint(at_boss := false) -> void:
	if not (Progress.checkpoint == DayCard.day and Progress.secret and (Progress.at_boss or not at_boss)):
		Progress.reach_checkpoint(DayCard.day, true, at_boss)


func take_artifact(at: Vector2) -> void:
	if has_artifact:
		return
	has_artifact = true
	Progress.take_artifact(DayCard.day)
	Sound.play("artifact")
	fx.burst(at, 26, Art.WARM, 110.0, 90.0, 2, 1.0)
	hud.toast("Secret artifact found")


## Kraj dana. Meni posle sam pokaze novi blok i lampion.
func finish() -> void:
	if over:
		return
	over = true
	Progress.finish_day(DayCard.day, has_artifact)
	Wipe.to_scene("res://screens/main.tscn")


# ---------------------------------------------------------------- slaganje sveta

func _body(r: Rect2, one_way := false) -> StaticBody2D:
	var b := StaticBody2D.new()
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = r.size
	c.shape = s
	c.one_way_collision = one_way
	b.position = r.get_center()
	b.add_child(c)
	add_child(b)
	return b


## Ulica od polja x0 do x1. row je visina gornje ivice (9 = obicna ulica, manje je vise). kind: walk ili road.
func ground(x0: float, x1: float, row := 9.0, kind := "walk") -> void:
	var y := row * T
	_floor({"x0": x0 * T, "x1": x1 * T, "y": y, "kind": kind})
	_body(Rect2(x0 * T, y, (x1 - x0) * T, BOTTOM + 200 - y))


## Medjusprat od polja x0 do x1, debeo 20 px. Slika je slab.png tog dana.
func slab(x0: float, x1: float, row: float) -> void:
	slab_art = tex("slab")
	_floor({"x0": x0 * T, "x1": x1 * T, "y": row * T, "kind": "slab"})
	_body(Rect2(x0 * T, row * T, (x1 - x0) * T, 20))


## Upise pod i napravi komade slike. Jedna slika za ceo nivo bi se u svakom frejmu cela slala grafickoj.
func _floor(f: Dictionary) -> void:
	floors.append(f)
	for from in range(int(f.x0), int(f.x1), PIECE * T):
		var p := Node2D.new()
		p.draw.connect(_draw_floor.bind(p, f, from, mini(from + PIECE * T, int(f.x1))))
		_art.add_child(p)


## Nevidljiv zid.
func wall(x: float, w := 1.0, from_row := -20.0, to_row := 12.0) -> StaticBody2D:
	return _body(Rect2(x * T, from_row * T, w * T, (to_row - from_row) * T))


## Daska ili platforma na koju se skace odozdo.
func plat(x: float, row: float, pic := "plank") -> void:
	var t := tex(pic)
	var s := prop(pic, x, row, 6)
	s.position.y = row * T - 1
	_body(Rect2(x * T + 1, row * T, t.get_width() - 2, 8), true)


## Cvrsta kutija od jednog polja, red u kom stoji (8 = na ulici).
func box(x: float, row := 8.0, pic := "crate") -> void:
	var s := prop(pic, x, row, 6)
	s.position.y = row * T
	_body(Rect2(x * T, row * T, T, T))


func tex(pic: String) -> Texture2D:
	var own := "res://assets/%s/%s.png" % [art, pic]
	return load(own if ResourceLoader.exists(own) else "res://assets/day01/%s.png" % pic)


## Slika koja stoji na redu row (donjom ivicom), bez dodira.
func prop(pic: String, x: float, row := 9.0, z := 2, flip := false) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex(pic)
	s.centered = false
	s.flip_h = flip
	s.z_index = z
	s.position = Vector2(x * T, row * T - s.texture.get_height() + 1)
	add_child(s)
	return s


## Metalni stub od reda row do ulice.
func post(x: float, row: float, z := 1) -> void:
	var s := prop("pole", x, 9, z)
	s.region_enabled = true
	s.region_rect = Rect2(0, 1, 12, 62)
	s.position.y = row * T
	s.scale.y = (BASE - row * T) / 62.0


## Niz kuca u pozadini ulice, od polja x0 dok ne predje x1.
func houses(x0: float, x1: float, names: Array[String]) -> void:
	var x := x0 * T
	var i := 0
	while x < x1 * T:
		var s := prop(names[i % names.size()], x / T, 9, -8)
		x += s.texture.get_width()
		i += 1


func coin_row(x: float, row: float, count: int, step := 1.0) -> void:
	for i in count:
		coins.append(Vector2((x + i * step) * T, row * T))


## Luk od novcica koji pokazuje skok.
func coin_arc(x0: float, x1: float, row: float, height: float, count := 5) -> void:
	for i in count:
		var k := i / float(count - 1)
		coins.append(Vector2(lerpf(x0, x1, k) * T, (row - height * 4.0 * k * (1.0 - k)) * T))


## Visina poda ispod tacke (x, y), za protivnike. INF ako je rupa.
func floor_y(x: float, y: float) -> float:
	var best := INF
	for f in floors:
		if x >= f.x0 and x < f.x1 and f.y >= y - 14.0:
			best = minf(best, f.y)
	return best


# ---------------------------------------------------------------- novcici i crtanje

func _pick_coins() -> void:
	var r := player.rect().grow_individual(7, 6, 7, 2)
	for i in range(coins.size() - 1, -1, -1):
		if r.has_point(coins[i]):
			fx.burst(coins[i], 5, Color("f8dd8b"), 50.0, 60.0, 1, 0.35)
			coins.remove_at(i)
			coin_count += 1
			Sound.play("coin", 0.7)


func _draw_coins() -> void:
	for c in coins:
		if absf(c.x - view.get_center().x) < view.size.x / 2 + 20:
			var f := int(time * 8.0 + c.x * 0.02) % 4
			_coin_art.draw_texture_rect_region(COIN, Rect2(roundf(c.x) - 7, roundf(c.y) - 7 + roundf(sin(time * 3.0 + c.x * 0.03)), 14, 14), Rect2(f * 14, 0, 14, 14))


## Ispod ulice je svuda zemlja, pa se rupe vide kao rupe.
func _draw_pits() -> void:
	var from := floorf(view.position.x / T) * T
	var to := view.end.x + T
	for x in range(int(from), int(to), T):
		for y in range(int(BASE + 2), int(BOTTOM + 40), T):
			_pits.draw_texture_rect_region(pit_art, Rect2(x, y, T, T), Rect2(160, 0, 32, 32), Color(0.62, 0.6, 0.7))
	_pits.draw_rect(Rect2(from, BASE + 2, to - from, 5), Color(0.08, 0.07, 0.13, 0.55))


## Komad poda f od piksela from do to. Ivice crtaju samo prvi i poslednji komad.
func _draw_floor(p: Node2D, f: Dictionary, from: int, to: int) -> void:
	var first: bool = from == int(f.x0)
	var last: bool = to == int(f.x1)
	if f.kind == "slab":
		for x in range(from, to, T):
			var w := mini(T, to - x)
			p.draw_texture_rect_region(slab_art, Rect2(x, f.y, w, 20), Rect2(0, 0, w, 20))
		if first:
			p.draw_rect(Rect2(f.x0, f.y, 1, 20), Art.INK)
		if last:
			p.draw_rect(Rect2(f.x1 - 1, f.y, 1, 20), Art.INK)
		return
	var pics: Array = floor_art.get(f.kind, [GROUND, EDGE])
	var road: bool = f.kind == "road"
	for x in range(from, to, T):
		var w := mini(T, to - x)
		var i := (x - int(f.x0)) / T
		var top := 96 if road else 32 if i % 5 == 3 else 0
		p.draw_texture_rect_region(pics[0], Rect2(x, f.y, w, T), Rect2(top, 0, w, T))
		for y in range(int(f.y) + T, int(BOTTOM) + 40, T):
			p.draw_texture_rect_region(pics[0], Rect2(x, y, w, T), Rect2(128 if road else 64, 0, w, T))
	if road:
		return
	for y in range(int(f.y) + 13, int(BOTTOM) + 40, T):
		if first:
			p.draw_texture_rect_region(pics[1], Rect2(f.x0, y, 4, T), Rect2(0, 0, 4, T))
		if last:
			p.draw_texture_rect_region(pics[1], Rect2(f.x1 - 4, y, 4, T), Rect2(4, 0, 4, T))
	if first:
		p.draw_rect(Rect2(f.x0, f.y, 1, 13), Art.INK)
	if last:
		p.draw_rect(Rect2(f.x1 - 1, f.y, 1, 13), Art.INK)
