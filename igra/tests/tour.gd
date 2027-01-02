extends Node
## Prodje kroz sve ekrane kao igrac i slika ih:
## godot --path igra res://tests/tour.tscn --resolution 1280x720 -- --test --out=FOLDER [--part=2] [--phone]
## Prvi deo: loading, meni, Settings i svi gotovi dani. Drugi deo: game over, kolekcija, brisanje i pismo. Dalje: po jedan deo za svaki dan (7. ima dva).

const DELTA := 0.05

var _out := ""
var _bad := 0
var _part := 1


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
		if a.begins_with("--part="):
			_part = int(a.trim_prefix("--part="))
	get_window().mouse_passthrough = true
	# pravi mis moze da predje preko prozora, a ne sme da bira dugmad: dugme ga vidi samo dok click() klikce
	if not "--foreign" in OS.get_cmdline_user_args():
		get_tree().node_added.connect(func(n: Node) -> void:
			if n is PixelButton or n is OptionRow:
				(n as Control).mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED)
	Progress.reset()
	if _part <= 2:
		DayCard.stub = 8                            # prva dva dela proveravaju ekrane, pa im posle 7. dana treba probni
	if _part == 2:
		for d in range(1, 8):
			Progress.finish_day(d, d != 3)
		Progress.mark_seen()
	Settings.fullscreen = true
	Settings.set_movement(Settings.WASD)
	Engine.time_scale = 2.0
	get_tree().create_timer(55.0, true, false, true).timeout.connect(func() -> void:
		printerr("GRESKA obilazak je zapeo")
		get_tree().quit(2))
	(func() -> void:
		get_tree().current_scene = null
		reparent(get_tree().root)
		get_tree().change_scene_to_file("res://screens/main.tscn")
		if "--mouse" in OS.get_cmdline_user_args():
			_stray_mouse()
		await call("_run%d" % _part if _part > 1 else "_run")
		print("obilazak gotov, %d gresaka" % _bad)
		Progress.reset()
		get_tree().quit(1 if _bad else 0)).call_deferred()


## Isto sto i pravi mis iznad dugmeta Settings, za proveru: --mouse. Uz --foreign ga dugmad vide, pa obilazak mora da padne.
func _stray_mouse() -> void:
	for i in 12:
		var e := InputEventMouseMotion.new()
		e.position = Vector2(682 + i % 2, 446)
		e.global_position = e.position
		Input.parse_input_event(e)
		await wait(0.1)


func _run() -> void:
	await wait(1.2)
	await shot("01-loading")
	await wait(1.75)
	await shot("02-prelaz")
	await wait(1.6)
	await until("New Game")                         # kad je racunar zauzet, meni malo kasni
	await shot("03-meni-prvi-put")
	ok("New Game je izabran", label(), "New Game")
	await tap(KEY_DOWN)
	ok("Continue se preskace dok je siv", label(), "Collection")
	await tap(KEY_ENTER)
	await wait(0.5)
	await shot("04-kolekcija-prazna")
	ok("prazna kolekcija: Back", label(), "Back")
	await tap(KEY_ESCAPE)
	ok("fokus se vraca", label(), "Collection")
	if Settings.is_phone():
		await click("Settings")
		await wait(0.5)
		await shot("05-settings-telefon")
		await click("Back")
		await tap(KEY_UP)
	else:
		await settings_by_keys()
	await play_day(KEY_UP)
	ok("dan 1 predjen", Progress.days_done, 1)
	for i in 6:
		ok("Continue je izabran", label(), "Continue")
		await tap(KEY_ENTER)
		await finish(i != 1)
	ok("sedam dana", Progress.days_done, 7)
	ok("lampioni samo za nadjene", Progress.artifacts, [1, 2, 4, 5, 6, 7] as Array[int])
	await wait(1.0)
	await shot("08-novi-blok")
	await wait(1.6)
	await shot("09-meni-7-dana")


func _run2() -> void:
	await wait(4.6)
	await shot("19-prelaz-sa-progresom")
	await until("Continue")
	# game over pre i posle checkpointa
	await tap(KEY_ENTER)
	await until("Finish day")
	await click("Lose")
	await wait(1.1)
	await shot("20-blok-puca")
	await wait(0.35)
	await shot("21-blok-pada")
	await until("Try again")
	await wait(0.4)
	await shot("22-game-over-start")
	await tap(KEY_ENTER)
	await until("Finish day")
	ok("Try again vraca u isti dan", DayCard.day, 8)
	await click("Reach checkpoint")
	await wait(0.2)
	await shot("23-probni-ekran")
	ok("checkpoint", Progress.checkpoint, 8)
	await click("Lose")
	await until("Try again")
	await wait(0.4)
	await shot("24-game-over-checkpoint")
	await tap(KEY_ESCAPE)
	await until("Continue")
	ok("izgubljen dan ne menja napredak", [Progress.days_done, Progress.checkpoint], [7, 8])

	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await wait(0.5)
	await tap(KEY_UP)
	for i in 4:                                     # red ima sedam dana
		await tap(KEY_LEFT)
	await shot("10-kolekcija")
	ok("strelicama do 3. dana", (get_viewport().gui_get_focus_owner() as DayCell).day, 3)
	await tap(KEY_ENTER)
	ok("Enter vodi na Play again", label(), "Play again")
	await tap(KEY_ENTER)
	var again := await level()
	ok("ponovo se igra 3. dan, od pocetka", [DayCard.day, Progress.checkpoint], [3, 0])
	again.lose()
	await until("Try again")
	await wait(0.3)
	await shot("25-game-over-predjen-dan")
	await tap(KEY_ENTER)
	await finish(true)
	ok("naknadno nadjen artefakt", [Progress.days_done, Progress.artifacts], [7, [1, 2, 3, 4, 5, 6, 7] as Array[int]])
	await wait(1.2)
	await shot("26-novi-lampion")

	# mis: New Game, Cancel, pa New Game, Erase
	await click("New Game")
	await wait(0.5)
	await shot("11-new-game")
	ok("Cancel je izabran", label(), "Cancel")
	await click("Cancel")
	ok("Cancel ne brise", Progress.days_done, 7)
	await click("New Game")
	await wait(0.5)
	await click("Erase")
	ok("Erase brise", Progress.has_progress(), false)
	await finish(false)

	# svi dani, a fali jedan artefakt, pa ga nadje i otvori pismo
	for d in range(2, 14):
		Progress.finish_day(d, true)
	Progress.mark_seen()
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(0.6)
	await shot("12-svih-13-fali-artefakt")
	ok("nema sta da se nastavi: Collection", label(), "Collection")
	Progress.finish_day(1, true)
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(1.75)
	await shot("13-kovceg-se-otvara")
	await wait(1.6)
	await shot("14-kovceg-otvoren")
	ok("Read letter je izabran", label(), "Read letters")
	await tap(KEY_ENTER)
	await wait(0.5)
	await shot("15-pismo")
	Input.action_press("ui_down")
	await wait(1.2)
	Input.action_release("ui_down")
	await shot("16-pismo-dole")
	ok("Back na pismu", label(), "Back")
	await tap(KEY_ESCAPE)
	ok("nazad na Read letter", label(), "Read letters")
	(load("res://screens/main.gd") as GDScript).set("booted", false)
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(6.2)
	await shot("17-ponovo-pokrenuta")
	ok("i posle novog pokretanja", label(), "Read letters")


## Treci deo: pravi 1. dan. Pauza, game over, checkpoint i kraj.
func _run3() -> void:
	(load("res://screens/main.gd") as GDScript).set("booted", true)
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(0.6)
	ok("New Game", label(), "New Game")
	await tap(KEY_ENTER)
	var l := await level()
	var view := get_viewport().get_visible_rect().size
	ok("nivo se vidi u bar 640x360", view.x >= 640 and view.y >= 360, true)
	await wait(1.4)
	await shot("30-uvod")
	await tap(KEY_SPACE)
	await wait(0.4)
	ok("Space preskace uvod", l.player.control, true)
	var x := l.player.position.x
	Input.action_press("move_right")
	await wait(0.8)
	await shot("31-hod")
	Input.action_release("move_right")
	ok("Jovana hoda", l.player.position.x > x + 80, true)
	await tap(KEY_ESCAPE)
	await wait(0.5)
	await shot("32-pauza")
	ok("pauza: Resume", [label(), get_tree().paused], ["Resume", true])
	await tap(KEY_ENTER)
	ok("nastavlja", get_tree().paused, false)
	l.lose()
	await until("Try again")
	ok("meni je opet 320x180", get_viewport().get_visible_rect().size.x < 640, true)
	await shot("33-game-over")
	await tap(KEY_ENTER)
	l = await level()
	await wait(0.3)
	ok("posle game overa nema uvoda", [l.player.control, Progress.checkpoint], [true, 0])
	l.player.position = Vector2(191.5 * 32, 288)
	l._snap_camera()
	await wait(1.0)
	await shot("34-checkpoint")
	ok("checkpoint kod kioska", Progress.checkpoint, 1)
	l.take_artifact(l.player.position)
	l.player.position = Vector2(265 * 32, 300)
	l.zone = Vector2(250, 402) * 32
	await until("Try again")
	await shot("35-game-over-checkpoint")
	await tap(KEY_ENTER)
	l = await level()
	await wait(0.5)
	await shot("36-od-checkpointa")
	ok("vraca kod kioska, telefon ostaje", [roundf(l.player.position.x / 32), l.has_artifact], [191.0, true])
	# pas vodi do prave ulice, pa se tamo upali lampa
	var dog: Dog = l.get("dog")
	var right: Alley = l.get("alleys")[1]
	ok("lampa ne svetli dok pas ne stigne", right.lamp, false)
	l.player.position = Vector2(217.6 * 32, 288)
	l._snap_camera()
	await wait(0.7)
	await shot("37-pas")
	await wait(1.6)
	ok("pas ceka kod prave ulice", [right.lamp, absf(dog.position.x - right.position.x) < 70.0], [true, true])
	await shot("38-pas-ceka")
	# lift krece tek na dugme
	l.zone = Vector2(250, 402) * 32
	l.player.position = Vector2(291.4 * 32, 160)
	l._snap_camera()
	await wait(1.5)
	await shot("39-dugme")
	ok("lift stoji dok se dugme ne pritisne", (l.get("lift") as Lift).on, false)
	await tap(KEY_W)
	await wait(1.2)
	ok("dugme pokrece lift", [(l.get("button") as LiftButton).pressed, (l.get("lift") as Lift).on], [true, true])
	await shot("39b-lift")
	await tap(KEY_ESCAPE)
	await wait(0.4)
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	ok("Back to menu", label(), "Back to menu")
	await tap(KEY_ENTER)
	await until("New Game")
	ok("pauza je gotova", get_tree().paused, false)
	Progress.finish_day(1, false)
	ok("dan i telefon su upisani", [Progress.days_done, Progress.artifacts], [1, [1] as Array[int]])


