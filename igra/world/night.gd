class_name Night
extends Control
## Noc iza menija: most od 13 blokova (predjeni dani), lampioni (nadjeni artefakti) i kovceg sa pismom.
## Scena je crtana na 320x180. Na sirem ekranu most ostaje u sredini, a tlo ide do ivica.

const SKY := preload("res://assets/world/sky.png")
const HILLS := preload("res://assets/world/hills.png")
const MOON := preload("res://assets/world/moon.png")
const GROUND := preload("res://assets/world/ground.png")
const BUSH := preload("res://assets/world/bush.png")
const BLOCK := preload("res://assets/world/block.png")
const GHOST := preload("res://assets/world/ghost.png")
const LANTERN_ON := preload("res://assets/world/lantern_on.png")
const LANTERN_OFF := preload("res://assets/world/lantern_off.png")
const LANTERN_GLOW := preload("res://assets/world/lantern_glow.png")
const CHEST := preload("res://assets/world/chest.png")
const CHEST_LID := preload("res://assets/world/chest_lid.png")
const CHEST_FRONT := preload("res://assets/world/chest_front.png")
const BEAM := preload("res://assets/world/beam.png")
const LETTER := preload("res://assets/world/letter.png")
const LETTER_GLOW := preload("res://assets/world/letter_glow.png")
const PIECES: Array[Texture2D] = [preload("res://assets/world/piece_a.png"), preload("res://assets/world/piece_b.png")]

const SKY_TOP := Color("2b2f4c")
const WATER := Color("2a3150")
const WATER_LIGHT := Color("465070")
const WATER_DARK := Color("232843")
const SHINE := Color("8d8070")
const RIPPLE := Color("7f88a6")
const DASH := Color("6f7592")
const DASH_TEXT := Color("a0a5bb")
const STARS: Array[Color] = [Color("747a97"), Color("9a9eb5"), Color("c3c5d2")]
const DAYS := 13
const LEFT := 48                # ivica leve litice
const RIGHT := 271              # ivica desne litice
const TOP := 141                # gornja ivica mosta
const RIVER := 163
const CHEST_AT := Vector2i(282, 119)
const DROP_TIME := 0.16
const SPARKLES: Array[Vector2i] = [Vector2i(280, 93), Vector2i(314, 95), Vector2i(307, 90), Vector2i(277, 106), Vector2i(316, 110), Vector2i(290, 91)]

## Koliko blokova je popunjeno.
var done := 0
## Dani u kojima je nadjen artefakt: samo njihovi lampioni gore.
var lit: Array[int] = []
## Dan sa zutom oznakom (0 = nijedan).
var current := 0
## 0 = lampioni su jos u blokovima (loading), 1 = stoje na mostu.
var posts := 1.0
## 0 = kovceg je zatvoren, 1 = otvoren i pismo lebdi iznad njega.
var opened := 0.0

var _letters := LetterScreen.count()
var _time := 0.0
var _age: Array[float] = []     # koliko dugo stoji svaki blok, za padanje na mesto
var _bits: Array[Dictionary] = []
var _stars: Array[Dictionary] = []
var _glints: Array[Dictionary] = []
var _broken := 0
var _fall := 0.0
var _splashed := false


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_age.resize(DAYS + 1)
	_age.fill(1.0)
	var r := RandomNumberGenerator.new()
	r.seed = 13
	for i in 430:
		_stars.append({"at": Vector2i(r.randi_range(0, 639), r.randi_range(0, 329)), "kind": 1 if r.randf() < 0.3 else 0, "phase": r.randf() * TAU})
	for i in 34:
		_glints.append({"at": Vector2i(r.randi_range(LEFT + 3, RIGHT - 14), r.randi_range(RIVER + 3, 179)), "w": r.randi_range(4, 11),
			"color": WATER_LIGHT if r.randf() < 0.35 else WATER_DARK, "phase": r.randf() * TAU})


## Stanje iz sacuvanog progresa, bez animacije.
func show_progress(days: int, artifacts: Array[int]) -> void:
	done = days
	lit = artifacts.duplicate()
	current = days + 1 if days < DAYS else 0


## Sledeci blok padne na svoje mesto.
func build_next() -> void:
	done += 1
	_age[done] = 0.0


