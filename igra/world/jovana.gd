class_name Jovana
extends CharacterBody2D
## Jovana: trcanje, skok i voznja na krovu vozila. Tacka ovog cvora su joj stopala.
## Nivo zove tick() jednom po fizickom koraku, pa je redosled uvek isti.

const RUN := 200.0
const GROUND_ACC := 2200.0
const GROUND_STOP := 2600.0
const AIR_ACC := 1500.0
const JUMP := -615.0            # vrh skoka je 120 px (3,75 polja)
const AGAIN := -540.0           # drugi skok, iz vazduha: jos 92 px (samo na nivou koji ga ima)
const RISE := 1578.0
const FALL := 2800.0
const MAX_FALL := 580.0
const GLIDE := 82.0             # koliko brzo tone dok lebdi plastom
const CUT := 0.5                # rano pusten Space: nizi skok
const COYOTE := 6               # koliko koraka posle ivice skok jos vazi
const BUFFER := 7               # koliko koraka pre doskoka se pritisak pamti
const STEP := 12.0              # preko ovolike stepenice samo predje
const CORNER := 9               # koliko se pomeri ako glavom zakaci ivicu
const NEVER := -1000000
const HALF := 9.0
const TALL := 56.0
const SHEET := preload("res://assets/jovana/jovana.png")
enum F { STAND, WALK, JUMP = 5, BREATH, BLINK, FALL, HURT, FRONT, FRONT_BLINK }

signal jumped
signal jumped_again
signal landed(speed: float)
signal opened                   # rasirila je plast

## Kad je false, igrac ne upravlja: hoda sama u smeru auto_dir.
var control := true
var auto_dir := 0.0
## Skoci u sledecem koraku, bez igraca (Petar na klizaljkama ima isto ovakvo telo).
var auto_jump := false
var facing := 1
var dead := false
## Okrenuta je ka igracu (kraj dana).
var front := false
var prev_y := 0.0
var just_landed := false
var carry := 0.0                # brzina vozila sa kog je skocila
## Koliko puta sme da skoci iz vazduha. Nivo koji ima dupli skok postavi 1; gazenje protivnika ga vraca.
var air_jumps := 0
var _air := 0
var _flung := false             # odbacila ju je tenda ili para: pusten Space tada ne skracuje let
## Promaja je postavlja u svakom koraku: wind gura u stranu, a lift je brzina kojom je dize (INF = ne dize).
var wind := 0.0
var lift := INF
## Sajla na kojoj visi (ima grip: gde su joj ruke, i speed: koliko brzo klizi).
var hang: Cable
## Plast (8. dan): dok drzi Space i pada, lebdi, a vetar je nosi.
var cape := false
var gliding := false
## Lebdi sama, bez igraca (kraj dana).
var auto_glide := false
var _cape: Sprite2D
## Sal (9. dan): u vazduhu skok blizu kuke znaci uhvati se. rope je kuka na kojoj visi.
var scarf := false
var rope: Hook
## Klizaljke (10. dan): brza je, a zaustavlja se polako. thrown: Petar ju je bacio, pa do zemlje nista ne koci.
var skates := false
var top := RUN
var thrown := false
var _wind := 0.0
var _run := 0.0                 # sopstvena brzina, bez vozila
var _tick := 0
var _ground := NEVER
var _press := NEVER
var _time := 0.0
var _step_time := 0.0
var _sprite := Sprite2D.new()


func _init() -> void:
	z_index = 30
	platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_DO_NOTHING
	floor_snap_length = 5.0
	var c := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(HALF * 2, TALL)
	c.shape = r
	c.position = Vector2(0, -TALL / 2)
	add_child(c)
	_sprite.texture = SHEET
	_sprite.hframes = 12
	_sprite.centered = false
	_sprite.offset = Vector2(-24, -71)
	add_child(_sprite)


func rect() -> Rect2:
	return Rect2(position.x - HALF, position.y - TALL, HALF * 2, TALL)