## Cetvrti deo: 2. dan. Zakljucana vrata, game over, checkpoint, red na salteru, prozori i kraj.
func _run4() -> void:
	Progress.finish_day(1, true)
	Progress.mark_seen()
	(load("res://screens/main.gd") as GDScript).set("booted", true)
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(0.6)
	ok("Continue vodi u 2. dan", label(), "Continue")
	await tap(KEY_ENTER)
	var l := await level()
	ok("ovo je 2. dan", [DayCard.day, l.scene_file_path], [2, "res://days/day_02.tscn"])
	await wait(1.4)
	await shot("40-pocetak")
	var door: Alley = l.get("front_door")
	put(l, 30.0, 9.0)
	await wait(0.3)
	await tap(KEY_W)
	ok("vrata su zakljucana", [door.open, l.player.position.x < 40 * 32], [false, true])
	await wait(3.6)
	await shot("41-otkljucano")
	ok("pomagac ih otkljuca", door.open, true)
	await tap(KEY_W)
	await wait(1.6)
	ok("usla je u hol", [l.player.position.x > 50 * 32, l.wash.amount], [true, 0.0])
	await shot("42-hol")
	l.lose()
	await until("Try again")
	await tap(KEY_ENTER)
	l = await level()
	await wait(0.3)
	ok("bez checkpointa krece iz dvorista", [Progress.checkpoint, l.player.position.x < 10 * 32], [0, true])
	put(l, 185.5, 9.0)
	await wait(0.8)
	await shot("43-checkpoint")
	ok("checkpoint kod aparata za kafu", Progress.checkpoint, 2)
	# preko reda: nista
	put(l, 349.0, 9.0)
	await wait(1.0)
	var line: WaitingLine = l.get("line")
	await shot("44-preko-reda")
	ok("preko reda ne dobija nista", [l.has_artifact, line.people.size(), line._shut > 0.0], [false, 3, true])
	Engine.time_scale = 4.0
	for i in 400:                                   # stoji u redu i pomera se kad se red pomeri
		if l.has_artifact:
			break
		if absf(l.player.position.x - line.place()) > 20.0:
			put(l, line.place() / 32, 9.0)
		await wait(DELTA)
	Engine.time_scale = 2.0
	ok("ko saceka dobija indeks", [l.has_artifact, line.number], [true, 13])
	await wait(0.4)
	await shot("45-indeks")
	await _till("indeks izbliza", 6.0, func() -> bool: return l.get_children().any(func(n: Node) -> bool: return n is Reveal))
	await wait(1.2)
	await shot("45b-indeks-izbliza")
	await _till("posle indeksa opet upravlja", 8.0, func() -> bool: return l.player.control)
	l.lose()
	await until("Try again")
	await tap(KEY_ENTER)
	l = await level()
	await wait(0.5)
	await shot("46-od-checkpointa")
	ok("vraca kod aparata, indeks ostaje", [floorf(l.player.position.x / 32), l.has_artifact, (l.get("line") as WaitingLine).done], [185.0, true, true])
	put(l, 296.0, 9.0)
	await wait(0.8)
	await shot("47-amfiteatar")
	var windows: Array = l.get("windows")
	var out: Alley = l.get("exit_door")
	ok("izlaz je zatvoren dok duva", out.open, false)
	for i in 3:
		put(l, windows[i].position.x / 32, windows[i].position.y / 32)
		await wait(0.25)
		await tap(KEY_W)
		ok("prozor %d je zatvoren" % (i + 1), windows[i].shut, true)
	await wait(0.6)
	await shot("48-mirno")
	ok("promaja je stala i boje su se vratile", [(l.get("storm") as Draft).on, out.open], [false, true])
	await wait(1.4)
	put(l, out.position.x / 32, out.position.y / 32)
	await wait(0.3)
	await tap(KEY_W)
	await wait(1.0)
	await shot("49-kraj")
	for i in 200:
		if get_tree().current_scene and not get_tree().current_scene is Level and not Wipe.busy:
			break
		await wait(DELTA)
	await wait(1.0)
	await shot("50-posle")
	ok("2. dan je upisan sa indeksom", [Progress.days_done, Progress.artifacts, Progress.checkpoint], [2, [1, 2] as Array[int], 0])
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(1.6)
	await click("Collection")
	await wait(0.6)
	await shot("51-kolekcija")


## Peti deo: 3. dan. Sat, checkpoint kod lampe, knjiga 13.5, bezanje od polica i kraj.
func _run5() -> void:
	Progress.finish_day(1, true)
	Progress.finish_day(2, true)
	Progress.mark_seen()
	(load("res://screens/main.gd") as GDScript).set("booted", true)
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(0.6)
	await tap(KEY_ENTER)
	var l := await level()
	ok("ovo je 3. dan", [DayCard.day, l.scene_file_path], [3, "res://days/day_03.tscn"])
	var clock: Clockwork = l.get("clock")
	await wait(1.4)
	await shot("60-pocetak")
	ok("sat cuti dok mu ne pridje", [clock.on, l.wash.amount], [false, 1.0])
	put(l, 12.2, 9.0)
	await wait(1.8)
	await shot("61-sat")
	ok("sat je krenuo, boje su nestale", [clock.on, l.wash.amount], [true, 0.0])
	var was := clock.phase
	var red: PopBook
	var blue: PopBook
	for t in l.things:
		if t is PopBook and not red and t.phase == 0:
			red = t
		elif t is PopBook and not blue and t.phase == 1 and absf(t.position.x - 35.3 * 32) < 4.0:
			blue = t
	put(l, 27.0, 4.5)
	for i in 100:
		await wait(DELTA)
		if clock.phase != was and clock.since_ring > 1.0:
			break
	ok("na zvono se knjige zamene", [clock.phase != was, red.out, blue.out], [true, clock.phase == 0, clock.phase == 1])
	l.lose()
	await until("Try again")
	await tap(KEY_ENTER)
	l = await level()
	await wait(0.3)
	ok("bez checkpointa krece od vrata", [Progress.checkpoint, l.player.position.x < 10 * 32], [0, true])
	put(l, 182.0, 9.0)
	await wait(0.8)
	await shot("62-checkpoint")
	ok("checkpoint kod lampe", Progress.checkpoint, 3)
	put(l, 314.0, 9.0)
	await wait(0.5)
	await tap(KEY_W)
	await shot("63-fali-knjiga")
	ok("bez knjige 13.5 nema nista", [l.has_artifact, (l.get("section") as Sprite2D).position.x], [false, 311.0 * 32])
	put(l, 230.4, 1.0)
	await wait(0.5)
	await shot("64-knjiga")
	ok("knjiga ide sa njom", l.get("carrying"), true)
	put(l, 253.0, 9.0)
	await wait(0.4)
	await tap(KEY_W)
	await wait(1.6)
	put(l, 314.0, 9.0)
	await wait(0.4)
	await shot("65-mesto-svetli")
	await tap(KEY_W)
	await wait(4.2)
	await shot("66-kutak")
	put(l, 315.6, 9.0)
	await wait(1.9)
	await shot("67-ostin")
	ok("korica se vidi izbliza", [l.has_artifact, l.player.control], [true, false])
	await tap(KEY_W)
	await wait(0.6)
	await shot("67-ostin-posle")
	ok("taster sklanja koricu", l.player.control, true)
	ok("vracena knjiga otvara put do artefakta", [l.has_artifact, l.get("carrying")], [true, false])
	put(l, 341.6, 9.0)
	await wait(0.4)
	ok("police su krenule", (l.get("chain") as Dominoes).on, true)
	await until("Try again")                        # stoji u mestu, pa je stignu
	await tap(KEY_ENTER)
	l = await level()
	await wait(0.5)
	await shot("68-od-checkpointa")
	ok("vraca pred police koje padaju, artefakt ostaje", [floorf(l.player.position.x / 32), l.has_artifact, (l.get("lost") as Node2D).visible], [340.0, true, false])
	put(l, 342.0, 9.0)
	await wait(0.3)
	var out: Alley = l.get("exit_door")
	put(l, 461.0, 9.0)
	ok("izlaz je zatvoren dok police padaju", out.open, false)
	Engine.time_scale = 4.0
	for i in 400:
		if out.open:
			break
		await wait(DELTA)
	Engine.time_scale = 2.0
	await wait(0.4)
	await shot("69-tisina")
	ok("police su pale i boje su se vratile", [out.open, l.wash.amount], [true, 1.0])
	await tap(KEY_W)
	await wait(1.0)
	await shot("70-kraj")
	for i in 200:
		if get_tree().current_scene and not get_tree().current_scene is Level and not Wipe.busy:
			break
		await wait(DELTA)
	await wait(1.0)
	ok("3. dan je upisan sa artefaktom", [Progress.days_done, Progress.artifacts, Progress.checkpoint], [3, [1, 2, 3] as Array[int], 0])
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(1.6)
	await click("Collection")
	await wait(0.6)
	await shot("71-kolekcija")


## Sesti deo: 4. dan. Dupli skok, golubovi lopovi, checkpoint, kifla i cipele, camac, jato i kraj.
func _run6() -> void:
	for d in 3:
		Progress.finish_day(d + 1, true)
	Progress.mark_seen()
	(load("res://screens/main.gd") as GDScript).set("booted", true)
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(0.6)
	await tap(KEY_ENTER)
	await wait(1.2)
	await shot("80-kartica")
	var l := await level()
	ok("ovo je 4. dan", [DayCard.day, l.scene_file_path], [4, "res://days/day_04.tscn"])
	var p := l.player
	await wait(1.4)
	await shot("80-pocetak")
	var top := await _leap(p, false)
	ok("obican skok je oko 120 px", top > 112.0 and top < 126.0, true)
	top = await _leap(p, true)
	ok("dupli skok je oko 210 px", top > 196.0 and top < 220.0, true)
	put(l, 33.4, 9.0)
	await wait(1.6)
	await shot("81-profesor")
	ok("kod table boje nestanu", l.wash.amount, 0.0)
	l.coins.clear()                                 # da usput nista ne pokupi
	l.coin_count = 10
	put(l, 42.6, 9.0)
	for i in 80:
		await wait(DELTA)
		if l.coin_count < 10:
			break
	await shot("82-kradja")
	ok("golub uzme najvise tri novcica i ne povredi je", [l.coin_count, p.dead], [7, false])
	var thief: Pigeon
	for t in l.things:
		if t is Pigeon and t.loot > 0:
			thief = t
	thief.touch(p)
	p.position = thief.position + Vector2(0, -60)
	p.velocity = Vector2(0, 200)
	for i in 30:
		if is_instance_valid(thief) and thief.beaten <= 0.0:
			p.position.x = thief.position.x
			await wait(DELTA)
	ok("ko ga zgazi, dobije ih nazad", l.coin_count, 10)
	put(l, 24.0, 9.6)
	await until("Try again")
	await shot("83-voda")
	await tap(KEY_ENTER)
	l = await level()
	p = l.player
	await wait(0.3)
	ok("bez checkpointa krece od kapije", [Progress.checkpoint, p.position.x < 10 * 32], [0, true])
	put(l, 178.4, 9.0)
	await wait(0.8)
	await shot("84-checkpoint")
	ok("checkpoint kod kolica", Progress.checkpoint, 4)
	# ko zgazi gladnog goluba, ne dobije nista
	var little: Little = l.get("little")
	put(l, 187.0, 5.0)
	await wait(0.8)
	ok("zgazen odleti", [little.state, l.has_artifact], ["sad", false])
	put(l, 24.0, 9.6)
	await until("Try again")
	await tap(KEY_ENTER)
	l = await level()
	p = l.player
	little = l.get("little")
	await wait(0.4)
	await shot("85-od-checkpointa")
	ok("vraca kod kolica, golub opet ceka", [floorf(p.position.x / 32), little.state], [180.0, "sit"])
	for t in l.things:                              # bez lopova, da ne smetaju proveri
		if t is Pigeon and t.position.x < 262 * 32:
			t.gone = true
	put(l, 206.4, -4.0)
	await wait(0.5)
	await shot("86-gnezdo")
	ok("kifla ide sa njom", l.get("carrying"), true)
	put(l, 188.4, 9.0)
	await wait(0.6)
	await shot("87-hranjenje")
	ok("golub jede", [little.state, l.get("carrying")], ["eat", false])
	var box: Sprite2D = l.get("box_art")
	for i in 200:
		if box.visible:
			break
		await wait(DELTA)
	await shot("88-kutija")
	ok("doneo je kutiju", [box.visible, l.has_artifact], [true, false])
	put(l, 184.4, 9.0)
	await wait(1.4)
	await shot("89-cipele")
	ok("cipele se vide izbliza", [l.has_artifact, p.control], [true, false])
	await tap(KEY_W)
	await wait(0.6)
	ok("taster sklanja sliku", p.control, true)
	var boat: Boat = l.get("boat")
	put(l, 270.0, 9.0)
	await wait(1.0)
	await shot("90-molo")
	ok("camac ceka da ona udje", boat.on, false)
	put(l, boat.position.x / 32 + 0.6, 8.4)
	await wait(2.2)
	await shot("91-camac")
	ok("camac je krenuo i nosi je", [boat.on, boat.aboard(p), boat.speed > 60.0], [true, true, true])
	put(l, 271.0, 9.0)
	await wait(1.4)
	ok("ako izadje, Petar je saceka", [boat.lost_her, boat.speed], [true, 0.0])
	boat.position.x = 351.0 * 32
	for t in l.things:
		if t is Swan:
			t.gone = true
	put(l, 351.6, 8.4)
	l.coin_count = 25
	for i in 200:
		if l.get("_scene") == "flock":
			break
		if not boat.aboard(p):
			put(l, boat.position.x / 32 + 0.6, 8.6)
		await wait(DELTA)
	await wait(2.0)
	await shot("92-jato")
	await wait(1.2)
	ok("jato uzme sve", l.coin_count, 0)
	await wait(0.6)
	await shot("93-petar-lupi-veslom")
	for i in 100:
		if l.get("_scene") == "play":
			break
		await wait(DELTA)
	await wait(0.6)
	await shot("94-boje")
	ok("novcici i boje su se vratili", [l.coin_count, l.wash.amount, p.control], [25, 1.0, true])
	for i in 200:
		if boat.arrived():
			break
		await wait(DELTA)
	ok("camac je stigao", boat.arrived(), true)
	put(l, 370.0, 9.0)
	await wait(0.6)
	await shot("95-molo")
	put(l, 384.0, 9.0)
	await wait(5.8)
	await shot("96-kraj")
	for i in 200:
		if get_tree().current_scene and not get_tree().current_scene is Level and not Wipe.busy:
			break
		await wait(DELTA)
	await wait(1.0)
	ok("4. dan je upisan sa artefaktom", [Progress.days_done, Progress.artifacts, Progress.checkpoint], [4, [1, 2, 3, 4] as Array[int], 0])
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(1.6)
	await click("Collection")
	await wait(0.6)
	await shot("97-kolekcija")


