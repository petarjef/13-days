extends Node
## Provere bez prozora: godot --headless --path igra res://tests/tests.tscn -- --test

var _bad := 0
var _count := 0


func _ready() -> void:
	assert(Progress.path.contains("test") and Settings.path.contains("test"))
	for f: String in ["res://tests/tour.gd", "res://screens/main.gd", "res://screens/game_over.gd", "res://screens/day_card.gd", "res://days/day_placeholder.gd", "res://days/day_01.gd", "res://days/day_13.gd", "res://world/script_fall.gd", "res://world/robot_boss.gd", "res://world/red_pen.gd", "res://world/proctor.gd", "res://world/pencil.gd", "res://world/oral_exam.gd", "res://world/five.gd", "res://world/exam_wall.gd", "res://world/exam_page.gd", "res://world/bar_chart.gd", "res://days/day_12.gd", "res://world/wet_paint.gd", "res://world/water_drip.gd", "res://world/portrait_puzzle.gd", "res://world/polisher.gd", "res://world/picture_piece.gd", "res://world/pencil_path.gd", "res://world/paint_puddle.gd", "res://world/paint_blob.gd", "res://world/orb.gd", "res://world/laser.gd", "res://world/hanging_art.gd", "res://world/gallery_wall.gd", "res://world/frame_boss.gd", "res://world/flake_floor.gd", "res://world/doodle.gd", "res://world/blot.gd", "res://world/bars.gd", "res://world/armour.gd", "res://days/day_11.gd", "res://world/striker.gd", "res://world/jack.gd", "res://world/ferris.gd", "res://world/fair_sky.gd", "res://world/fair_ball.gd", "res://world/duck_row.gd", "res://world/dodgem.gd", "res://world/coaster.gd", "res://world/carousel.gd", "res://world/arcade_game.gd", "res://days/day_10.gd", "res://world/winter_sky.gd", "res://world/thin_ice.gd", "res://world/snow_ramp.gd", "res://world/snow_pile.gd", "res://world/snowman.gd", "res://world/snowball.gd", "res://world/skater.gd", "res://world/rolba.gd", "res://world/penguin.gd", "res://world/icicle.gd", "res://days/day_09.gd", "res://world/yarn.gd", "res://world/surge.gd", "res://world/street_water.gd", "res://world/rain_prof.gd", "res://world/paper_boat.gd", "res://world/leaper.gd", "res://world/hook.gd", "res://world/gush.gd", "res://world/geyser.gd", "res://world/frog.gd", "res://world/figure.gd", "res://world/drop.gd", "res://world/brolly.gd", "res://days/day_08.gd", "res://world/wash.gd", "res://world/tyre.gd", "res://world/traffic.gd", "res://world/thing.gd", "res://world/storm_prof.gd", "res://world/stamp.gd", "res://world/soft_cloud.gd", "res://world/sheep.gd", "res://world/runner.gd", "res://world/rain.gd", "res://world/person.gd", "res://world/paper.gd", "res://world/night.gd", "res://world/lift.gd", "res://world/jovana.gd", "res://world/ink.gd", "res://world/grump.gd", "res://world/fx.gd", "res://world/foe.gd", "res://world/dream_sky.gd", "res://world/cow.gd", "res://world/bolt.gd", "res://world/backdrop.gd", "res://world/alley.gd", "res://days/day_02.gd", "res://days/day_03.gd", "res://days/day_04.gd", "res://days/day_05.gd", "res://days/day_06.gd", "res://days/day_07.gd", "res://world/doll.gd", "res://world/shutter.gd", "res://world/big_doll.gd", "res://world/escalator.gd", "res://world/lift_door.gd", "res://world/suitcase.gd", "res://world/tent.gd", "res://world/dark.gd", "res://world/night_sky.gd", "res://world/glimpse.gd", "res://world/bat.gd", "res://world/beam.gd", "res://world/cable.gd", "res://world/star_map.gd", "res://world/owl.gd", "res://world/cafe_room.gd", "res://world/steam_cup.gd", "res://world/flood.gd", "res://world/sugar.gd", "res://world/drip.gd", "res://world/bean.gd", "res://world/name_belt.gd", "res://world/puppet.gd", "res://world/jaw.gd", "res://world/shadow_prof.gd", "res://world/pigeon.gd", "res://world/goose.gd", "res://world/squirrel.gd", "res://world/nut.gd", "res://world/lily.gd", "res://world/swing.gd", "res://world/lake.gd", "res://world/swan.gd", "res://world/boat.gd", "res://world/petar.gd", "res://world/little.gd", "res://world/flock.gd", "res://world/clockwork.gd", "res://world/pop_book.gd", "res://world/shelf.gd", "res://world/cart.gd", "res://world/fall_book.gd", "res://world/alarm.gd", "res://world/dominoes.gd", "res://world/dog.gd", "res://world/lift_button.gd", "res://world/draft.gd", "res://world/flyer.gd", "res://world/planes.gd", "res://world/slam.gd", "res://world/open_window.gd", "res://world/whirl.gd", "res://world/waiting_line.gd", "res://world/copier.gd", "res://world/level.gd", "res://world/bus.gd"]:
		ok("ucitava se " + f, (load(f) as GDScript).can_instantiate(), true)
	_progress()
	_checkpoint()
	_found()
	_code()
	_letter()
	_settings()
	_device()
	_oral()
	_clean()
	print("%d provera, %d gresaka" % [_count, _bad])
	get_tree().quit(1 if _bad else 0)


