extends Control
## Samo pismo sa pesmom, bez skupljanja artefakata: otvori tests/pismo.tscn u editoru i pritisni F6.


func _ready() -> void:
	var s := LetterScreen.new()
	s.closed.connect(get_tree().quit)
	add_child(s)
