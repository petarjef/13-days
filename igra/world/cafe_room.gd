class_name CafeRoom
extends Backdrop
## Pozadina 7. dana: zid kafica od plocica 160 x 180 koji ide u visinu, a u bioskopu je iza svega mrak.

const PICS: Array[Texture2D] = [preload("res://assets/day07/w_plain.png"), preload("res://assets/day07/w_shelf.png"), preload("res://assets/day07/w_window.png"),
	preload("res://assets/day07/w_board.png"), preload("res://assets/day07/w_frames.png"), preload("res://assets/day07/w_plants.png")]
const ORDER: Array[int] = [2, 1, 0, 4, 2, 5, 3, 0, 1, 2, 4, 1, 5, 2, 0, 3]
const SLOW := 0.72              # zid je malo dalje od polica, pa se sporije pomera

## U bioskopu nema zida kafica.
var cinema := false


func _draw() -> void:
	if cinema:
		draw_rect(view.grow(8), Color("1b1630"))
		return
	var shift := (view.position * (1.0 - SLOW)).round()
	var from := view.position - shift
	for i in range(floori(from.x / 160.0), floori((from.x + view.size.x) / 160.0) + 1):
		for j in range(floori(from.y / 180.0), floori((from.y + view.size.y) / 180.0) + 1):
			draw_texture(PICS[ORDER[posmod(i * 5 + j * 7 + posmod(j, 3), 16)]], Vector2(i * 160, j * 180) + shift)
	draw_rect(view.grow(8), Color("29414a", 0.55))       # tamnije, da se police na koje se staje jasno vide