## Otvori dan n iz menija, kao da su svi pre njega predjeni.
func _open(n: int, name_at: String, from_checkpoint := false) -> Level:
	for d in n - 1:
		Progress.finish_day(d + 1, true)
	Progress.mark_seen()
	if from_checkpoint:
		Progress.reach_checkpoint(n)
	(load("res://screens/main.gd") as GDScript).set("booted", true)
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(0.6)
	await tap(KEY_ENTER)
	await wait(1.2)
	await shot(name_at + "-kartica")
	var l := await level()
	ok("ovo je %d. dan" % n, [DayCard.day, l.scene_file_path], [n, "res://days/day_%02d.tscn" % n])
	await wait(1.0)
	return l


## Izgubi, pritisne Try again i vrati nov nivo.
func _again() -> Level:
	await until("Try again")
	await tap(KEY_ENTER)
	var l := await level()
	await wait(0.4)
	return l


## Ceka da uslov bude ispunjen, najvise s sekundi.
func _till(what: String, s: float, test: Callable) -> void:
	for i in int(s / DELTA):
		if test.call():
			return
		await wait(DELTA)
	ok("ceka se: " + what, false, true)


## Posle kraja dana saceka meni i proveri sta je upisano.
func _ended(n: int) -> void:
	await _till("meni posle kraja", 16.0, func() -> bool:
		var s := get_tree().current_scene
		return s != null and not s is Level and not Wipe.busy)
	await wait(1.0)
	ok("%d. dan je upisan sa artefaktom" % n, [Progress.days_done, Progress.artifacts.has(n), Progress.checkpoint], [n, true, 0])


## Spusti je na nesto odozgo, sa malo zaleta nadole.
func _drop(p: Jovana, x: float, y: float) -> void:
	p.position = Vector2(x, y - 6.0)
	p.velocity = Vector2(0, 260)


## Sedmi deo: 5. dan. Maneken koji se krece samo iza ledja, roletna, kaput koji mora da se plati i bos.
func _run7() -> void:
	var l := await _open(5, "100")
	var p := l.player
	var doll: Doll
	for t in l.things:
		if t is Doll and not doll:
			doll = t
	ok("pre razglasa maneken samo stoji", [l.get("alive"), doll.walking], [false, false])
	put(l, 36.6, 9.0)
	await wait(0.5)
	ok("razglas ih ozivi", l.get("alive"), true)
	put(l, 38.0, 9.0)
	p.facing = -1
	await wait(0.4)
	var at := doll.position.x
	await wait(0.7)
	await shot("101-gleda-ga")
	ok("dok ga gleda, stoji", doll.position.x, at)
	p.facing = 1
	await wait(0.7)
	await shot("102-okrenuta")
	ok("kad se okrene, krene ka njoj", doll.position.x > at + 20.0, true)
	ok("boje su nestale", l.wash.amount, 0.0)
	for t in l.things:
		if t is Doll:
			t.gone = true
	var gate: Shutter = l.get("first_gate")
	put(l, 42.6, 9.0)
	await wait(0.4)
	ok("roletna je jos dole", gate.open, 0.0)
	await _till("roletna", 5.0, func() -> bool: return gate.open >= 1.0)
	await shot("103-roletna")
	put(l, 157.4, 9.0)
	await wait(0.8)
	await shot("104-foto-kabina")
	ok("checkpoint kod foto kabine", Progress.checkpoint, 5)
	l.lose()
	l = await _again()
	p = l.player
	ok("vraca kod foto kabine", floorf(p.position.x / 32), 160.0)
	for t in l.things:
		if t is Doll:
			t.gone = true
	var tag: float = (l.get("_tag") as Node2D).position.x / 32
	l.coins.clear()
	l.coin_count = 10
	put(l, tag, 9.0)
	await wait(1.0)
	await shot("105-nema-dovoljno")
	ok("bez dovoljno novcica nema kaputa", [l.has_artifact, l.coin_count], [false, 10])
	l.coin_count = 45
	await _till("kaput", 3.0, func() -> bool: return l.has_artifact)
	await wait(1.0)
	await shot("106-kaput")
	ok("kaput kosta 40", [l.coin_count, p.control], [5, false])
	await tap(KEY_W)
	await wait(0.6)
	ok("taster sklanja sliku", p.control, true)
	put(l, 282.4, 9.0)
	await _till("bos krece", 6.0, func() -> bool: return l._said.get("fight", false))
	var boss: BigDoll = l.get("boss")
	var sale: BigDoll.Sale = l.get("sale")
	put(l, (l.get("pushes")[0] as Thing).position.x / 32, 6.4)
	await wait(0.2)
	ok("dugme obori reklamu", sale.state != "up", true)
	await shot("107-bos")
	await wait(0.6)
	ok("reklama ga je pogodila", boss.hp, 2)
	put(l, 298.6, 9.0)                              # sklonjena, jer on ide da cuva dugme
	for i in 2:
		await _till("bos opet hoda", 8.0, func() -> bool: return boss.state in ["hunt", "aim"])
		for t in l.things:
			if t is Doll:
				t.gone = true
		boss.crush()
		await wait(0.3)
	await shot("108-bos-gotov")
	ok("posle tri udarca je gotov", [boss.hp, boss.state], [0, "done"])
	await wait(1.6)
	ok("boje su se vratile i prolaz je otvoren", [l.wash.amount, (l.get("boss_gate") as Shutter).open], [1.0, 1.0])
	put(l, 326.6, 1.0)
	await wait(5.4)
	await shot("109-kraj")
	await _ended(5)


## Osmi deo: 6. dan. Naocare, zvezde i ves, reflektor, sazvezdje i sova.
func _run8() -> void:
	var l := await _open(6, "110")
	var p := l.player
	await tap(KEY_W)
	ok("pre mraka nema naocara", l.get("specs"), false)
	put(l, 11.0, 9.0)
	await wait(1.4)
	await shot("111-mrak")
	await tap(KEY_W)
	await wait(0.4)
	await shot("112-naocare")
	ok("dugme ih stavi", [l.get("specs"), l.get("see")], [true, 1.0])
	put(l, 18.0, 8.4)
	await wait(0.5)
	ok("sa naocarima zvezda drzi", [p.is_on_floor(), p.position.y < 9 * 32], [true, true])
	await tap(KEY_W)
	await wait(0.4)
	ok("bez njih je nema", p.position.y > 9 * 32, true)
	l = await _again()
	p = l.player
	ok("bez checkpointa krece od pocetka", [Progress.checkpoint, p.position.x < 10 * 32], [0, true])
	put(l, 11.0, 9.0)
	await wait(1.4)
	put(l, 60.9, 5.9)
	await wait(0.6)
	await shot("113-ves")
	ok("bez naocara je ves most", [p.is_on_floor(), p.position.y < 6.4 * 32], [true, true])
	await tap(KEY_W)
	await wait(0.4)
	ok("sa naocarima je samo ves", p.position.y > 6.4 * 32, true)
	l = await _again()
	p = l.player
	put(l, 187.8, 8.0)
	await wait(0.8)
	await shot("114-basta")
	ok("checkpoint u basti", Progress.checkpoint, 6)
	l.lose()
	l = await _again()
	p = l.player
	ok("vraca u bastu sa naocarima", [floorf(p.position.x / 32), l.get("specs")], [189.0, true])
	var map: StarMap = l.get("star_map")
	put(l, 194.0, 8.0)
	await wait(0.6)
	await shot("115-zvezde")
	p.position = map.position + map.points[2] + Vector2(0, 30)
	await wait(0.1)
	ok("ne moze preko reda", map.next, 0)
	for q in map.points:
		p.position = map.position + q + Vector2(0, 30)
		p.velocity = Vector2.ZERO
		await wait(0.1)
	ok("redom daje sazvezdje", map.done, true)
	put(l, 194.0, 8.0)
	await wait(1.8)
	await shot("116-sazvezdje")
	await _till("kesa padne", 8.0, func() -> bool: return l.get("_bag") != null and (l.get("_bag") as Sprite2D).position.y > 6.5 * 32)
	put(l, 196.6, 8.0)
	await _till("pistaci", 4.0, func() -> bool: return l.has_artifact)
	await wait(0.9)
	await shot("117-pistaci")
	await tap(KEY_W)
	await wait(0.6)
	ok("taster sklanja sliku", p.control, true)
	var beam: Beam = (l.get("beams") as Array[Beam])[0]
	await shot("118-reflektori")
	ok("reflektori rade", beam.on, true)
	put(l, 278.4, 8.0)
	await _till("sova krece", 6.0, func() -> bool: return l._said.get("fight", false))
	var owl: Owl = l.get("owl")
	for i in 3:
		await _till("sova leti", 12.0, func() -> bool:
			p.position = Vector2(286 * 32, 4 * 32)       # sklonjena dok ne naleti
			p.velocity = Vector2.ZERO
			return owl.state == "fly" and absf(owl.box().get_center().x - 286 * 32) < 90.0)
		if i == 0:
			await shot("119-sova")
		_drop(p, owl.box().get_center().x, owl.box().position.y)
		await wait(0.12)
		ok("udarac %d" % (i + 1), owl.hp, 2 - i)
		if l.get("specs"):                          # posle prvog udarca se upali reflektor
			await tap(KEY_W)
	await wait(1.4)
	ok("sova je gotova i boje su tu", [owl.state, l.wash.amount], ["done", 1.0])
	put(l, 310.4, floorf(l.floor_y(310.4 * 32, 0.0) / 32))
	await wait(5.6)
	await shot("120-zora")
	await _ended(6)


