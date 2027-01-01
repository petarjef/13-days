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
## Tajni checkpoint je bas pred bosom. Treba samo danu koji ima dva tajna (7. dan: senke, pa bos).
var at_boss := false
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


func reach_checkpoint(day: int, is_secret := false, is_boss := false) -> void:
	checkpoint = day
	secret = is_secret
	at_boss = is_secret and is_boss
	save_file()


func take_artifact(day: int) -> void:
	found = day
	save_file()


func clear_checkpoint() -> void:
	if checkpoint or found:
		_forget_checkpoint()
		save_file()


func _forget_checkpoint() -> void:
	checkpoint = 0
	secret = false
	at_boss = false
	found = 0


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
	_forget_checkpoint()
	save_file()
	changed.emit()


## Lozinka iza meseca (code_screen.gd): prvih toliko dana je predjeno, sa svim artefaktima. To postaje pravi napredak,
## pa moze i da se vrati ako se slucajno izgubi.
func unlock(days: int) -> void:
	days_done = clampi(days, 1, DAYS)
	artifacts.assign(range(1, days_done + 1))
	_forget_checkpoint()
	mark_seen()
	save_file()
	changed.emit()


func reset() -> void:
	days_done = 0
	artifacts.clear()
	_forget_checkpoint()
	mark_seen()
	if FileAccess.file_exists(path + ".bak"):
		DirAccess.remove_absolute(path + ".bak")
	save_file(false)
	changed.emit()


func save_file(keep_backup := true) -> void:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("Progres nije sacuvan: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify({"version": 1, "days_done": days_done, "artifacts": artifacts, "checkpoint": checkpoint, "secret": secret, "at_boss": at_boss, "found": found}))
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
	var b: Variant = d.get("at_boss", false)
	at_boss = secret and b is bool and b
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
