extends Node
## Koliko milisekundi trosi jedan frejm u nivou: godot --path igra res://tests/perf.tscn -- --test-perf [--day=2 do 13]
## Meri bez vsync-a na nekoliko mesta i ispise prosek i najgori frejm.

const AT := {1: [20.0, 110.0, 150.0, 230.0, 300.0, 368.0], 2: [20.0, 62.0, 112.0, 142.0, 204.0, 270.0, 300.0, 342.0, 376.0], 3: [10.0, 54.0, 82.0, 118.0, 152.0, 186.0, 216.0, 264.0, 306.0, 345.0, 390.0], 4: [10.0, 44.0, 68.0, 101.0, 138.0, 161.0, 187.0, 209.0, 256.0, 308.0, 342.0, 385.0],
	5: [8.0, 40.0, 78.0, 110.0, 135.0, 160.0, 190.0, 225.0, 249.0, 290.0, 326.0], 6: [8.0, 28.0, 60.0, 100.0, 150.0, 196.0, 225.0, 250.0, 286.0, 314.0], 7: [8.0, 24.0, 40.0, 56.0, 82.0, 122.0, 145.0, 165.0, 183.0, 198.0, 220.0, 250.0], 8: [5.0, 48.0, 90.0, 126.0, 160.0, 188.0, 218.0, 255.0, 279.0, 310.0, 360.0, 412.0], 9: [5.0, 25.0, 58.0, 72.0, 108.0, 138.0, 170.0, 197.0, 231.0, 285.0, 316.0], 10: [5.0, 67.0, 96.0, 128.0, 145.0, 178.0, 205.0, 224.0, 268.0, 325.0, 366.0, 415.0], 11: [8, 66, 100, 121, 150, 229, 255, 284, 308], 12: [10, 37, 56, 80, 95, 122, 214, 304, 352, 410], 13: [16, 30.6, 52, 74, 90, 107, 116, 130, 210, 262, 310]}


func _ready() -> void:
	Progress.reset()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--day="):
			DayCard.day = int(a.trim_prefix("--day="))
	(load("res://days/day_%02d.gd" % DayCard.day) as GDScript).set("intro_seen", true)
	(func() -> void:
		get_tree().current_scene = null
		reparent(get_tree().root)
		_run()).call_deferred()


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	var l: Level = (load(DayCard.scene_for(DayCard.day)) as PackedScene).instantiate()
	get_tree().root.add_child(l)
	print("nivo se ucita za %d ms" % (Time.get_ticks_msec() - t0))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for x: float in AT[DayCard.day]:
		l.over = true                       # stoji i samo se crta, da ne pogine dok se meri
		l.player.position = Vector2(x * 32, 200)
		if l.has_method("zone_at"):
			l.zone = l.call("zone_at", x)
		l._snap_camera()
		for i in 20:
			await get_tree().process_frame
		var worst := 0.0
		var from := Time.get_ticks_usec()
		var last := from
		for i in 300:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			worst = maxf(worst, (now - last) / 1000.0)
			last = now
		print("polje %3.0f: prosek %.2f ms, najgori %.2f ms, crtanja %d" % [x, (last - from) / 300000.0, worst, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	Progress.reset()
	get_tree().quit()