## Deveti deo: 7. dan, kafic. Solje koje bacaju uvis, kafa koja raste, Petrov ventil i traka sa imenima.
func _run9() -> void:
	var l := await _open(7, "121")
	var p := l.player
	put(l, 17.0, 7.3)
	var top := 9.0
	for i in 40:
		await wait(DELTA)
		top = minf(top, p.position.y / 32)
	ok("para je baci iznad polica", top < 2.0, true)
	put(l, 48.6, 9.0)
	await wait(1.2)
	await shot("122-kafa-raste")
	var flood: Flood = l.get("flood")
	ok("kafa krene kad udje", [l.get("_scene"), flood.on], ["tower", true])
	await until("Try again")
	await shot("123-kafa")
	l = await _again()
	p = l.player
	ok("bez checkpointa krece od vrata", [Progress.checkpoint, p.position.x < 10 * 32], [0, true])
	put(l, 48.6, 9.0)
	await wait(0.4)
	put(l, 53.6, -29.4)
	await wait(1.4)
	await shot("124-petar")
	ok("Petar ceka kod ventila", l.get("petar") != null, true)
	var big: SteamCup = l.get("big_cup")
	put(l, big.position.x / 32, big.rim() / 32 - 0.2)
	await _till("velika solja", 3.0, func() -> bool: return l._said.get("launch", false))
	await wait(0.4)
	await shot("125-lansiranje")
	put(l, 67.4, -70.0)
	await wait(0.8)
	await shot("126-gore")
	ok("checkpoint na gornjem spratu", [Progress.checkpoint, l.get("_scene")], [7, "top"])
	await _cup(l, 2)
	await wait(0.5)
	await shot("127-pogresno-ime")
	ok("pogresna solja: nema kafe i traka stane", [l.has_artifact, (l.get("belt") as NameBelt).on, p.dead], [false, false, false])
	l.lose()
	l = await _again()
	p = l.player
	ok("od checkpointa je traka opet tu", [l.get("_scene"), (l.get("belt") as NameBelt).on], ["top", true])
	await _cup(l, NameBelt.RIGHT)
	await _till("latte", 5.0, func() -> bool:
		var cup: Sprite2D = l.get("_latte")
		if cup:
			p.position.x = cup.position.x + 17.0
		return l.has_artifact)
	await wait(0.9)
	await shot("128-latte")
	await tap(KEY_W)
	await wait(0.6)
	ok("taster sklanja sliku", [p.control, Progress.checkpoint], [true, 7])


## Skoci u traku kad je solja i tacno iznad nje.
func _cup(l: Level, i: int) -> void:
	var belt: NameBelt = l.get("belt")
	var p := l.player
	put(l, 82.0, -70.0)
	await wait(0.2)
	await _till("solja %d" % i, 14.0, func() -> bool: return absf(belt.position.x + belt.at(i) - 8.0 - p.position.x) < 6.0 and belt.at(i) > 20.0)
	Input.action_press("jump")
	await _till("traka", 1.0, func() -> bool: return not belt.on)
	Input.action_release("jump")
	ok("pala je prava solja", belt.hit, i)


## Deseti deo: 7. dan od stola za dvoje do kraja filma.
func _run10() -> void:
	var l := await _open(7, "130", true)
	var p := l.player
	ok("od checkpointa krece gore", [l.get("_scene"), floorf(p.position.y / 32) <= -70.0], ["top", true])
	l.take_artifact(p.position)
	put(l, 93.0, -70.0)
	await wait(4.0)
	await shot("131-sto")
	l.set("_clock", 7.3)
	await _till("bioskop", 5.0, func() -> bool: return l.get("_scene") == "lobby" and not Wipe.busy)
	await wait(0.8)
	await shot("132-foaje")
	ok("kafa ostaje u kaficu", [is_instance_valid(l.get("flood")), p.dead], [false, false])
	put(l, 121.0, 9.0)
	await wait(1.6)
	var petar: Petar = l.get("petar")
	ok("Petar ide za njom", absf(petar.position.x - p.position.x) < 120.0, true)
	put(l, 131.6, 9.0)
	await _till("sala", 5.0, func() -> bool: return l.get("_scene") == "film" and not Wipe.busy)
	await wait(2.4)
	await shot("133-projektor")
	var bird: Puppet = l.get("bird")
	put(l, bird.position.x / 32, bird.position.y / 32 - 0.2)
	await wait(0.3)
	var x := p.position.x
	await _till("senka je nosi", 5.0, func() -> bool: return bird.carries(p) and absf(p.position.x - x) > 24.0)
	await shot("134-ptica")
	ok("tajni checkpoint je upisan, a nista se ne vidi", [Progress.secret, l.hud._toast == "Checkpoint"], [true, false])
	put(l, 163.6, 9.9)
	l = await _again()
	p = l.player
	petar = l.get("petar")
	ok("u rupi se gubi, a krece od senki", [Progress.checkpoint, Progress.secret, l.get("_scene"), roundf(p.position.x / 32)], [7, true, "film", 145.0])
	ok("Petar je kod projektora, a artefakt je ostao", [petar != null and petar.position.y == 288.0, l.has_artifact], [true, true])
	await wait(1.0)
	ok("replika o senkama se ne ponavlja", l._bubbles.size(), 0)
	await shot("134b-od-senki")
	put(l, 212.0, 9.0)
	await _till("bos krece", 5.0, func() -> bool: return p.control and l.get("_scene") == "boss")
	var prof: ShadowProf = l.get("prof")
	await _till("saka je podigne", 16.0, func() -> bool:
		if prof.state in ["hold", "slam"]:           # sklonjena, pa na saku kad ostane na podu
			p.position.x = prof.hand.x + (-160.0 if prof.hand.x > 219.0 * 32 else 160.0)
		elif prof.state == "down" and prof._clock > 0.1 and p.position.y > prof.hand.y + 3.0:
			_drop(p, prof.hand.x, prof.hand.y)
		return prof.state == "top")
	await shot("135-saka")
	ok("saka je nosi do kape", [prof.aboard(p), p.position.y < 288 - 90], [true, true])
	for i in 3:
		await _till("profesor se osvesti", 4.0, func() -> bool: return prof.state in ["aim", "hold", "top", "down", "lift", "quick"])
		_drop(p, prof.position.x, prof.hat().position.y)
		await wait(0.12)
		ok("udarac %d" % (i + 1), prof.hp, 2 - i)
	await shot("136-bos-gotov")
	await _till("sedista", 9.0, func() -> bool: return l.get("_scene") == "seats" and not Wipe.busy)
	await wait(1.6)
	await shot("137-sedista")
	ok("boje su se vratile", l.wash.amount, 1.0)
	await _ended(7)
	get_tree().change_scene_to_file("res://screens/main.tscn")
	await wait(1.6)
	await click("Collection")
	await wait(0.6)
	await shot("138-kolekcija")


## Jedanaesti deo: mesec u meniju, lozinka, izbor do kog dana, sve otkljucano, pismo, pa samo prvih 6 dana.
func _run11() -> void:
	CodeScreen.code = CodeScreen.mark("1234")
	Progress.reset()
	Progress.finish_day(1, true)
	Progress.mark_seen()
	await until("Continue")
	await wait(0.6)
	await _moon()
	await shot("140-lozinka")
	for d: String in ["1", "2", "3", "3"]:
		await click(d)
	await wait(0.2)
	await shot("141-pogresna")
	ok("pogresna ne otkljucava", Progress.days_done, 1)
	await wait(0.8)
	await click("9")
	await click("Del")
	for d: String in ["1", "2", "3", "4"]:
		await click(d)
	await wait(0.6)
	await shot("141b-izbor")
	ok("lozinka sama nista ne otkljucava", [get_tree().current_scene.get("screen") is UnlockScreen, Progress.days_done, label()], [true, 1, "1"])
	await click("13")
	await wait(2.0)
	await shot("142-otkljucano")
	ok("sve je otkljucano", [Progress.letter_unlocked(), label()], [true, "Read letters"])
	await tap(KEY_ENTER)
	await wait(1.0)
	await shot("143-pismo")
	var letter := get_tree().current_scene.get("screen") as LetterScreen
	ok("pismo se otvara", letter != null, true)
	if letter and letter._volume:                # bez pesme (cist repo) nema ni jacine
		await _letter_volume(letter)
	if letter and letter._other:
		await _second_letter(letter)
	await tap(KEY_ESCAPE)
	await wait(0.4)
	await _moon()
	for k: Key in [KEY_1, KEY_2, KEY_3, KEY_4]:
		await tap(k)
	await wait(0.6)
	ok("nudi dokle se stiglo", label(), "13")
	await click("Back")
	await wait(0.4)
	ok("Back ne menja nista", [get_tree().current_scene.get("screen"), Progress.days_done, label()], [null, 13, "Read letters"])
	await _moon()
	for k: Key in [KEY_1, KEY_2, KEY_3, KEY_4]:
		await tap(k)
	await wait(0.4)
	for want: Array in [[KEY_1, "1"], [KEY_2, "12"], [KEY_6, "6"]]:
		await tap(want[0])
		ok("ukucan broj: %s" % want[1], label(), want[1])
	await shot("143d-ukucano")
	await tap(KEY_ENTER)
	await wait(2.0)
	await shot("144-do-sestog")
	ok("otkljucano je samo prvih 6", [Progress.days_done, Progress.artifacts.size(), label()], [6, 6, "Continue"])


## Dugme vodi na drugo pismo i nazad: menjaju se tekst i pesma, a krece se od pocetka.
func _second_letter(letter: LetterScreen) -> void:
	var first := letter._lines
	letter._move(30.0)
	await click("Letter 2")
	await wait(0.5)
	ok("drugo pismo", [letter._which, letter._other.label, letter._lines != first, letter._scroll, letter._player.playing], [1, "Letter 1", true, 0.0, true])
	ok("svoja pesma", letter._player.stream.resource_path, LetterScreen.LETTERS[1].song)
	await shot("143e-drugo-pismo")
	letter._player.seek(letter._times[40] + 0.05)
	await wait(0.1)
	ok("istice rec koja se peva", [letter._lit, letter._word >= 40], [true, true])
	await wait(1.5)
	await shot("143f-drugo-pismo-peva")
	await click("Letter 1")
	await wait(0.3)
	ok("nazad na prvo", [letter._which, letter._other.label, letter._lines == first, letter._player.playing], [0, "Letter 2", true, true])
	letter._first.focus_quietly()
	letter._player.seek(letter._player.stream.get_length() - 0.2)
	await wait(1.0)
	ok("posle prve pesme je izabrano drugo pismo", label(), "Letter 2")


## Jacina pesme: strelice, klik na crticu, prevlacenje i zvucnik. Nista od toga ne pomera tekst.
func _letter_volume(letter: LetterScreen) -> void:
	var v := letter._volume
	Settings.set_music(7)
	await tap(KEY_LEFT)
	await tap(KEY_A)
	ok("strelica stisa", Settings.music, 5)
	await tap(KEY_RIGHT)
	ok("strelica pojaca", Settings.music, 6)
	await _press_at(v, VolumeBar.BARS + 1.5 * VolumeBar.PITCH, true)
	ok("klik na drugu crticu", Settings.music, 2)
	await shot("143b-stisano")
	await _press_at(v, VolumeBar.BARS + 8.5 * VolumeBar.PITCH, true, 40.0)
	ok("prevlacenje", Settings.music, 9)
	await _press_at(v, VolumeBar.BARS + 8.5 * VolumeBar.PITCH, false, 40.0)
	ok("tekst se nije pomerio", [letter._scroll, letter._hands_off, v.held], [0.0, 0.0, false])
	for want: int in [0, 9]:
		await _press_at(v, 4.0, true)
		await _press_at(v, 4.0, false)
		ok("zvucnik: %d" % want, [Settings.music, AudioServer.is_bus_mute(AudioServer.get_bus_index("Music"))], [want, want == 0])
		if want == 0:
			await shot("143c-bez-zvuka")
	ok("pesma svira i dalje", letter._player.playing, true)
	Settings.set_music(7)


## Mis na jacinu: x je od leve ivice, down pritisne (ili samo prevuce ako je vec pritisnut), dy ga pomeri van nje.
func _press_at(v: VolumeBar, x: float, down: bool, dy := 0.0) -> void:
	var at := get_tree().root.get_final_transform() * (v.global_position + Vector2(x, v.size.y / 2 + dy))
	var e: InputEventMouse = InputEventMouseMotion.new() if down and v.held else InputEventMouseButton.new()
	e.position = at
	e.global_position = at
	if e is InputEventMouseButton:
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
	else:
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		e.relative = Vector2(0, 30)
	Input.parse_input_event(e)
	await wait(0.1)