func tick(delta: float) -> void:
	_tick += 1
	_time += delta
	just_landed = false
	prev_y = position.y
	if dead:
		velocity.y = minf(velocity.y + RISE * delta, MAX_FALL)
		position += velocity * delta
		return
	if hang:
		if control and Input.is_action_just_pressed("jump"):
			var fast := hang.speed
			hang.let_go()
			velocity.y = JUMP * 0.9
			_run = clampf(fast, -RUN, RUN)
			carry = fast - _run
			_press = NEVER
			jumped.emit()
		else:
			position = hang.grip + Vector2(0, 62)
			facing = int(signf(hang.speed))
			velocity = Vector2(hang.speed, 0)
			_sprite.flip_h = facing < 0
			_sprite.frame = F.JUMP
			return
	if rope:
		rope.swing(self, delta)
		_sprite.flip_h = facing < 0
		_sprite.frame = F.JUMP
		return
	var dir := signf(roundf(Input.get_axis("move_left", "move_right"))) if control else auto_dir
	var held := control and Input.is_action_pressed("jump") or auto_jump
	var floor_now := is_on_floor()
	if floor_now and velocity.y >= 0.0:
		_ground = _tick
		_air = air_jumps
	if control and Input.is_action_just_pressed("jump") or auto_jump:
		_press = _tick
	auto_jump = false
	if _tick - _press <= BUFFER and _tick - _ground <= COYOTE:
		if floor_now:
			carry = get_platform_velocity().x
		velocity.y = JUMP if held else JUMP * CUT
		_flung = false
		_press = NEVER
		_ground = NEVER
		floor_now = false
		gliding = false
		jumped.emit()
	elif _air > 0 and _press == _tick and not floor_now:
		_air -= 1
		velocity.y = AGAIN
		_flung = false
		_press = NEVER
		jumped_again.emit()
	elif control and Input.is_action_just_released("jump") and velocity.y < 0.0 and not _flung:
		velocity.y *= CUT

	var was_gliding := gliding
	gliding = cape and (held or auto_glide) and not floor_now and (velocity.y > 0.0 or gliding)
	if gliding and not was_gliding:
		opened.emit()
	if dir != 0.0:
		facing = int(dir)
	var acc := AIR_ACC if not floor_now else GROUND_STOP if dir == 0.0 or dir * _run < 0.0 else GROUND_ACC
	if skates and floor_now:
		acc = 800.0 if not control and dir == 0.0 else 190.0 if dir == 0.0 else 1000.0 if dir * _run < 0.0 else 520.0
	elif skates and dir == 0.0:
		acc = 120.0
	_run = move_toward(_run, dir * top, acc * delta)
	_wind = move_toward(_wind, wind, 900.0 * delta)
	if floor_now:
		velocity.x = _run + _wind
	else:
		if dir != 0.0 and dir * carry < 0.0:      # u vazduhu skrene nazad: brzina vozila brzo nestane
			carry = move_toward(carry, 0.0, 900.0 * delta)
		velocity.x = _run + carry
		if carry != 0.0 and not thrown:
			velocity.x = clampf(velocity.x, -top - 60.0, top + 60.0)
		velocity.x += _wind

	# pola ubrzanja pre pomeranja, pola posle: visina skoka je tacna na 60 koraka u sekundi
	var g := (FALL if velocity.y > 0.0 else RISE) * delta * 0.5
	var lifted := lift != INF and velocity.y > lift - 1.0
	if lifted:
		g = 0.0
		velocity.y = move_toward(velocity.y, lift, 2600.0 * delta)
		if not cape:
			_ground = _tick                       # iz stuba vetra moze da skoci
	elif gliding:
		g = 0.0
		velocity.y = move_toward(velocity.y, GLIDE, 2200.0 * delta)
	velocity.y += g
	var fall_speed := velocity.y
	var was_x := position.x
	if velocity.y < 0.0:
		_corner(delta)
	move_and_slide()
	if is_on_floor():
		if not floor_now and fall_speed > 0.0:
			just_landed = true
			carry = 0.0
			thrown = false
			landed.emit(fall_speed)
		if dir != 0.0 and is_on_wall():
			_step_up(dir)
	else:
		if floor_now and velocity.y >= 0.0:       # sisla sa ivice vozila
			carry = get_platform_velocity().x
		velocity.y = minf(velocity.y + g, MAX_FALL)
	if is_on_wall() and absf(position.x - was_x) < 0.1:
		_run = 0.0
	_animate(delta, absf(_run))


## Odskok posle gazenja protivnika. Ako drzi Space, odskace vise.
func bounce(strong := false) -> void:
	gliding = false
	velocity.y = JUMP if strong or Input.is_action_pressed("jump") and control else JUMP * 0.62
	_air = air_jumps
	_ground = NEVER
	_press = NEVER


