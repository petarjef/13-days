class_name MenuScreen
extends Control
## Osnova za prozore preko menija: tabla sa glavom u boji jorgovana, upada odozgo, Esc ga zatvara.

signal closed

const PANEL := preload("res://assets/ui/panel.png")

var title := ""
var box := Vector2(236, 130)
## Sve na papiru ide ovde; (0, 0) je gornji levi ugao papira.
var paper := Control.new()
var _first: Control


func _init(t := "", panel_size := Vector2(236, 130)) -> void:
	title = t
	box = panel_size
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func _ready() -> void:
	paper.size = box
	paper.draw.connect(_draw_paper)
	add_child(paper)
	_build()
	resized.connect(_place)
	_place()
	var target := paper.position.y
	paper.position.y = -box.y - 10
	create_tween().tween_property(paper, "position:y", target, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _first:
		_first.focus_quietly()


## Ekrani ovde dodaju svoj sadrzaj na paper.
func _build() -> void:
	pass


func add(node: Control, x: float, y: float) -> void:
	node.position = Vector2(x, y)
	paper.add_child(node)


func close() -> void:
	closed.emit()


func _place() -> void:
	paper.position = ((size - box) / 2 + Vector2(0, 2)).floor()


func _draw_paper() -> void:
	Art.frame(paper, PANEL, Rect2(-1, -6, box.x + 3, box.y + 12), 20, 26, 22, 10)
	Art.text(paper, box.x / 2, 6, title, Art.LILAC_D, true, 1)
	Art.text(paper, box.x / 2, 5, title, Art.PAPER, true, 1)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		Sound.play("back")
		close()