func _moon() -> void:
	var main: Control = get_tree().current_scene
	var at: Vector2 = get_tree().root.get_final_transform() * (main.get("menu").global_position + Vector2(282, 70))
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		Input.parse_input_event(e)
		await wait(DELTA)
	await wait(0.5)
	ok("mesec otvara lozinku", main.get("screen") is CodeScreen, true)


#region dan8
## Dvanaesti deo: 8. dan, san o oblacima. Plast, mek oblak, ovca, kravica na balonu, beg od oluje i kisa.
func _run12() -> void:
	var l := await _open(8, "150")
	var p := l.player
	await shot("151-oblak")
	put(l, 39.0, 7.0)
	var puff: SoftCloud
	for t in l.things:
		if t is SoftCloud and absf(t.position.x - 39.0 * 32) < 60.0:
			puff = t
	await wait(0.3)
	ok("mek oblak je prvo drzi", [p.is_on_floor(), puff.solid()], [true, true])
	put(l, 50.0, 7.5)
	await wait(1.2)
	await shot("152-profesor")
	await _till("profesor oduva boje", 8.0, func() -> bool: return p.control and l.wash.amount == 0.0)
	put(l, 57.0, 2.0)
	Input.action_press("jump")
	await wait(0.6)
	ok("dok drzi skok, lebdi", [p.gliding, p.velocity.y <= Jovana.GLIDE + 1.0], [true, true])
	await shot("153-lebdi")
	put(l, 89.8, 6.0)
	await wait(0.8)
	ok("vetar je dize", p.velocity.y < -150.0, true)
	await shot("154-vetar")
	Input.action_release("jump")
	await wait(0.4)
	ok("kad pusti, pada", p.velocity.y > 300.0, true)
	l = await _again()
	p = l.player
	ok("bez checkpointa krece od pocetka", [Progress.checkpoint, p.position.x < 10 * 32], [0, true])
	l._said["professor"] = true                   # u proveri se preskace susret sa profesorom
	var flock: Array = l.get("sheep")
	put(l, 142.9, -4.0)
	await wait(0.3)
	_drop(p, flock[1].position.x, flock[1].box().position.y)
	await wait(0.2)
	ok("ovca je odbaci uvis", p.velocity.y < -350.0, true)
	await shot("155-ovca")
	put(l, 175.0, 2.0)
	await wait(0.8)
	await shot("156-krevet")
	ok("checkpoint kod kreveta", Progress.checkpoint, 8)
	l.lose()
	l = await _again()
	p = l.player
	ok("vraca kod kreveta", floorf(p.position.x / 32), 176.0)
	var cow: Cow = l.get("cow")
	put(l, 187.0, 2.0)
	await _till("vetar odnese kravicu", 3.0, func() -> bool: return cow.state == "fly")
	await wait(0.6)
	await shot("157-kravica")
	await _till("kravica odleti i vrati se", 24.0, func() -> bool:
		put(l, 177.0, 2.0)
		return cow.state == "tied")
	put(l, 187.0, 2.0)
	await _till("opet beze", 3.0, func() -> bool: return cow.state == "fly")
	p.position = cow.position
	await _till("uhvacena", 2.0, func() -> bool: return l.has_artifact)
	await wait(0.9)
	await shot("158-uhvacena")
	await tap(KEY_W)
	await wait(0.6)
	ok("taster sklanja sliku", p.control, true)
	put(l, 218.4, 2.0)
	await wait(0.9)
	await shot("159-munje")
	put(l, 278.4, -5.0)
	await wait(1.6)
	await shot("160-oluja")
	await _till("oluja krece", 4.0, func() -> bool: return l.get("_scene") == "chase")
	await until("Try again")
	l = await _again()
	p = l.player
	ok("ko stoji, oluja ga stigne, a vraca pred oluju sa kravicom", [Progress.checkpoint, l.has_artifact, floorf(p.position.x / 32)], [8, true, 276.0])
	put(l, 278.4, -5.0)
	await _till("oluja krece opet", 5.0, func() -> bool: return l.get("_scene") == "chase")
	put(l, 359.6, -9.5)
	await _till("poslednji oblak", 2.0, func() -> bool: return l.get("_scene") == "edge")
	await wait(1.4)
	await shot("161-poslednji-oblak")
	await _till("curi", 8.0, func() -> bool: return l._said.get("leak", false))
	await wait(0.8)
	await shot("162-curi")
	await _till("pada", 6.0, func() -> bool: return l.get("_scene") == "fall")
	await wait(1.6)
	await shot("163-pada")
	ok("boje su se vratile", [l.wash.amount > 0.5, p.gliding], [true, true])
	await _till("ulica", 8.0, func() -> bool: return l.get("_scene") == "home" and p.is_on_floor())
	await wait(1.0)
	await shot("164-kisa")
	await _ended(8)
#endregion


#region dan9
## Trinaesti deo: 9. dan, poplavljena ulica. Kuka i sal, talas, vunena nit, brod, Profesor pod kisobranom i mraz.
func _run13() -> void:
	var l := await _open(9, "170")
	var p := l.player
	await shot("171-kisa")
	var hooks: Array = l.get("hooks")
	await _grab(l, hooks[0])
	ok("sal se zakacio", p.rope, hooks[0])
	await wait(0.3)
	await shot("172-ljulja-se")
	Input.action_press("jump")
	var up := [0.0]
	await _till("skok je pusta", 1.0, func() -> bool:
		up[0] = p.velocity.y
		return p.rope == null)
	Input.action_release("jump")
	ok("skok je pusta uvis", up[0] < 0.0, true)
	put(l, 58.0, 9.0)
	await wait(2.0)
	await shot("173-profesor")
	await _till("profesor spere boje", 8.0, func() -> bool: return p.control and l.wash.amount == 0.0)
	put(l, 72.0, 9.0)
	var surge: Surge
	for t in l.things:
		if t is Surge:
			surge = t
	await _till("kombi naidje", 6.0, func() -> bool: return surge.running() and surge._x < p.position.x + 200.0)
	await shot("174-talas")
	l = await _again()
	p = l.player
	ok("talas kosta zivot, bez checkpointa ide ispocetka", [Progress.checkpoint, p.position.x < 10 * 32], [0, true])
	l._said["professor"] = true
	put(l, 105.5, 4.0)
	await shot("175-sahtovi")
	put(l, 138.0, 9.0)
	await wait(0.8)
	ok("checkpoint na stajalistu", Progress.checkpoint, 9)
	put(l, 143.0, 9.0)
	await wait(0.9)
	await shot("176-baka")
	l.lose()
	l = await _again()
	p = l.player
	ok("vraca na stajaliste", floorf(p.position.x / 32), 138.0)
	var yarn: Yarn = l.get("yarn")
	for i in 3:
		await _grab(l, yarn.hooks[i])
	ok("tri kuke na niti", yarn.got, 3)
	await shot("177-nit")
	p.leave_rope(Vector2.ZERO)
	put(l, 172.0, 9.0)
	await wait(0.4)
	ok("na zemlji nit pukne", [yarn.got, yarn.done], [0, false])
	for i in 6:
		await _grab(l, yarn.hooks[i])
	ok("cela nit", yarn.done, true)
	p.leave_rope(Vector2.ZERO)
	put(l, 193.4, 9.0)
	await _till("baka uplete sal", 10.0, func() -> bool: return l.has_artifact)
	await wait(0.9)
	await shot("178-sal")
	await tap(KEY_W)
	await wait(0.6)
	ok("taster sklanja sliku", p.control, true)
	put(l, 208.0, 9.0)
	await wait(0.5)
	await shot("179-kisobran")
	for t in l.things:
		if t is Brolly:
			t.gone = true
	put(l, 271.6, 8.7)
	await wait(1.6)
	await shot("180-brod")
	ok("brod je vozi", [(l.get("boat") as PaperBoat).riding, p.position.x > 273.0 * 32], [true, true])
	var hidden: Leaper = null
	for t in l.things:
		if t is Leaper and hidden == null:
			hidden = t
	hidden.position.x = (l.get("boat") as PaperBoat).position.x + 30.0
	hidden._clock = Leaper.AIR + hidden.rest - 0.05
	await wait(0.3)
	ok("zaba ne iskace kroz brod", hidden._clock >= Leaper.AIR, true)
	put(l, 309.4, 9.0)
	await wait(1.4)
	await shot("181-bos")
	await _till("bos krece", 6.0, func() -> bool: return l.get("_scene") == "boss")
	var prof: RainProf = l.get("prof")
	for i in 3:
		await _till("kisobran je mekan", 9.0, func() -> bool:
			p.position = Vector2(307.4 * 32, 60)         # sklonjena od kapi i talasa
			p.velocity = Vector2.ZERO
			return prof.soft())
		if i == 1:
			await shot("182-udaren")
		_drop(p, prof.position.x, prof.position.y)
		await wait(0.12)
		ok("udarac %d" % (i + 1), prof.hp, 2 - i)
	await wait(1.0)
	await shot("183-izvrnut")
	await _till("mraz", 9.0, func() -> bool: return l._said.get("last", false))
	await wait(0.6)
	await shot("184-mraz")
	ok("boje su se vratile i kise nema", [l.wash.amount, (l.get("rain") as Rain).amount], [1.0, 0.0])
	await _ended(9)


## Dovede je ispod kuke i pritisne skok.
func _grab(l: Level, h: Hook) -> void:
	var p := l.player
	if p.rope:
		p.leave_rope(Vector2.ZERO)
	p.control = true
	h._cool = 0.0
	put(l, h.position.x / 32 - 1.0, (h.position.y + 140.0) / 32)
	Input.action_release("jump")
	await get_tree().physics_frame
	Input.action_press("jump")
	await _till("kuka", 1.0, func() -> bool: return p.rope == h)
	Input.action_release("jump")
#endregion


