extends Node
## Otvara igru pravo na zeljenom danu, sa posebnim napretkom, pravi se ne dira:
## godot --path igra res://tests/proba.tscn -- --test-proba --day=4


func _ready() -> void:
	var day := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--day="):
			day = int(a.trim_prefix("--day="))
	if not Progress.test_id():
		push_error("dodaj --test-proba, da se ne dira pravi napredak")
		get_tree().quit(1)
		return
	Progress.reset()
	for d in range(1, day):
		Progress.finish_day(d, true)
	Progress.mark_seen()
	get_tree().change_scene_to_file.call_deferred("res://screens/main.tscn")