## Upali lampion tog dana, uz nekoliko iskri.
func light(day: int) -> void:
	if day in lit:
		return
	lit.append(day)
	for i in 12:
		_bits.append({"pos": Vector2(_block_x(day) + 8 + randf_range(-3, 3), TOP - 9 + randf_range(-3, 3)), "vel": Vector2(randf_range(-14, 14), randf_range(-24, -4)),
			"life": randf_range(0.5, 1.2), "color": Art.WARM, "g": 8.0})


## Blok tog dana pukne i padne u reku.
func break_block(day: int) -> void:
	_broken = day
	_fall = 0.0
	_splashed = false
	for i in 8:
		_bits.append({"pos": Vector2(_block_x(day) + randf_range(2, 15), TOP + randf_range(0, 12)), "vel": Vector2(randf_range(-26, 26), randf_range(-30, 6)),
			"life": randf_range(0.4, 0.8), "color": Color("5d5a78"), "g": 160.0})


func _process(delta: float) -> void:
	_time += delta
	for i in _age.size():
		_age[i] += delta
	if _broken:
		_fall += delta
		if not _splashed and _fall > 0.42:
			_splashed = true
			Sound.play("splash")
			for i in 16:
				_bits.append({"pos": Vector2(_block_x(_broken) + randf_range(0, 20), RIVER + 3), "vel": Vector2(randf_range(-26, 26), randf_range(-62, -22)),
					"life": randf_range(0.4, 0.75), "color": RIPPLE, "g": 170.0})
	for b in _bits:
		b.life -= delta
		b.vel.y += b.g * delta
		b.pos += b.vel * delta
	_bits = _bits.filter(func(b: Dictionary) -> bool: return b.life > 0.0)
	queue_redraw()


func _block_x(day: int) -> int:
	return LEFT + 1 + (day - 1) * 17


func _draw() -> void:
	var dx := floorf((size.x - 320) / 2)
	var top := size.y - 180
	_draw_sky(dx, top)
	draw_set_transform(Vector2(dx, top))
	_draw_land(dx)
	_draw_bridge()
	_draw_chest()
	for b in _bits:
		draw_rect(Rect2(b.pos.round(), Vector2(2, 2) if b.life > 0.45 else Vector2.ONE), b.color)
	draw_set_transform(Vector2.ZERO)


func _draw_sky(dx: float, top: float) -> void:
	draw_rect(Rect2(0, 0, size.x, maxf(top, 0) + 1), SKY_TOP)
	draw_texture_rect(SKY, Rect2(0, top, size.x, 180), true)
	for s in _stars:
		var y: float = top + 70 - s.at.y
		# u sredini ispod natpisa nema zvezda, da ne lice na tacke i zareze u tekstu
		if y < 0 or s.at.x >= size.x or absf(s.at.x - size.x / 2) < 92 and y > top / 2 + 48:
			continue
		var blink := sin(_time * 1.4 + s.phase)
		draw_rect(Rect2(s.at.x, y, 1, 1), STARS[s.kind + (1 if blink > 0.93 else 0)])
	draw_texture(MOON, Vector2(dx + 264, 52 + floorf(top / 2)))
	draw_texture(HILLS, Vector2(dx - 160, top + 100))


func _draw_land(dx: float) -> void:
	draw_rect(Rect2(LEFT, RIVER, RIGHT - LEFT, 17), WATER)
	draw_rect(Rect2(LEFT, RIVER, RIGHT - LEFT, 1), WATER_LIGHT)
	for g in _glints:
		draw_rect(Rect2(g.at.x + roundf(sin(_time * 0.8 + g.phase) * 1.4), g.at.y, g.w, 1), g.color)
	# plocica se ponavlja od ivice litice, da sara bude ista na svakoj sirini
	var from := -ceilf(dx / 32) * 32
	draw_texture_rect(GROUND, Rect2(from, TOP - 1, LEFT - from, 40), true)
	draw_texture_rect(GROUND, Rect2(RIGHT, TOP - 1, 320 + dx + 1 - RIGHT, 40), true)
	for x: int in [LEFT, RIGHT - 1]:
		draw_rect(Rect2(x, TOP - 1, 1, 40), Art.INK)
	draw_texture(BUSH, Vector2(-5, TOP + 2 - 50))


