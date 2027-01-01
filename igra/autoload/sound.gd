extends Node
## Zvukovi menija i nivoa. Muzika dolazi kasnije, na bus "Music".

const NAMES: Array[String] = ["move", "select", "back", "bloom", "flip", "block", "lose", "crack", "splash", "chest",
	"jump", "land", "stomp", "coin", "honk", "ring", "crash", "engine", "skid", "hurt", "checkpoint", "color", "alley", "artifact", "win", "hop",
	"gust", "slam", "bark", "button",
	"unlock", "copy", "ding", "lift",
	"bell", "tick", "alarm", "shelf", "thud", "creak",
	"jump2", "coo", "flap", "flock", "goose", "paddle", "eat", "steal",
	"dingdong", "doll", "dollbreak", "shutter", "buzz", "cash", "boing", "swish",
	"specs_on", "specs_off", "zip", "hoot", "spotted", "star1", "star2", "star3", "star4", "star5", "star6", "star7",
	"steam", "bubble", "drip", "crunch", "flood", "lever", "shop", "wrong", "reel", "snap", "slap", "clap",
	"cape", "poof", "baa", "moo", "charge", "thunder", "rain",
	"scarf", "croak", "geyser", "freeze", "knit",
	"skate", "icecrack", "squeak", "rolba", "together", "count",
	"spring", "bump", "clack", "quack", "pop", "striker", "blip", "blop", "arcade", "organ", "firework",
	"scribble", "erase", "enter", "clang", "laser", "flake", "turn", "rattle", "frame_fall",
	"strike", "proctor", "caught", "check", "servo", "slam13", "collapse", "school", "cheer", "full_marks"]

var _players: Dictionary[String, AudioStreamPlayer] = {}
var _ready_count := 0


func _ready() -> void:
	for n in NAMES:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/sfx/%s.wav" % n)
		p.bus = "SFX"
		p.max_polyphony = 3
		add_child(p)
		_players[n] = p
	set_process(AudioServer.has_method("register_stream_as_sample") and OS.has_feature("web"))


## U browseru se zvuk spremi tek kad se prvi put pusti, i tada igra zastane. Zato se svi spreme na pocetku, po jedan u frejmu.
func _process(_delta: float) -> void:
	AudioServer.register_stream_as_sample(_players[NAMES[_ready_count]].stream)
	_ready_count += 1
	set_process(_ready_count < NAMES.size())


func play(sound: String, volume := 1.0) -> void:
	_players[sound].volume_db = linear_to_db(clampf(volume, 0.001, 1.0))
	_players[sound].play()
