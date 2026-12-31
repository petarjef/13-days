class_name Pigeon
extends Foe
## Golub lopov. Ne povredjuje, nego uzme novcice (ili kiflu) i odleti. Ko ga stigne i zgazi, dobije ih nazad.
## Obican kljuca po travi i poleti kad mu se pridje. Lebdeci (hover) leti tamo-amo, i vraca se posle gazenja.

signal robbed(who: Pigeon)
signal dropped(who: Pigeon)

const PIC := preload("res://assets/day04/pigeon.png")
const COIN := preload("res://assets/day01/coin.png")
const ROLL := preload("res://assets/day04/roll.png")
const SEES := 165.0
enum { WALK, HOVER, DIVE, AWAY, HIDDEN }

var state := WALK
var dir := -1.0
var vel := Vector2.ZERO
var loot := 0                   # koliko novcica nosi
var has_roll := false
var home := Vector2.ZERO
var from := 0.0
var to := 0.0
var _time := 0.0
var _clock := 0.0
var _fall := 0.0


func _init(x: float, y := Level.BASE) -> void:
	super(x, y)
	home = position
	_time = fmod(x * 0.013, 3.0)
	wide = 30.0
	tall = 26.0
	soft = 18.0


## Leti izmedju dve tacke i vraca se posle gazenja, pa sluzi i kao stepenica preko vode.
func hover(x0: float, x1: float) -> Pigeon:
	state = HOVER
	from = x0
	to = x1
	return self


## Poleti ka njoj sam, odakle god da je.
func attack(v: Vector2) -> Pigeon:
	state = DIVE
	vel = v
	_clock = 4.0
	always = true
	return self


func scare() -> void:
	if state != HIDDEN and beaten <= 0.0:
		_go_away()


func tick(delta: float) -> void:
	_time += delta
	if beaten > 0.0:
		_fall += 900.0 * delta
		position.y += _fall * delta
		beaten -= delta
		if beaten <= 0.0:
			_leave()
	else:
		move(delta)
	queue_redraw()


func move(delta: float) -> void:
	_clock -= delta
	var p := level.player
	match state:
		WALK:
			var d := p.position - position
			if absf(d.x) < SEES and absf(d.y) < 130.0 and p.control and not p.dead:
				state = DIVE
				dir = signf(d.x)
				vel = Vector2(-dir * 40.0, -190.0)      # prvo poskoci uvis, da se vidi da krece
				_clock = 2.7
				Sound.play("flap", 0.7)
				if randf() < 0.5:
					Sound.play("coo", 0.5)
		HOVER:
			position.x += dir * 52.0 * delta if to > from else 0.0
			position.y = home.y + roundf(sin(_time * 2.6) * 7.0)
			if position.x <= from:
				dir = 1.0
			elif position.x >= to:
				dir = -1.0
		DIVE:
			var want := (p.position + Vector2(0, -34) - position - Vector2(0, -12)).normalized() * 175.0
			vel = vel.move_toward(want, 430.0 * delta)
			position += vel * delta
			if absf(vel.x) > 12.0:
				dir = signf(vel.x)
			if _clock <= 0.0 or p.dead:
				_go_away()
		AWAY:
			# sa plenom prvo leti nisko i sporo, da moze da se stigne
			vel = vel.move_toward(Vector2(dir * 135.0, -26.0 if _clock > 1.7 else -170.0), 420.0 * delta)
			position += vel * delta
			if _clock <= 0.0:
				_leave()
		HIDDEN:
			if _clock <= 0.0 and absf(p.position.x - home.x) > 20.0:
				state = HOVER
				_time = 0.0
				Sound.play("flap", 0.3)


func _go_away() -> void:
	state = AWAY
	_clock = 3.4 if loot > 0 or has_roll else 2.0
	always = true


## Lopov ode zauvek, a lebdeci se posle malo vrati na svoje mesto.
func _leave() -> void:
	if to <= from:
		gone = true
		return
	state = HIDDEN
	_clock = 1.6
	_fall = 0.0
	beaten = 0.0
	loot = 0
	has_roll = false
	always = false
	position = home


func touch(p: Jovana) -> void:
	if beaten > 0.0 or state == HIDDEN:
		return
	var b := box().grow_individual(3, 0, 3, 0)
	if not b.intersects(p.rect()):
		return
	if p.velocity.y > 0.0 and not p.is_on_floor() and p.prev_y <= b.position.y + soft:
		p.position.y = minf(p.position.y, b.position.y)
		p.bounce()
		stomped()
	elif state != AWAY:
		robbed.emit(self)
		dir = signf(position.x - p.position.x) if absf(position.x - p.position.x) > 4.0 else dir
		vel = Vector2(dir * 120.0, -120.0)
		_go_away()


func stomped() -> void:
	super()
	_fall = 0.0
	if loot > 0 or has_roll:
		dropped.emit(self)
		loot = 0
		has_roll = false


func _draw() -> void:
	if state == HIDDEN:
		return
	var f := 7
	if beaten <= 0.0:
		if state == WALK:
			var t := fmod(_time, 3.0)
			f = 1 if t > 1.7 and int(t * 5.0) % 2 else 0
		else:
			f = [4, 5, 6, 5][int(_time * 15.0) % 4]
	strip(PIC, 44, f, Vector2(-22, -34), dir < 0.0)
	if has_roll:
		draw_texture(ROLL, Vector2(dir * 18 - 15, -17))
	elif loot > 0:
		draw_texture_rect_region(COIN, Rect2(dir * 20 - 7, -18, 14, 14), Rect2(0, 0, 14, 14))