func _draw_bridge() -> void:
	for d in lit:
		if d <= done and posts > 0.5:
			for n in 4:
				var w: int = [7, 5, 6, 3][n]
				draw_rect(Rect2(_block_x(d) + 8 - w / 2 + n % 2 + roundf(sin(_time * 1.7 + n * 1.9 + d) * 0.8), 166 + n * 3, w, 1), SHINE)
	for d in range(1, DAYS + 1):
		var x := _block_x(d)
		if d == _broken:
			_draw_fall(x)
		elif d <= done:
			var y := TOP - roundf(9 * pow(1.0 - minf(_age[d] / DROP_TIME, 1.0), 2.0))
			if posts > 0.0:
				_draw_lantern(x + 8, y + roundf(13 * (1.0 - posts)), d)
			draw_texture(BLOCK, Vector2(x - 1, y - 1))
			_number(x, y + 4, d, Art.WARM if d == current else Art.PAPER, true)
		else:
			var c := Art.WARM if d == current else DASH
			draw_texture(GHOST, Vector2(x, TOP), c)
			_number(x, TOP + 4, d, c if d == current else DASH_TEXT, d == current)


func _number(x: int, y: float, d: int, c: Color, bold: bool) -> void:
	bold = bold and d < 10
	Art.text(self, x + 9 - (0 if d < 10 else 1) - Art.text_width(str(d), bold) / 2, y, str(d), c, bold)


func _draw_lantern(cx: int, y: float, d: int) -> void:
	var on := d in lit
	if on and posts >= 1.0:
		draw_texture(LANTERN_GLOW, Vector2(cx - 7, y - 17), Color(1, 1, 1, 0.92 + 0.14 * sin(_time * 2.3 + d * 1.7)))
	draw_texture(LANTERN_ON if on else LANTERN_OFF, Vector2(cx - 3, y - 14))


func _draw_fall(x: int) -> void:
	for i in 2:
		var t := maxf(_fall - i * 0.07, 0.0)
		var y := TOP + i * 5 + 150 * t * t
		if y < RIVER + 2:
			draw_texture(PIECES[i], Vector2(x + i * 6 + roundf((i * 2 - 1) * 8 * t), roundf(y)))
	if _splashed:                                  # krugovi na vodi se sire i smire
		var t := _fall - 0.42
		for n in 3:
			var r := roundf(6 + 3 * n + 5 * (1.0 - exp(-t * 3.0)) + sin(_time * 1.6 + n) * 0.8)
			var w := roundf(maxf(r - 3 - t * 1.2, 3))
			draw_rect(Rect2(x + 9 - r, 166 + n * 3, w, 1), RIPPLE)
			draw_rect(Rect2(x + 10 + r - w, 166 + n * 3, w, 1), RIPPLE)


func _draw_chest() -> void:
	if opened <= 0.0:
		draw_texture(CHEST, CHEST_AT)
		return
	var x := CHEST_AT.x
	var t := CHEST_AT.y + 1                         # vrh kovcega; pismo se dize iz njega
	var rise := minf(opened, 1.0)
	var at: Array[Vector2] = []                    # drugo pismo lebdi iza prvog, malo vise i desno
	for i in range(_letters - 1, -1, -1):
		var up := roundf(sin(_time * 1.6 - i * 1.1) * 1.2) if rise >= 1.0 else 0.0
		at.append(Vector2(x + (3 if _letters == 1 else i * 8), roundf(lerpf(t - 1, t - 24 - i * 9, rise) + up)))
	for p in at:
		draw_texture(LETTER_GLOW, p - Vector2(7, 7), Color(1, 1, 1, rise))
	draw_texture(BEAM, Vector2(x + 2, t - 6), Color(1, 1, 1, rise))
	draw_texture(CHEST_LID, Vector2(x, t - 4))
	for p in at:
		draw_texture(LETTER, p)
	draw_texture(CHEST_FRONT, Vector2(x, t + 9))
	if rise < 1.0:
		return
	for i in SPARKLES.size():
		var s := sin(_time * 2.1 + i * 2.4)
		if s > -0.3:
			draw_rect(Rect2(SPARKLES[i], Vector2.ONE), Art.WARM_L)
		if s > 0.55 and i % 2 == 0:
			draw_rect(Rect2(SPARKLES[i] - Vector2i(1, 0), Vector2(3, 1)), Art.WARM)
			draw_rect(Rect2(SPARKLES[i] - Vector2i(0, 1), Vector2(1, 3)), Art.WARM)
			draw_rect(Rect2(SPARKLES[i], Vector2.ONE), Art.WARM_L)
