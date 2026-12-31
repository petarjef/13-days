extends Node
## Pravi prozor: fullscreen, promena rezolucije i polozaj na ekranu.
## godot --path igra res://tests/window.tscn -- --test-win

var _bad := 0


func _ready() -> void:
	Settings.test_mode = false          # putanja ostaje probna, ali se prozor stvarno menja
	var w := get_window()
	Settings.set_fullscreen(true)
	await _settle()
	ok("fullscreen", w.mode, Window.MODE_FULLSCREEN)
	ok("fullscreen velicina", w.size, Settings.screen_size())
	no_bars("fullscreen")
	Settings.set_fullscreen(false)
	for s in Settings.window_sizes():
		Settings.set_resolution(s)
		await _settle()
		ok("prozor %s" % s, w.size, s)
		var area := DisplayServer.screen_get_usable_rect(w.current_screen)
		var frame := Rect2i(w.get_position_with_decorations(), w.get_size_with_decorations())
		# Windows ima nevidljivu ivicu prozora od nekoliko piksela
		ok("ceo prozor je na ekranu %s" % s, area.grow(9).encloses(frame), true)
		no_bars("prozor %s" % s)
		print(s, " slika igre: ", get_viewport().get_visible_rect().size)
	Settings.set_fullscreen(true)
	await _settle()
	ok("nazad u fullscreen", w.size, Settings.screen_size())
	no_bars("nazad u fullscreen")
	print("prozor gotov, %d gresaka" % _bad)
	get_tree().quit(1 if _bad else 0)


func _settle() -> void:
	await get_tree().create_timer(0.4).timeout


## Gleda sta je stvarno na ekranu. Podloga je tamnoljubicasta, a crne trake su potpuno crne.
func no_bars(what: String) -> void:
	var w := get_window()
	var img := DisplayServer.screen_get_image(w.current_screen)
	var o := w.position - DisplayServer.screen_get_position(w.current_screen)
	for p: Vector2i in [Vector2i(3, w.size.y / 2), Vector2i(w.size.x - 4, w.size.y / 2),
			Vector2i(w.size.x / 2, 3), Vector2i(w.size.x / 2, w.size.y - 4)]:
		ok("%s: slika ide do ivice %s" % [what, p], img.get_pixelv(o + p).v > 0.1, true)


func ok(what: String, got: Variant, want: Variant) -> void:
	if got != want:
		_bad += 1
		printerr("GRESKA %s: dobijeno %s, treba %s" % [what, got, want])