func ok(what: String, got: Variant, want: Variant) -> void:
	_count += 1
	if got != want:
		_bad += 1
		printerr("GRESKA %s: dobijeno %s, treba %s" % [what, got, want])


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _clean() -> void:
	for p: String in [Progress.path, Progress.path + ".bak", Progress.path + ".tmp", Settings.path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func _progress() -> void:
	_clean()
	Progress.load_file()
	ok("prvi put nema progresa", Progress.has_progress(), false)
	ok("krece od 1. dana", Progress.current_day(), 1)
	Progress.finish_day(3, true)
	ok("dan ne moze da se preskoci", Progress.days_done, 0)
	ok("ni artefakt nepredjenog dana", Progress.artifacts, [] as Array[int])
	Progress.reset()
	Progress.finish_day(1, false)
	Progress.finish_day(2, true)
	ok("dva dana", Progress.days_done, 2)
	ok("meni jos nije pokazao nove dane", Progress.seen_days, 0)
	Progress.mark_seen()
	ok("meni pokazao", [Progress.seen_days, Progress.seen_artifacts], [2, [2] as Array[int]])
	Progress.finish_day(1, true)
	ok("ponovo igran dan ne menja broj", Progress.days_done, 2)
	ok("novi lampion ceka da se pokaze", 1 in Progress.seen_artifacts, false)
	Progress.finish_day(1, true)
	ok("artefakt se ne duplira", Progress.artifacts, [1, 2] as Array[int])
	Progress.days_done = 0
	Progress.artifacts.clear()
	Progress.load_file()
	ok("sacuvano: dani", Progress.days_done, 2)
	ok("sacuvano: artefakti", Progress.artifacts, [1, 2] as Array[int])

	_write(Progress.path, "{ovo nije json")
	Progress.load_file()
	ok("ostecen fajl uzima rezervnu kopiju", Progress.days_done, 2)
	DirAccess.remove_absolute(Progress.path + ".bak")
	for junk: String in ["", "[]", "null", "{\"days_done\": \"pet\", \"artifacts\": 3}"]:
		_write(Progress.path, junk)
		Progress.load_file()
		ok("los fajl '%s' krece od pocetka" % junk, Progress.days_done, 0)
	_write(Progress.path, "{\"days_done\": 99, \"artifacts\": [1, 1, 40, -2, \"x\", 5]}")
	Progress.load_file()
	ok("previse dana se ogranicava", Progress.days_done, 13)
	ok("losi artefakti se odbacuju", Progress.artifacts, [1, 5] as Array[int])
	ok("svih 13", Progress.all_done(), true)
	ok("bez svih artefakata nema pisma", Progress.letter_unlocked(), false)
	ok("Continue ostaje na 13", Progress.current_day(), 13)

	Settings.set_music(3)
	Progress.reset()
	_write(Progress.path, "")
	Progress.load_file()
	ok("posle brisanja nema povratka stare kopije", Progress.has_progress(), false)
	ok("brisanje ne dira podesavanja", Settings.music, 3)


func _checkpoint() -> void:
	_clean()
	Progress.reset()
	ok("nema checkpointa", Progress.checkpoint, 0)
	Progress.reach_checkpoint(1)
	Progress.checkpoint = 0
	Progress.load_file()
	ok("checkpoint je sacuvan", Progress.checkpoint, 1)
	Progress.finish_day(1, true)
	ok("predjen dan brise checkpoint", Progress.checkpoint, 0)
	Progress.reach_checkpoint(2)
	Progress.reset()
	ok("New Game brise checkpoint", Progress.checkpoint, 0)
	_write(Progress.path, "{\"days_done\": 1, \"artifacts\": [], \"checkpoint\": \"x\"}")
	Progress.load_file()
	ok("los checkpoint se ignorise", [Progress.days_done, Progress.checkpoint], [1, 0])
	_write(Progress.path, "{\"days_done\": 1, \"artifacts\": []}")
	Progress.load_file()
	ok("stari fajl bez checkpointa radi", [Progress.days_done, Progress.checkpoint], [1, 0])
	# tajni checkpoint (7. dan, kad krenu senke)
	Progress.reset()
	Progress.reach_checkpoint(1)
	ok("obican checkpoint nije tajni", Progress.secret, false)
	Progress.reach_checkpoint(1, true)
	Progress.secret = false
	Progress.load_file()
	ok("tajni checkpoint je sacuvan", [Progress.checkpoint, Progress.secret], [1, true])
	Progress.clear_checkpoint()
	Progress.load_file()
	ok("igranje ispocetka brise i tajni", [Progress.checkpoint, Progress.secret], [0, false])
	Progress.reach_checkpoint(1, true)
	Progress.finish_day(1, false)
	ok("predjen dan brise i tajni", Progress.secret, false)
	Progress.reach_checkpoint(2, true)
	Progress.reset()
	ok("New Game brise i tajni", Progress.secret, false)
	for bad: String in ["\"checkpoint\": 2, \"secret\": \"x\"", "\"checkpoint\": 2, \"secret\": 1", "\"checkpoint\": 0, \"secret\": true", "\"checkpoint\": 2"]:
		_write(Progress.path, "{\"days_done\": 1, \"artifacts\": [], %s}" % bad)
		Progress.load_file()
		ok("los tajni checkpoint se ignorise (%s)" % bad, Progress.secret, false)
	# drugi tajni checkpoint istog dana (7. dan: prvo senke, pa bos)
	Progress.reset()
	Progress.reach_checkpoint(1, true)
	ok("prvi tajni nije onaj pred bosom", Progress.at_boss, false)
	Progress.reach_checkpoint(1, true, true)
	Progress.at_boss = false
	Progress.load_file()
	ok("checkpoint pred bosom je sacuvan", [Progress.checkpoint, Progress.secret, Progress.at_boss], [1, true, true])
	Progress.clear_checkpoint()
	Progress.load_file()
	ok("igranje ispocetka brise i onaj pred bosom", [Progress.checkpoint, Progress.secret, Progress.at_boss], [0, false, false])
	Progress.reach_checkpoint(1, true, true)
	Progress.finish_day(1, false)
	ok("predjen dan brise i onaj pred bosom", Progress.at_boss, false)
	Progress.reach_checkpoint(2, true, true)
	Progress.reset()
	ok("New Game brise i onaj pred bosom", Progress.at_boss, false)
	for bad: String in ["\"checkpoint\": 2, \"secret\": true, \"at_boss\": \"x\"", "\"checkpoint\": 2, \"secret\": true, \"at_boss\": 1", "\"checkpoint\": 2, \"at_boss\": true", "\"checkpoint\": 0, \"secret\": true, \"at_boss\": true"]:
		_write(Progress.path, "{\"days_done\": 1, \"artifacts\": [], %s}" % bad)
		Progress.load_file()
		ok("los checkpoint pred bosom se ignorise (%s)" % bad, Progress.at_boss, false)
	Progress.reset()


func _found() -> void:
	Progress.reset()
	Progress.reach_checkpoint(1)
	Progress.take_artifact(1)
	Progress.found = 0
	Progress.load_file()
	ok("uzet artefakt prezivi game over", [Progress.checkpoint, Progress.found], [1, 1])
	Progress.finish_day(1, false)
	ok("i upise se kad se dan zavrsi", [Progress.artifacts, Progress.found], [[1] as Array[int], 0])
	Progress.take_artifact(2)
	Progress.clear_checkpoint()
	ok("igranje ispocetka ga vraca", Progress.found, 0)
	Progress.reset()


## Lozinka iza meseca: otkljuca onoliko dana koliko se izabere, i to ostaje kao pravi napredak.
func _code() -> void:
	ok("otisak nije sama lozinka", CodeScreen.code.length(), 64)
	ok("isti broj, isti otisak", [CodeScreen.mark("1234") == CodeScreen.mark("1234"), CodeScreen.mark("1234") == CodeScreen.mark("1243")], [true, false])
	_clean()
	Progress.reset()
	Progress.finish_day(1, false)
	Progress.reach_checkpoint(2, true)
	Progress.take_artifact(2)
	for n in range(1, Progress.DAYS + 1):
		Progress.unlock(n)
		ok("otkljucano do %d. dana" % n, [Progress.days_done, Progress.artifacts, Progress.seen_days, Progress.letter_unlocked()], [n, Array(range(1, n + 1), TYPE_INT, "", null), n, n == 13])
	Progress.unlock(6)
	ok("moze i manje nego pre", [Progress.days_done, Progress.artifacts.size(), Progress.current_day(), Progress.letter_unlocked()], [6, 6, 7, false])
	ok("bez starog checkpointa", [Progress.checkpoint, Progress.secret, Progress.found], [0, false, 0])
	Progress.load_file()
	ok("i ostaje posle gasenja igre", [Progress.days_done, Progress.artifacts.size()], [6, 6])
	Progress.finish_day(7, true)
	ok("igra se nastavlja odatle", [Progress.days_done, Progress.artifacts.size()], [7, 7])
	for bad: Array in [[0, 1], [99, 13]]:
		Progress.unlock(bad[0])
		ok("van opsega: %d" % bad[0], Progress.days_done, bad[1])
	Progress.reset()
	ok("New Game brise i otkljucano", Progress.has_progress(), false)
	_clean()


## Usmeni ispit u 13. danu: pet pitanja, svako sa svojim bojama, a svaki tekst staje na tablu i na plocu.
func _oral() -> void:
	ok("pet pitanja, pet tabli, pet kompleta ploca", [OralExam.POOL.size(), OralExam.BOARD.size(), OralExam.INKS.size()], [OralExam.COUNT, OralExam.COUNT, OralExam.COUNT])
	var colours := {}
	for i in OralExam.COUNT:
		colours[OralExam.BOARD[i]] = true
		ok("ploce %d su tri razne boje" % i, [OralExam.INKS[i].size(), OralExam.INKS[i][0] != OralExam.INKS[i][1] and OralExam.INKS[i][1] != OralExam.INKS[i][2] and OralExam.INKS[i][0] != OralExam.INKS[i][2]], [3, true])
	ok("svaka tabla je druge boje", colours.size(), OralExam.COUNT)
	for group in OralExam.POOL:
		ok("iz grupe moze dvaput bez ponavljanja", group.size() > 1, true)
		for q: Array in group:
			ok("tri razlicita odgovora: " + q[0], [q.size(), q[1] != q[2] and q[2] != q[3] and q[1] != q[3]], [4, true])
			for line: String in q[0].split("\n"):
				ok("staje na tablu: " + line, Art.text_width(line, true) * 2 <= 404, true)
			for i in range(1, 4):
				ok("staje na plocu: " + q[i], Art.text_width(q[i]) * 2 <= int(OralExam.WIDE) - 6, true)


func _letter() -> void:
	for d in range(1, 14):
		Progress.finish_day(d, d != 5)
	ok("fali jedan artefakt", Progress.letter_unlocked(), false)
	Progress.finish_day(5, true)
	ok("svih 13 artefakata otkljucava pismo", Progress.letter_unlocked(), true)
	Progress.reset()
	ok("oba pisma su tu", LetterScreen.count(), 2)
	for i in LetterScreen.count():
		var t := LetterScreen.read(i)
		ok("pismo %d postoji" % (i + 1), t.length() > 20, true)
		for c in t:
			ok("font ima znak '%s'" % c, c == "\n" or Art.FONT.has_char(c.unicode_at(0)), true)
		_song(i)
	var hard := LetterScreen.simplify("„Čćžšđ” — it’s… ❤\uFE0F\r\n\nHello " + "w".repeat(90) + " end")
	for c in hard:
		ok("i posle zamene '%s'" % c, c == "\n" or Art.FONT.has_char(c.unicode_at(0)), true)
	var lines := LetterScreen.break_lines(hard, 208)
	for l in lines:
		ok("red staje: " + l, Art.text_width(l) <= 208, true)
	ok("nista se ne izgubi", "".join(lines).replace(" ", ""), hard.replace(" ", "").replace("\n", ""))
	ok("prazan red ostaje", lines[1], "")


## Pesma uz pismo: svaka otpevana rec ima svoje mesto u tekstu, a vremena idu redom i staju u pesmu.
func _song(i: int) -> void:
	var song: String = LetterScreen.LETTERS[i].song
	ok("pesma %d postoji" % (i + 1), ResourceLoader.exists(song), true)
	if not ResourceLoader.exists(song):
		return
	var s := LetterScreen.new()
	s._which = i
	s._lines = LetterScreen.break_lines(LetterScreen.read(i), 208)
	s._map_words(FileAccess.get_file_as_string(LetterScreen.LETTERS[i].times))
	ok("vremena %d postoje" % (i + 1), s._times.size() > 20, true)
	ok("svaka otpevana rec je u pismu %d" % (i + 1), s._word_line.size(), s._times.size())
	var sorted := s._times.duplicate()
	sorted.sort()
	ok("vremena %d idu redom" % (i + 1), s._times == sorted, true)
	ok("vremena %d staju u pesmu" % (i + 1), s._times.is_empty() or s._times[-1] < (load(song) as AudioStream).get_length(), true)
	for n: Node in [s._view, s.paper, s]:       # nisu u sceni, pa ih niko drugi ne brise
		n.free()


func _key_of(action: String) -> Key:
	return (InputMap.action_get_events(action)[0] as InputEventKey).physical_keycode


## Cime se igra: prst ukljuci dugmad na ekranu, taster ih skloni, a mis ne menja nista.
func _device() -> void:
	var finger := InputEventScreenTouch.new()
	finger.pressed = true
	var lifted := InputEventScreenTouch.new()
	var key := InputEventKey.new()
	key.physical_keycode = KEY_D
	key.pressed = true
	var released := InputEventKey.new()
	released.physical_keycode = KEY_D
	var unknown := InputEventKey.new()              # tastatura telefona salje dogadjaje bez tastera
	unknown.pressed = true
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	ok("prst na racunaru", Settings.touch_after(finger, false), true)
	ok("prst na telefonu", Settings.touch_after(finger, true), true)
	ok("podignut prst ne menja nista", Settings.touch_after(lifted, false), false)
	ok("taster na telefonu", Settings.touch_after(key, true), false)
	ok("pusten taster ne menja nista", Settings.touch_after(released, true), true)
	ok("nepoznat taster ne menja nista", Settings.touch_after(unknown, true), true)
	ok("mis ne menja nista", [Settings.touch_after(mouse, true), Settings.touch_after(mouse, false)], [true, false])
	var told: Array[bool] = []
	var listen := func() -> void: told.append(Settings.is_phone())
	Settings.device_changed.connect(listen)
	for on: bool in [true, true, false, false]:
		Settings.set_touch(on)
	Settings.device_changed.disconnect(listen)
	ok("javlja se samo kad se stvarno promeni", told, [true, false] as Array[bool])


func _settings() -> void:
	Settings.set_movement(Settings.ARROWS)
	Settings.set_resolution(Vector2i(1600, 900))
	Settings.set_fullscreen(false)
	Settings.set_sfx(0)
	ok("strelice", _key_of("move_left"), KEY_LEFT)
	ok("skok je Space", _key_of("jump"), KEY_SPACE)
	ok("SFX 0 je tisina", AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), true)
	Settings.movement = Settings.WASD
	Settings.resolution = Vector2i.ZERO
	Settings.fullscreen = true
	Settings.load_file()
	ok("sacuvano: kretanje", Settings.movement, Settings.ARROWS)
	ok("sacuvano: rezolucija", Settings.resolution, Vector2i(1600, 900))
	ok("sacuvano: ekran", Settings.fullscreen, false)
	Settings.set_movement(Settings.WASD)
	ok("WASD", _key_of("move_right"), KEY_D)
	ok("samo jedan taster po komandi", InputMap.action_get_events("move_right").size(), 1)
	ok("meni i dalje radi na strelice", InputMap.action_get_events("ui_up").size() >= 2, true)

	var fhd := Vector2i(1920, 1032)
	ok("1080p monitor", Settings.window_sizes(fhd), [Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1600, 900)] as Array[Vector2i])
	ok("prevelik prozor se smanjuje", Settings.fitting(Vector2i(3840, 2160), fhd), Vector2i(1600, 900))
	ok("nepoznata velicina", Settings.fitting(Vector2i(1, 1), fhd), Vector2i(960, 540))
	ok("mali laptop", Settings.window_sizes(Vector2i(900, 500)), [Vector2i(640, 360)] as Array[Vector2i])

	for win: Vector2i in [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1080),
			Vector2i(1024, 768), Vector2i(2532, 1020), Vector2i(1080, 2200), Vector2i(3840, 2160)]:
		var v := Settings.view_for(win)
		var scale := mini(win.x / v.x, win.y / v.y)
		ok("%s: vidi se bar 320x180" % win, v.x >= 320 and v.y >= 180, true)
		ok("%s: nema crnih ivica" % win, win.x - v.x * scale < scale and win.y - v.y * scale < scale, true)
	for win: Vector2i in [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(2532, 1170)]:
		var v := Settings.view_for(win, Settings.WORLD)
		ok("nivo %s: vidi se bar 640x360" % win, v.x >= 640 and v.y >= 360 and v.x <= 960, true)
	ok("nivo na 1080p je tacno 640x360", Settings.view_for(Vector2i(1920, 1080), Settings.WORLD), Vector2i(640, 360))
	ok("nivo u malom prozoru", Settings.view_for(Vector2i(960, 540), Settings.WORLD), Vector2i(640, 360))
	ok("1080p je tacno 320x180", Settings.view_for(Vector2i(1920, 1080)), Vector2i(320, 180))

	_write(Settings.path, "[display]\nfullscreen=\"da\"\nresolution=7\n[audio]\nmusic=500\n[controls]\nmovement=9\n")
	Settings.load_file()
	ok("los tip se ignorise", Settings.fullscreen, false)
	ok("jacina u granicama", Settings.music, 10)
	ok("kretanje u granicama", Settings.movement, Settings.ARROWS)