## Odbaci je uvis zadatom brzinom (tenda, para iz solje).
func fling(speed: float) -> void:
	gliding = false
	velocity.y = -speed
	_flung = true
	_air = air_jumps
	_ground = NEVER
	_press = NEVER


func stop() -> void:
	velocity = Vector2.ZERO
	_run = 0.0
	_wind = 0.0
	carry = 0.0


## Slika na kojoj je drugacije obucena (naocare); redosled slicica mora biti isti.
func wear(sheet: Texture2D) -> void:
	_sprite.texture = sheet


## Plast: kratak je vec na slicicama (sheet), a u vazduhu se siri posebna slika iza nje (fly: tri za lebdenje, jedna za skok).
func wear_cape(sheet: Texture2D, fly: Texture2D) -> void:
	cape = true
	wear(sheet)
	_cape = Sprite2D.new()
	_cape.texture = fly
	_cape.hframes = 4
	_cape.centered = false
	_cape.offset = Vector2(-52, -67)
	_cape.visible = false
	add_child(_cape)
	move_child(_cape, 0)


## Trazi kuku: malopre je u vazduhu pritisnula skok, ili ga drzi dok pada.
func asked() -> bool:
	return not is_on_floor() and (_tick - _press <= 9 or velocity.y > 90.0 and Input.is_action_pressed("jump"))


## Pustila se sa kuke: v je brzina u tom trenutku.
func leave_rope(v: Vector2) -> void:
	rope = null
	_press = NEVER
	_flung = true
	velocity = Vector2(v.x, v.y)
	_run = clampf(v.x, -top, top)
	carry = v.x - _run


## Petar ju je zavrteo i pustio: leti brzinom v dok ne dotakne nesto.
func throw(v: Vector2) -> void:
	_press = NEVER
	_ground = NEVER
	_flung = true
	thrown = true
	velocity = v
	_run = clampf(v.x, -top, top)
	carry = v.x - _run
	facing = 1 if v.x >= 0.0 else -1


## Sajla je pustila na kraju: zadrzi brzinu.
func drop(speed: float) -> void:
	velocity.y = 0.0
	_run = clampf(speed, -RUN, RUN)
	carry = speed - _run


func die() -> void:
	hang = null
	rope = null
	gliding = false
	if _cape:
		_cape.visible = false
	dead = true
	control = false
	z_index = 60
	velocity = Vector2(0, -430)
	_sprite.frame = F.HURT


## Glavom zakaci samo coskic: skloni je u stranu umesto da udari.
func _corner(delta: float) -> void:
	var up := Vector2(0, velocity.y * delta)
	if not test_move(global_transform, up):
		return
	for i in range(1, CORNER + 1):
		for s: int in [1, -1]:
			var side := Vector2(i * s, 0)
			if not test_move(global_transform, side) and not test_move(global_transform.translated(side), up):
				position += side
				return


func _step_up(dir: float) -> void:
	var up := Vector2(0, -STEP)
	var ahead := Vector2(dir * 3.0, 0)
	if test_move(global_transform, up) or test_move(global_transform.translated(up), ahead):
		return
	position += up + ahead
	move_and_collide(Vector2(0, STEP))
	_run = dir * RUN


func _animate(delta: float, speed: float) -> void:
	if _cape:
		_cape.visible = not is_on_floor() and not front
		_cape.flip_h = facing < 0
		_cape.frame = int(_time * 9.0) % 3 if gliding else 3
	_sprite.flip_h = facing < 0 and not front
	if front:
		_sprite.frame = F.FRONT_BLINK if fmod(_time, 2.6) > 2.45 else F.FRONT
	elif not is_on_floor():
		_sprite.frame = F.JUMP if velocity.y < 60.0 and not gliding else F.FALL
	elif speed > 25.0:
		_step_time += delta * (4.5 if skates else lerpf(6.0, 11.0, speed / RUN))
		_sprite.frame = F.WALK + int(_step_time) % 4
	else:
		_step_time = 0.0
		var t := fmod(_time, 3.2)
		_sprite.frame = F.BLINK if t > 3.05 else F.BREATH if fmod(_time, 1.2) > 0.6 else F.STAND