#region dan10
## Cetrnaesti deo: 10. dan, klizanje. Tanak led, rolba, zajednicki skok i karte, pukotina, bezanje i vece na ledu.
func _run14() -> void:
	var l := await _open(10, "190")
	var p := l.player
	var petar: Skater = l.get("petar")
	var rolba: Rolba = l.get("rolba")
	await wait(0.6)
	await shot("191-led")
	await _till("Petar krene za njom", 8.0, func() -> bool: return petar.follow)
	ok("klizaljke su na nogama", [p.skates, p.top], [true, 290.0])
	put(l, 88.0, 8.9)
	p.position.x = 90.1 * 32
	await wait(0.3)
	await shot("192-tanak-led")
	await _till("led pukne pod njom", 3.0, func() -> bool: return p.position.y > 9.6 * 32)
	l = await _again()
	p = l.player
	petar = l.get("petar")
	rolba = l.get("rolba")
	ok("bez checkpointa ispocetka, Petar je vec tu", [Progress.checkpoint, petar.follow], [0, true])
	put(l, 116.0, 9.0)
	await wait(1.4)
	await shot("193-profesor")
	await _till("posoli boje", 8.0, func() -> bool: return p.control and l.wash.amount == 0.0)
	await shot("194-sivo")
	await _till("rolba ode", 5.0, func() -> bool: return rolba.state == "hide")
	put(l, 141.4, 7.6)
	await wait(0.35)
	await shot("195-sneska")
	put(l, 205.0, 9.0)
	await wait(0.9)
	ok("checkpoint kod kucice", [Progress.checkpoint, Progress.secret], [10, false])
	await shot("196-kakao")
	put(l, 222.0, 9.0)
	await wait(0.8)
	ok("prvi put je zaustavi", [l._said.get("surprise", false), p.control], [true, false])
	await shot("196b-iznenadjenje")
	await _till("Petar broji", 9.0, func() -> bool: return l.get("_duo") == "count" and float(l.get("_duo_clock")) > 0.7)
	await shot("197-broji")
	await _till("skocio je sam", 6.0, func() -> bool: return l.get("_duo") == "rest")
	ok("sam skok se ne racuna", l.get("_done"), 0)
	for i in 3:
		for step in 600:                            # na korak tacno, i kad je racunar zauzet
			if l.get("_duo") == "count" and float(l.get("_duo_clock")) >= float(l.get("_duo_wait")) - 0.05:
				break
			await get_tree().physics_frame
		Input.action_press("jump")
		await wait(0.2)
		if i == 1:
			await shot("198-zajedno")
		Input.action_release("jump")
		await _till("priznat skok %d" % i, 3.0, func() -> bool: return l.get("_done") == i + 1)
	await _till("karte", 8.0, func() -> bool: return l.has_artifact)
	await wait(0.9)
	await shot("199-karte")
	await tap(KEY_W)
	await _till("nastavlja se", 8.0, func() -> bool: return p.control)
	put(l, 243.9, 9.0)
	await _till("Petar je vrti", 9.0, func() -> bool: return petar.spin and petar._rate > 7.0)
	await _spin(petar, false)
	await wait(0.3)
	ok("lose pusti: ostaje na istoj strani", p.position.x < 247.5 * 32, true)
	await _till("opet je vrti", 9.0, func() -> bool: return petar.spin and petar._rate > 7.0)
	await _till("strelica", 3.0, func() -> bool: return petar.good())
	await shot("200-okretanje")
	await _spin(petar, true)
	await wait(0.35)
	await shot("201-leti")
	await _till("preko pukotine je", 4.0, func() -> bool: return p.is_on_floor() and p.position.x > 257.0 * 32)
	await wait(3.4)
	await shot("202-okolo")
	put(l, 262.4, 9.0)
	await wait(0.5)
	await shot("203-ledenice")
	put(l, 310.0, 9.0)
	await _till("rolba stize", 5.0, func() -> bool: return rolba.position.x > p.position.x - 320.0)
	await shot("204-rolba")
	ok("tajni checkpoint pred bezanje", [Progress.checkpoint, Progress.secret], [10, true])
	await _till("rolba je gazi", 6.0, func() -> bool: return p.dead)
	l = await _again()
	p = l.player
	petar = l.get("petar")
	rolba = l.get("rolba")
	ok("vraca pred bezanje", floorf(p.position.x / 32), 308.0)
	put(l, 310.0, 9.0)
	await wait(0.5)
	put(l, 433.4, 9.0)
	await _till("druga pukotina", 9.0, func() -> bool: return petar.spin and petar._rate > 7.0)
	ok("rolba stoji i ceka", rolba.speed, 0.0)
	await shot("205-tvoja-ruka")
	await _spin(petar, true)
	await _till("rolba propadne", 6.0, func() -> bool: return rolba.state == "sunk")
	await wait(0.5)
	await shot("206-propala")
	await _till("Petar je presao", 8.0, func() -> bool: return petar.position.x > 451.0 * 32)
	await wait(0.6)
	await shot("207-most")
	await _till("za ruke", 6.0, func() -> bool: return petar.holding)
	await wait(1.6)
	await shot("208-za-ruke")
	await _till("Petar odgovara", 5.0, func() -> bool: return l._said.get("keep", false))
	await wait(0.5)
	await shot("208b-odgovor")
	ok("boje su se vratile", l.wash.amount, 1.0)
	await _till("svetla", 9.0, func() -> bool: return l._said.get("park", false))
	await wait(0.5)
	await shot("209-tocak")
	await _ended(10)


## Pusti Petrovu ruku: kad strelica kaze da (good), ili namerno na pogresnu stranu.
func _spin(petar: Skater, well: bool) -> void:
	for step in 240:
		if petar.good() == well and (cos(petar._phi) > 0.5 if well else cos(petar._phi) < -0.5):
			break
		await get_tree().physics_frame
	Input.action_press("jump")
	await wait(0.06)
	Input.action_release("jump")
#endregion


#region dan11
## Petnaesti deo: 11. dan, luna park. Klovn na opruzi, autici, Profesor, tocak, rolerkoster, aparat, patke, snagator i ringispil.
func _run15() -> void:
	var l := await _open(11, "210")
	var p := l.player
	await wait(0.6)
	await shot("211-kapija")
	put(l, 22.0, 9.0)
	var jack: Jack
	for t in l.things:
		if t is Jack and absf(t.position.x - 25.0 * 32) < 4.0:
			jack = t
	await _till("kutija je zatvorena", 8.0, func() -> bool: return jack._clock > 0.2 and jack._clock < 0.8)
	put(l, 25.0, 9.0 - 30.0 / 32)
	await _till("kutija je odbaci uvis", 9.0, func() -> bool: return p.velocity.y < -500.0)
	await wait(0.1)
	await shot("212-klovn")
	put(l, 68.7, 9.4)
	await _till("pod arene je pod strujom", 3.0, func() -> bool: return p.dead)
	l = await _again()
	p = l.player
	ok("bez checkpointa ispocetka", Progress.checkpoint, 0)
	for t in l.things:
		if t is Dodgem and (t as Dodgem).kind == 1:
			put(l, t.position.x / 32, 10.4 - 41.0 / 32)
	await wait(0.5)
	await shot("213-autici")
	ok("na krovu autica je bezbedno", [p.is_on_floor(), p.dead], [true, false])
	put(l, 95.0, 9.0)
	await wait(1.6)
	await shot("214-profesor")
	await _till("uzeo je sve boje", 8.0, func() -> bool: return p.control and l.wash.amount == 0.0)
	await shot("215-sivo")
	var wheel: Ferris = l.get("ferris")
	for i in wheel.count:                           # na korpu koja se penje desnom stranom
		var h := wheel.hub(i)
		if h.x > 60.0 and h.y > 30.0:
			put(l, (wheel.position.x + h.x) / 32, (wheel.position.y + h.y + Ferris.SEAT - 2.0) / 32)
			break
	await wait(0.7)
	ok("stoji na korpi", p.is_on_floor(), true)
	await shot("216-tocak")
	put(l, 131.6, 0.0)
	await wait(0.9)
	ok("checkpoint na stanici", [Progress.checkpoint, Progress.secret], [11, false])
	await shot("217-stanica")
	var cart: Coaster = l.get("coaster")
	put(l, 142.5, 0.0)
	await _till("vagoncic je krenuo", 4.0, func() -> bool: return cart.riding)
	await _till("bez skoka pada u rupu", 12.0, func() -> bool: return p.dead)
	l = await _again()
	p = l.player
	cart = l.get("coaster")
	ok("vraca na stanicu", floorf(p.position.x / 32), 131.0)
	put(l, 142.5, 0.0)
	await _till("opet je krenuo", 4.0, func() -> bool: return cart.riding)
	await _ride(cart)
	ok("rolerkoster je predjen", [p.dead, p.control, cart.riding], [false, true, false])
	await _till("nesto boja se vratilo", 4.0, func() -> bool: return l.wash.amount > 0.6)
	# aparat: prvo izgubi, pa obori rekord
	for won: bool in [false, true]:
		put(l, 229.0, 9.0)
		await wait(0.3)
		if not won:
			await shot("219-aparat")
		await tap(KEY_W)
		await wait(0.4)
		var g: ArcadeGame = l.get("game")
		ok("mala igra je otvorena", [g != null, p.control], [true, false])
		if not won:
			await shot("220-pravila")
		await _till("igra traje", 4.0, func() -> bool: return g.state == "play")
		if not won:
			await wait(4.0)
			await shot("221-kapi")
		g.score = ArcadeGame.RECORD + 15 if won else ArcadeGame.RECORD
		g._drops.clear()                            # da u poslednjem trenutku ne uhvati jos jednu kap
		g.left = 0.2
		await wait(0.6)
		if won:
			await shot("222-rekord")
		if not won:
			await _till("nerešeno nije rekord, moze ponovo", 6.0, func() -> bool: return p.control and l.get("game") == null)
			ok("jos nema artefakta", l.has_artifact, false)
	await _till("dzojstik", 9.0, func() -> bool: return l.has_artifact)
	await wait(0.9)
	await shot("223-dzojstik")
	await tap(KEY_W)
	await _till("nastavlja se", 8.0, func() -> bool: return p.control)
	var row: DuckRow
	for t in l.things:
		if t is DuckRow:
			row = t
	for i in row._bodies.size():
		if row.up(i) and row.duck_x(i) > 254.0 * 32:
			put(l, row.duck_x(i) / 32, 8.9)
			break
	await wait(0.6)
	await shot("224-patke")
	await _till("patka na kojoj stoji biva oborena", 4.0, func() -> bool: return not row._down.is_empty())
	put(l, 273.2, 8.0)
	await _till("snagator", 4.0, func() -> bool: return p.velocity.y < -700.0)
	await wait(0.35)
	await shot("225-snagator")
	# ringispil
	put(l, 302.6, 9.0)
	await _till("tajni checkpoint pred ringispil", 3.0, func() -> bool: return Progress.secret)
	await wait(1.0)
	await shot("226-ringispil")
	var c: Carousel = l.get("carousel")
	await _till("pocinje", 6.0, func() -> bool: return c.state == "ride")
	p.position = c.position + Vector2(-230, -1)
	l.add_thing(FairBall.new(p.position + Vector2(0, -60), Vector2.ZERO, c.position.y))
	await _till("lopta je pogodi", 4.0, func() -> bool: return p.dead)
	l = await _again()
	p = l.player
	c = l.get("carousel")
	ok("vraca pred ringispil", floorf(p.position.x / 32), 301.0)
	put(l, 302.6, 9.0)
	await _till("pocinje opet", 8.0, func() -> bool: return c.state == "ride")
	for left: int in [2, 1, 0]:
		for step in 1800:                           # ceka da Profesor dodje napred
			if c.state == "ride" and c.depth(0) > 0.45:
				break
			p.position = c.position + Vector2(-250, -1)
			p.velocity = Vector2.ZERO
			for t in l.things:
				if t is FairBall:
					t.gone = true
			await get_tree().physics_frame
		p.position = c.head() + Vector2(0, -50)
		p.velocity = Vector2(0, 200)
		await _till("udarac, ostaje %d" % left, 3.0, func() -> bool: return c.hp == left)
		await wait(0.25)
		await shot("%d-udarac" % (229 - left))
	await wait(1.0)
	await shot("230-leti")
	await _till("boje i vatromet", 8.0, func() -> bool: return l.wash.amount == 1.0)
	await shot("231-vatromet")
	await _till("pozivnica", 9.0, func() -> bool: return l._said.get("card_says", false))
	await wait(0.5)
	await shot("232-pozivnica")
	await _ended(11)


## Provozaj vagoncic do kraja pruge, skacuci na vreme.
func _ride(c: Coaster) -> void:
	var rest := 0
	var seen := false
	for step in 2400:
		if not c.riding:
			return
		rest -= 1
		if rest == 10:
			Input.action_release("jump")
		if rest <= 0 and not c._air:
			for h in c.holes:
				if c.position.x < h.x and h.x - c.position.x < 26.0:
					rest = 12
			for b in c.bars:
				if c.position.x < b and b - c.position.x < 92.0:
					rest = 12
			if rest == 12:
				Input.action_press("jump")
		if c._air and not seen and c.position.x > 183.0 * 32:
			seen = true
			await shot("218-rolerkoster")
		await get_tree().physics_frame
#endregion


