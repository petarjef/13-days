extends Node
## Napredak: koliko je dana predjeno i koji artefakti su nadjeni. Cuva se posle svake promene.

signal changed

const DAYS := 13

var path := "user://progress.json"
var days_done := 0
var artifacts: Array[int] = []
## Dan u kome je dostignut checkpoint (0 = nijedan). Nivo i game over odatle znaju gde se nastavlja.
var checkpoint := 0
## U tom danu je dostignut i tajni checkpoint, dalje od obicnog. Igracu se to nigde ne kaze.
var secret := false
## Dan u kome je artefakt vec uzet, a dan jos nije zavrsen (0 = nijedan). Ne gubi se posle game overa.
var found := 0
## Sta je meni vec prikazao. Razlika do pravog stanja se u meniju pokaze kao novi blok ili lampion.
var seen_days := 0
var seen_artifacts: Array[int] = []


func _ready() -> void:
	if test_id():
		path = "user://%s_progress.json" % test_id()
	load_file()


## Provere se pokrecu sa --test ili --test-nesto i nikad ne diraju pravi progres.
func test_id() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--test"):
			return a.trim_prefix("--")
	return ""


func has_progress() -> bool:
	return days_done > 0 or not artifacts.is_empty()


func all_done() -> bool:
	return days_done >= DAYS


## Svih 13 artefakata: kovceg sa pismom je otkljucan.
func letter_unlocked() -> bool:
	return all_done() and artifacts.size() >= DAYS


## Meni je pokazao sve sto je novo.
func mark_seen() -> void:
	seen_days = days_done
	seen_artifacts = artifacts.duplicate()


func reach_checkpoint(day: int, is_secret := false) -> void:
	checkpoint = day
	secret = is_secret
	save_file()


func take_artifact(day: int) -> void:
	found = day
	save_file()


func clear_checkpoint() -> void:
	if checkpoint or found:
		checkpoint = 0
		secret = false
		found = 0
		save_file()


## Dan na koji vodi Continue.
func current_day() -> int:
	return mini(days_done + 1, DAYS)


func is_done(day: int) -> bool:
	return day >= 1 and day <= days_done


func has_artifact(day: int) -> bool:
	return day in artifacts


func finish_day(day: int, found_artifact: bool) -> void:
	if day == days_done + 1 and day <= DAYS:
		days_done = day
	if (found_artifact or found == day) and is_done(day) and day not in artifacts:
		artifacts.append(day)
		artifacts.sort()
	checkpoint = 0
	secret = false
	found = 0
	save_file()
	changed.emit()


## Lozinka iza meseca (code_screen.gd): prvi put otkljuca sve za probu, a drugi put vrati pravi napredak.
func toggle_all() -> void:
	var real := path + ".before"
	if FileAccess.file_exists(real):
		DirAccess.rename_absolute(real, path)
		load_file()
	else:
		save_file()
		if DirAccess.copy_absolute(path, real) != OK:
			push_warning("Pravi napredak nije mogao da se skloni, pa nista nije otkljucano.")
			return
		days_done = DAYS
		artifacts.assign(range(1, DAYS + 1))
		checkpoint = 0
		secret = false
		found = 0
		mark_seen()
	save_file()
	changed.emit()


func reset() -> void:
	days_done = 0
	artifacts.clear()
	checkpoint = 0
	secret = false
	found = 0
	mark_seen()
	for old: String in [path + ".bak", path + ".before"]:
		if FileAccess.file_exists(old):
			DirAccess.remove_absolute(old)
	save_file(false)
	changed.emit()


func save_file(keep_backup := true) -> void:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("Progres nije sacuvan: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify({"version": 1, "days_done": days_done, "artifacts": artifacts, "checkpoint": checkpoint, "secret": secret, "found": found}))
	f.close()
	if keep_backup and not _read(path).is_empty():
		DirAccess.copy_absolute(path, path + ".bak")
	var err := DirAccess.rename_absolute(tmp, path)
	if err != OK:
		push_warning("Progres nije sacuvan: %s" % error_string(err))


## Ucita progres. Ako je fajl ostecen, uzima rezervnu kopiju, a ako ni nje nema krece od pocetka.
func load_file() -> void:
	var d := _read(path)
	if d.is_empty():
		d = _read(path + ".bak")
	days_done = clampi(int(d.get("days_done", 0)), 0, DAYS)
	artifacts.clear()
	for a: Variant in d.get("artifacts", []):
		if (a is float or a is int) and int(a) >= 1 and int(a) <= DAYS and int(a) not in artifacts:
			artifacts.append(int(a))
	artifacts.sort()
	var c: Variant = d.get("checkpoint", 0)
	checkpoint = clampi(int(c), 0, current_day()) if c is float else 0
	var s: Variant = d.get("secret", false)
	secret = checkpoint > 0 and s is bool and s
	var t: Variant = d.get("found", 0)
	found = clampi(int(t), 0, current_day()) if t is float else 0
	mark_seen()


func _read(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(p)) != OK or not json.data is Dictionary:
		return {}
	var d: Dictionary = json.data
	if not (d.get("days_done") is float and d.get("artifacts") is Array):
		return {}
	return d
