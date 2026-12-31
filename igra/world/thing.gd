class_name Thing
extends Node2D
## Sve sto se u nivou krece ili ima dodir sa Jovanom. Tacka cvora je sredina donje ivice.

var level: Level
var gone := false
## Radi i kad nije blizu kamere.
var always := false
## Koliko daleko od svoje tacke moze da deluje.
var reach := 0.0


func tick(_delta: float) -> void:
	pass


func touch(_p: Jovana) -> void:
	pass


## Jedna slicica iz trake, siroke w, moze i okrenuta.
func strip(t: Texture2D, w: int, frame: int, at := Vector2.ZERO, flip := false, color := Color.WHITE) -> void:
	paint(self, t, w, frame, at, flip, color)


static func paint(ci: CanvasItem, t: Texture2D, w: int, frame: int, at := Vector2.ZERO, flip := false, color := Color.WHITE) -> void:
	if flip:
		ci.draw_set_transform(Vector2(at.x * 2 + w, 0), 0.0, Vector2(-1, 1))
	ci.draw_texture_rect_region(t, Rect2(at, Vector2(w, t.get_height())), Rect2(frame * w, 0, w, t.get_height()), color)
	if flip:
		ci.draw_set_transform(Vector2.ZERO)
