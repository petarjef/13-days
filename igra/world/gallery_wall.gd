class_name GalleryWall
extends Backdrop
## Pozadina 12. dana: zid galerije, a u slikama papir sa crtezima, akvarel ili staro ulje. room kaze gde je Jovana.

const WALL := preload("res://assets/day12/wall.png")
const ROOF := preload("res://assets/day12/roof.png")
const PAPER := preload("res://assets/day12/paper.png")
const DOODLES := preload("res://assets/day12/doodles.png")
const WET := preload("res://assets/day12/wash_sky.png")
const HILLS := preload("res://assets/day12/wash_hills.png")
const OIL := preload("res://assets/day12/oil.png")

var room := "hall"              # hall, sketch, water, oil


func _draw() -> void:
	var x := view.position.x
	var y := view.position.y
	var w := view.size.x
	match room:
		"hall":                                     # zid je na istom mestu gde i slike, pa se ne pomera odvojeno
			draw_rect(Rect2(x, y, w, view.size.y), Color("1d3536"))
			var from := floorf(x / 128.0) * 128.0
			while from < view.end.x:
				draw_texture(WALL, Vector2(from, 288 - 432))
				draw_texture(ROOF, Vector2(from, 288 - 432 - 60))
				from += 128.0
		"sketch":
			var at := Vector2(-fposmod(roundf(x * 0.5), 128.0), -fposmod(roundf(y * 0.5), 128.0))
			draw_texture_rect(PAPER, Rect2(Vector2(x, y) + at, view.size + Vector2(256, 256)), true)
			_row(DOODLES, 0.3, 300.0 + y * 0.3)
		"water":
			draw_rect(Rect2(x, y, w, view.size.y), Color("bcd8ec"))
			_row(WET, 0.12, 360.0 + y * 0.9)
			_row(HILLS, 0.3, 318.0 + y * 0.3)
		"oil":
			draw_rect(Rect2(x, y, w, view.size.y), Color("c9b87c"))
			_row(OIL, 0.25, 372.0 + y * 0.6)