#region dan12
## Sesnaesti deo: 12. dan, galerija. Laser i oklop, skica sa gumicom, viseca umetnost i mrlje u bojama.
func _run16() -> void:
	var l := await _open(12, "233")
	var p := l.player
	await wait(0.6)
	await shot("234-sala")
	ok("sala je siva", l.wash.amount, 0.0)
	put(l, 27.2, 9.0)
	await _till("laser je pogodi", 4.0, func() -> bool: return p.dead)
	l = await _again()
	p = l.player
	ok("bez checkpointa ispocetka", Progress.checkpoint, 0)
	put(l, 23.9, 9.0)
	await wait(0.5)
	await shot("235-oklop")
	await _till("helebarda je pogodi", 3.0, func() -> bool: return p.dead)
	l = await _again()
	p = l.player
	# skica: ko stoji, njega gumica stigne, ali se tu ne gine
	put(l, 36.6, 9.0)
	await wait(0.8)
	await shot("236-ram")
	await tap(KEY_W)
	await _till("u skici je", 4.0, func() -> bool: return p.position.x > 200.0 * 32 and p.control)
	ok("u slici ima boja", l.wash.amount, 1.0)
	var path: PencilPath = l.get("path")
	p.position = Vector2(207.0 * 32, 430)           # pad dok se zavesa jos otvara ne sme da zaglavi igru
	await _till("ispala je odmah", 4.0, func() -> bool: return p.position.x < 100.0 * 32 and p.control and not Wipe.busy)
	await wait(0.2)
	await tap(KEY_W)
	await _till("vratila se u skicu", 4.0, func() -> bool: return p.position.x > 200.0 * 32 and p.control and not Wipe.busy)
	path.running = true
	await wait(0.5)
	p.position = Vector2(path.spans[0].x + 60.0, path.spans[0].z - 1.0)
	await wait(0.5)
	await shot("237-olovka")
	path.rubber = path.spans[0].x - 30.0
	await wait(0.5)
	await shot("238-gumica")
	await _till("platforma je obrisana pa ispadne iz slike", 8.0, func() -> bool: return p.position.x < 100.0 * 32 and p.control)
	ok("iz slike se ispada bez gubitka zivota", [p.dead, l.wash.amount, l.get("solved").has("sketch")], [false, 0.0, false])
	await wait(0.8)
	await shot("239-ispala")
	await _till("zavesa otvorena", 2.0, func() -> bool: return not Wipe.busy)
	await tap(KEY_W)
	await _till("opet u skici", 4.0, func() -> bool: return p.position.x > 200.0 * 32 and p.control)
	ok("papir je opet prazan", path.running, false)
	put(l, 269.4, 9.0)
	await wait(0.3)
	await shot("240-kugla")
	await _till("prva kugla", 4.0, func() -> bool:
		p.position.x += 1.5
		return l.get("solved").has("sketch"))
	await _till("vratila se u salu", 4.0, func() -> bool: return Progress.checkpoint == 12)
	await wait(1.2)
	ok("deo boja je u sali", roundi(l.wash.amount * 100), 35)
	await shot("241-prva")
	# viseca umetnost
	for t in l.things:
		if t is HangingArt and absf(t.position.x - 57.4 * 32) < 60.0:
			put(l, t.position.x / 32, t.position.y / 32 - 0.05)
	await wait(0.6)
	ok("stoji na visecoj ploci", p.is_on_floor(), true)
	await shot("242-ploca")
	put(l, 52.0, 10.5)
	await _till("rupa u sali", 3.0, func() -> bool: return p.dead)
	l = await _again()
	p = l.player
	ok("vraca iza skice", [floorf(p.position.x / 32), roundi(l.wash.amount * 100)], [43.0, 35])
	# akvarel
	put(l, 81.0, 9.0)
	await wait(0.4)
	await tap(KEY_W)
	await _till("u akvarelu je", 4.0, func() -> bool: return p.position.x > 288.0 * 32 and p.control)
	var coat: WetPaint = l.get("coat")
	put(l, 295.2, 9.0)
	await wait(0.3)
	ok("crvena", coat.colour, 0)
	put(l, 300.8, 8.1)
	await wait(0.3)
	ok("crvena stoji na crvenoj mrlji", p.is_on_floor(), true)
	await shot("243-crvena")
	put(l, 323.8, 8.0)
	await _till("crvena propada kroz plavu i ispada", 4.0, func() -> bool: return p.position.x < 100.0 * 32 and p.control)
	ok("u sali vise nije obojena", [coat.colour, p.modulate], [-1, Color.WHITE])
	await _till("zavesa otvorena", 2.0, func() -> bool: return not Wipe.busy)
	await wait(0.2)
	await tap(KEY_W)
	await _till("opet u akvarelu", 4.0, func() -> bool: return p.position.x > 288.0 * 32 and p.control)
	put(l, 341.8, 9.0)
	await wait(0.3)
	await shot("244-zuta")
	put(l, 344.8, 9.0)
	await wait(0.3)
	ok("zuta i plava daju zelenu", coat.colour, 4)
	put(l, 338.1, 9.0)
	await wait(0.3)
	ok("cista voda ispira", coat.colour, -1)
	put(l, 367.6, 9.0)
	await wait(0.3)
	put(l, 373.6, 9.0)
	await wait(0.3)
	ok("crvena i plava daju ljubicastu", coat.colour, 5)
	put(l, 378.6, 8.0)
	await wait(0.3)
	ok("ljubicasta nosi", p.is_on_floor(), true)
	await shot("245-ljubicasta")
	put(l, 389.0, 9.0)
	await _till("druga kugla", 4.0, func() -> bool:
		p.position.x += 1.5
		return l.get("solved").has("water"))
	await _till("opet u sali", 4.0, func() -> bool: return p.position.x < 100.0 * 32 and p.control)
	await wait(1.6)
	ok("jos boja", roundi(l.wash.amount * 100), 65)
	await shot("246-druga")


## Sedamnaesti deo: 12. dan, drugi put. Dama i njena slagalica, pa Profesorov portret.
func _run17() -> void:
	var l := await _open(12, "246b", true)
	var p := l.player
	ok("posle skice", [floorf(p.position.x / 32), roundi(l.wash.amount * 100)], [43.0, 35])
	put(l, 80.0, 9.0)                               # akvarel je proveren u proslom delu
	await wait(0.3)
	l.call("_mark", "water")
	await wait(0.3)
	put(l, 94.6, 9.0)
	await wait(2.2)
	await shot("247-dama")
	put(l, 95.5, 9.0)
	await wait(0.2)
	await tap(KEY_W)
	await _till("u njenoj je slici", 4.0, func() -> bool: return p.position.x > 400.0 * 32 and p.control)
	await wait(0.5)
	await shot("248-stafelaj")
	put(l, 414.0, 9.0)
	await _till("pod puca pa ispadne", 6.0, func() -> bool: return p.position.x < 200.0 * 32 and p.control)
	ok("Dama jos ceka", [l.get("solved").has("oil"), l.has_artifact], [false, false])
	await _till("zavesa otvorena", 2.0, func() -> bool: return not Wipe.busy)
	await wait(0.2)
	await tap(KEY_W)
	await _till("ponovo u slici", 4.0, func() -> bool: return p.position.x > 400.0 * 32 and p.control)
	for at: Vector2 in [Vector2(409.0, 9.0), Vector2(411.8, 4.1), Vector2(431.0, 9.0), Vector2(428.2, 4.1)]:
		put(l, at.x, at.y)
		await wait(0.35)
	ok("sva cetiri komada", [l.get("pieces"), l.get("easel").open], [4, true])
	put(l, 420.0, 9.0)
	await wait(1.3)
	await shot("249-komadi")
	await tap(KEY_W)
	await wait(0.6)
	var z: PortraitPuzzle = l.get("puzzle")
	ok("slagalica je otvorena", [z != null, p.control], [true, false])
	await shot("250-slagalica")
	await tap(KEY_SPACE)
	await wait(0.1)
	ok("skok okrece deo", z.turns[0], 2)
	await tap(KEY_D)
	await tap(KEY_S)
	await wait(0.1)
	ok("strelice biraju", z.at, 4)
	for i in 9:
		z.turns[i] = 0
	z.turns[4] = 3
	await tap(KEY_SPACE)
	await wait(0.5)
	await shot("251-slozena")
	await _till("prsten", 14.0, func() -> bool: return l.has_artifact)
	await wait(0.9)
	await shot("252-prsten")
	await tap(KEY_W)
	await _till("vraca se u salu", 8.0, func() -> bool: return p.position.x < 200.0 * 32 and p.control)
	await wait(1.4)
	await shot("253-hvala")
	# Profesorov portret
	put(l, 110.0, 9.0)
	await _till("tajni checkpoint pred portretom", 3.0, func() -> bool: return Progress.secret)
	put(l, 114.2, 9.0)
	await wait(1.4)
	await shot("254-portret")
	var b: FrameBoss = l.get("boss")
	await _till("pocinje", 9.0, func() -> bool: return b.state == "rattle")
	l.add_thing(PaintBlob.new(p.position + Vector2(0, -80), Vector2.ZERO, 0))
	await _till("boja je pogodi", 3.0, func() -> bool: return p.dead)
	l = await _again()
	p = l.player
	b = l.get("boss")
	ok("vraca pred portret sa prstenom", [floorf(p.position.x / 32), l.has_artifact, roundi(l.wash.amount * 100)], [112.0, true, 65])
	put(l, 114.2, 9.0)
	await _till("pocinje opet", 9.0, func() -> bool: return b.state == "rattle")
	for left: int in [2, 1, 0]:
		for step in 1800:
			if b.state == "out" and b._clock > 0.25:
				break
			p.position = Vector2(113.4 * 32, 287)
			p.velocity = Vector2.ZERO
			for t in l.things:
				if t is PaintBlob:
					t.gone = true
			await get_tree().physics_frame
		if left == 2:
			await shot("255-viri")
		p.position = b.spots[b.now] + Vector2(0, -26)
		p.velocity = Vector2(0, 200)
		await _till("ram puca, ostaje %d" % left, 3.0, func() -> bool: return b.hp == left)
		await wait(0.3)
		await shot("%d-udarac" % (258 - left))
	await wait(1.6)
	await shot("259-zaglavljen")
	await _till("sve boje", 8.0, func() -> bool: return l.wash.amount == 1.0)
	await _till("cedulja", 9.0, func() -> bool: return l._said.get("slip", false))
	await wait(0.5)
	await shot("260-cedulja")
	await _ended(12)
#endregion


#region dan13
## Osamnaesti deo: 13. dan, hodnik. Crvena olovka, dezurna kamera, petica, grafikon i usmeni ispit.
func _run18() -> void:
	var l := await _open(13, "261")
	var p := l.player
	await wait(0.4)
	await shot("262-pocetak")
	ok("na pocetku ima boja", l.wash.amount, 1.0)
	put(l, 16.0, 9.0)
	await wait(1.0)
	await shot("263-zvucnik")
	await _till("Profesor je uzeo boje", 3.0, func() -> bool: return l.wash.amount == 0.0)
	put(l, 30.6, 7.7)
	await wait(0.3)
	ok("stoji na traci", p.is_on_floor(), true)
	await shot("264-olovka")
	await _till("precrtana traka otpadne", 8.0, func() -> bool: return p.dead)
	l = await _again()
	p = l.player
	ok("bez checkpointa ispocetka", [Progress.checkpoint, l.wash.amount], [0, 1.0])
	var eye: Proctor
	for t in l.things:
		if t is Proctor and not eye:
			eye = t
	put(l, 51.8, 9.0)
	await _till("kamera gleda", 6.0, func() -> bool: return eye.state == "look")
	await wait(0.6)
	await shot("265-kamera")
	await _till("kamera se okrenula", 3.0, func() -> bool: return eye.state == "away")
	ok("ko stoji mirno prolazi", p.dead, false)
	await _till("kamera opet gleda", 6.0, func() -> bool: return eye.state == "look")
	Input.action_press("move_right")
	await _till("uhvati je u pokretu", 1.4, func() -> bool: return p.dead)
	Input.action_release("move_right")
	await shot("266-uhvacena")
	l = await _again()
	p = l.player
	var five: Five
	for t in l.things:
		if t is Five and not five:
			five = t
	put(l, 70.9, 9.0)
	await wait(0.5)
	await shot("267-petica")
	_drop(p, five.position.x, five.position.y - 44.0)
	await _till("petica je zgazena", 2.0, func() -> bool: return five.beaten > 0.0)
	var chart: BarChart = l.get("chart")
	put(l, 86.6, (288.0 - chart.height(1)) / 32.0)
	await wait(0.5)
	ok("stoji na stubicu", p.is_on_floor(), true)
	await shot("268-grafikon")
	var high := p.position.y
	await _till("stubic se pomera pod njom", 4.0, func() -> bool: return absf(p.position.y - high) > 20.0)
	ok("i dalje je na njemu", absf(p.position.y - (288.0 - chart.height(1))) < 8.0, true)
	put(l, 101.4, 9.0)
	await _till("checkpoint", 2.0, func() -> bool: return Progress.checkpoint == 13)
	# usmeni: pogresan odgovor je vrati pred vrata
	put(l, 107.0, 9.0)
	await wait(1.9)
	await shot("269-vrata")
	await tap(KEY_W)
	await _till("na usmenom je", 4.0, func() -> bool: return p.position.x > 300.0 * 32 and p.control and not Wipe.busy)
	var oral: OralExam = l.get("oral")
	await wait(1.2)
	await shot("270-pitanje")
	p.position = oral.tiles[(oral.right + 1) % 3]
	await wait(0.8)
	await shot("271-odgovara")
	await _till("pogresan odgovor je vrati u hodnik", 6.0, func() -> bool: return p.position.x < 200.0 * 32 and p.control)
	ok("ne gubi se zivot", [p.dead, l.has_artifact, l.get("oral_door").open], [false, false, true])
	await _till("zavesa otvorena", 2.0, func() -> bool: return not Wipe.busy)
	await wait(0.2)
	await tap(KEY_W)
	await _till("opet na usmenom", 4.0, func() -> bool: return p.position.x > 300.0 * 32 and p.control)
	ok("krece od prvog pitanja", [oral.at, oral.active], [0, true])
	for i in OralExam.COUNT:
		await _till("pitanje %d" % (i + 1), 4.0, func() -> bool: return oral.at == i and oral.wait <= 0.0)
		await wait(1.2)
		await shot("272-pitanje-%d" % (i + 1))
		if i == 1:                                  # stoji na ploci i cita: ne sme da joj se uracuna
			await wait(1.8)
			ok("ima vremena da procita", [oral.at, oral.active, oral.wait <= 0.0], [1, true, true])
		p.position = oral.tiles[oral.right] + Vector2(0, -20)
		await _till("tacno %d" % (i + 1), 4.0, func() -> bool: return oral.wait > 0.0)
		await wait(0.3)
		await shot("272-tacno-%d" % (i + 1))
	await _till("buket", 5.0, func() -> bool: return l.has_artifact)
	await wait(0.9)
	await shot("273-buket")
	await _till("vraca se u hodnik", 10.0, func() -> bool: return p.position.x < 200.0 * 32 and p.control)
	ok("vrata usmenog su zatvorena", l.get("oral_door").open, false)


## Devetnaesti deo: 13. dan, drugi put. Skripte od kojih nastaju stepenice, petice na spratu i ulaz u salu.
func _run19() -> void:
	var l := await _open(13, "274", true)
	var p := l.player
	ok("kod checkpointa, bez boja", [floorf(p.position.x / 32), l.wash.amount], [102.0, 0.0])
	put(l, 112.4, 9.0)
	await wait(1.3)
	await shot("275-skripte")
	await _till("skripta je poklopi", 9.0, func() -> bool: return p.dead)
	l = await _again()
	p = l.player
	var s: ScriptFall = l.get("scripts")
	put(l, 112.4, 9.0)
	await wait(0.2)
	put(l, 105.0, 9.0)
	await _till("stepenice su gotove", 14.0, func() -> bool: return s.done())
	await wait(1.6)
	for q: Vector2 in [Vector2(116.5, 7.5), Vector2(119.5, 6.0), Vector2(122.5, 4.5)]:
		put(l, q.x, q.y)
		await wait(0.25)
		ok("stoji na stepeniku %.0f" % q.x, [p.is_on_floor(), absf(p.position.y / 32 - q.y) < 0.1], [true, true])
	await shot("276-stepenice")
	put(l, 125.0, 3.0)
	await wait(0.6)
	await shot("277-sprat")
	ok("na spratu skripte vise ne padaju", s.falls.any(func(f: Dictionary) -> bool: return f.clock < 0.3), false)
	put(l, 145.0, 3.0)
	await wait(0.5)
	await shot("278-sala-13")
	await tap(KEY_W)
	await _till("tajni checkpoint u sali", 4.0, func() -> bool: return Progress.secret)
	var b: RobotBoss = l.get("boss")
	await wait(1.4)
	await shot("279-robot")
	await _till("Petar baca olovku", 10.0, func() -> bool: return b.pencil != null)
	await wait(0.5)
	await shot("280-olovka")
	await _till("saka tresne o pod", 9.0, func() -> bool:
		if b.state in ["aim", "slam"]:
			p.position.x = b.hand.x
		return p.dead)
	await shot("281-pogodjena")
	l = await _again()
	p = l.player
	ok("vraca pred robota", [floorf(p.position.x / 32), Progress.secret, l.wash.amount], [202.0, true, 0.0])


## Dvadeseti deo: 13. dan, robot i kraj.
func _run20() -> void:
	var l := await _open(13, "282", true)
	var p := l.player
	l.has_artifact = true
	Progress.take_artifact(13)
	put(l, 202.4, 9.0)
	var b: RobotBoss = l.get("boss")
	for left: int in [2, 1, 0]:
		await _till("olovka %d" % left, 14.0, func() -> bool: return b.pencil != null and l.get("_scene") == "boss")
		for step in 1500:                           # sklanja se od sake dok ne uzme olovku
			if b.pencil and b.pencil.held and b.state == ("stuck" if left == 2 else "home"):
				break
			p.velocity = Vector2.ZERO
			p.position = b.pencil.position + Vector2(0, 7) if not b.pencil.held and b.state not in ["aim", "slam"] else Vector2(203.0 * 32, 287)
			for t in l.things:
				if t is ExamPage:
					t.gone = true
			await get_tree().physics_frame
		if left == 2:
			p.position = b.hand + Vector2(0, -6)
			p.velocity = Vector2(0, 100)
		else:
			p.position = b.target() + Vector2(0, 28)
		await _till("polje stiklirano, ostaje %d" % left, 3.0, func() -> bool: return b.hp == left)
		await wait(0.3)
		await shot("%d-stiklirano" % (285 - left))
	await _till("gomila", 5.0, func() -> bool: return l.get("prof") != null)
	await wait(1.9)
	await shot("286-gomila")
	ok("nije ostala u vazduhu", p.position.y > 270.0, true)
	await _till("upisuje desetku", 22.0, func() -> bool: return l._said.get("writes", false))
	await wait(1.9)
	await shot("287-desetka")
	await _till("sve boje su se vratile", 12.0, func() -> bool: return l.wash.amount == 1.0)
	await wait(0.8)
	await shot("288-boje")
	await _till("izasli su", 16.0, func() -> bool: return p.position.x > 240.0 * 32 and not Wipe.busy)
	await wait(1.5)
	await shot("289-napolju")
	ok("ko ima buket, nosi i kapicu", l.get("_dressed"), true)
	await _till("svi su tu", 16.0, func() -> bool: return l._said.get("all", false))
	await wait(0.4)
	await shot("290-svi")
	await _till("kafa", 20.0, func() -> bool: return l._said.get("biggest", false))
	await wait(1.0)
	await shot("291-kafa")
	await _till("natpis", 6.0, func() -> bool: return l._said.get("done", false))
	await wait(0.8)
	await shot("292-natpis")
	await _ended(13)
	ok("svih trinaest i pismo je otkljucano", [Progress.artifacts.size(), Progress.letter_unlocked()], [13, true])
	await wait(2.0)
	await shot("293-meni")
#endregion


## Skoci u mestu, po zelji jos jednom na vrhu, i vrati koliko je visoko stigla.
func _leap(p: Jovana, twice: bool) -> float:
	var floor_y := p.position.y
	var best := 0.0
	var pressed := false
	Input.action_press("jump")
	for i in 90:
		await get_tree().physics_frame
		best = maxf(best, floor_y - p.position.y)
		if twice and not pressed and p.velocity.y > -40.0 and best > 60.0:
			pressed = true
			Input.action_release("jump")
			await get_tree().physics_frame
			Input.action_press("jump")
	Input.action_release("jump")
	await wait(0.2)
	return best


## Premesti je na polje i red, u sobu u kojoj je to polje.
func put(l: Level, x: float, row: float) -> void:
	l.zone = l.call("zone_at", x)
	l.player.position = Vector2(x * 32, row * 32)
	l.player.velocity = Vector2.ZERO
	l._snap_camera()


func settings_by_keys() -> void:
	Settings.set_music(7)                          # probni fajl se pamti izmedju pustanja, pa bi posle vise puta stigao do nule
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await wait(0.5)
	await shot("05-settings-fullscreen")
	if not Settings.is_web():
		await tap(KEY_RIGHT)
		await shot("06-settings-windowed")
		ok("windowed", Settings.fullscreen, false)
		await tap(KEY_DOWN)
		await tap(KEY_DOWN)
	var before := Settings.music
	await tap(KEY_LEFT)
	ok("muzika tise", Settings.music, before - 1)
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	await tap(KEY_D)
	ok("strelice izabrane tasterom D", Settings.movement, Settings.ARROWS)
	await shot("07-settings-strelice")
	await tap(KEY_DOWN)
	ok("Back na dnu", label(), "Back")
	await tap(KEY_ENTER)
	ok("nazad na Settings", label(), "Settings")
	await tap(KEY_UP)


func play_day(first: Key) -> void:
	await tap(first)
	ok("nazad na New Game", label(), "New Game")
	await tap(KEY_ENTER)
	await wait(1.4)
	await shot("07b-kartica-dana")
	await finish(true)


## Saceka karticu dana i na probnom ekranu zavrsi dan. Dani koji su napravljeni zavrse se direktno.
func finish(artifact: bool) -> void:
	if ResourceLoader.exists("res://days/day_%02d.tscn" % DayCard.day):
		var l := await level()
		l.has_artifact = artifact
		l.finish()
		for i in 200:
			if get_tree().current_scene and not get_tree().current_scene is Level and not Wipe.busy:
				break
			await wait(DELTA)
		await wait(1.0)
		return
	await until("Finish day")
	if artifact:
		await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	await wait(1.3)


## Saceka da se nivo ucita i da se prelaz zavrsi.
func level() -> Level:
	for i in 200:
		if get_tree().current_scene is Level and not Wipe.busy:
			return get_tree().current_scene
		await wait(DELTA)
	ok("ceka se nivo", str(get_tree().current_scene), "Level")
	return null


## Ceka da dugme sa tim natpisom bude izabrano i da se prelaz zavrsi.
func until(text: String) -> void:
	for i in 200:
		if label() == text and not Wipe.busy:
			await wait(0.2)
			return
		await wait(DELTA)
	ok("ceka se dugme", label(), text)


func label() -> String:
	var f := get_viewport().gui_get_focus_owner()
	return f.label if f is PixelButton or f is OptionRow else str(f)


func ok(what: String, got: Variant, want: Variant) -> void:
	if got != want:
		_bad += 1
		printerr("GRESKA %s: dobijeno %s, treba %s" % [what, got, want])


func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func tap(k: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = down
		Input.parse_input_event(e)
		await wait(DELTA)
	await wait(0.12)


func click(text: String) -> void:
	for b: PixelButton in get_tree().root.find_children("*", "PixelButton", true, false):
		if b.label == text and b.is_visible_in_tree():
			var at := get_tree().root.get_final_transform() * b.get_global_rect().get_center()
			b.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_ENABLED
			for step in 3:
				var e: InputEventMouse = InputEventMouseMotion.new() if step == 0 else InputEventMouseButton.new()
				e.position = at
				e.global_position = at
				if e is InputEventMouseButton:
					e.button_index = MOUSE_BUTTON_LEFT
					e.pressed = step == 1
				Input.parse_input_event(e)
				await wait(DELTA)
			await wait(0.15)
			if is_instance_valid(b):
				b.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
			return
	_bad += 1
	printerr("GRESKA nema dugmeta " + text)


func shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_out.path_join(shot_name + ".png"))
