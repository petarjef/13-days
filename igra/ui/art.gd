class_name Art
## Boje, slike i crtanje teksta za ceo meni. Slike pravi dizajn/meni/export.py.

const INK := Color("1e2038")        # obrisi i najtamnije
const PAPER := Color("ece6d8")
const TEXT := Color("e4e0dc")
const DIM := Color("a9aec3")        # sporedan tekst
const GREY := Color("7e84a0")       # ono sto ne moze da se izabere
const WARM := Color("e8cd97")       # jedini naglasak: izabrano i svetlo
const WARM_L := Color("f8ebc9")
const ON_WARM := Color("33304a")    # tekst na zutom
const BROWN := Color("8a6a45")
const LILAC_D := Color("6f6180")

const FONT := preload("res://assets/fonts/days.fnt")
const FONT_BOLD := preload("res://assets/fonts/days_bold.fnt")
const SPRIGS := preload("res://assets/ui/sprigs.png")
const KEY := preload("res://assets/ui/key.png")
const KEY_ARROWS: Dictionary[String, Texture2D] = {
	"up": preload("res://assets/ui/key_up.png"), "down": preload("res://assets/ui/key_down.png"),
	"left": preload("res://assets/ui/key_left.png"), "right": preload("res://assets/ui/key_right.png"),
}


## Tekst gde je y vrh velikih slova. align: 0 levo, 1 sredina, 2 desno (u odnosu na x).
static func text(ci: CanvasItem, x: float, y: float, s: String, color: Color, bold := false, align := 0) -> void:
	var f: Font = FONT_BOLD if bold else FONT
	var w := text_width(s, bold)
	ci.draw_string(f, Vector2(floorf(x - [0.0, w / 2.0, w][align]), y + 7), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)


static func text_width(s: String, bold := false) -> int:
	var f: Font = FONT_BOLD if bold else FONT
	return int(f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x) - 1


## Okvir koji se razvlaci, a ivice mu ostaju iste.
static func frame(ci: CanvasItem, tex: Texture2D, r: Rect2, left := 4, top := 4, right := 4, bottom := 5) -> void:
	RenderingServer.canvas_item_add_nine_patch(ci.get_canvas_item(), r, Rect2(Vector2.ZERO, tex.get_size()), tex.get_rid(),
		Vector2(left, top), Vector2(right, bottom))


static func sprig(ci: CanvasItem, cx: float, cy: float, i := 1) -> void:
	ci.draw_texture_rect_region(SPRIGS, Rect2(cx - 6, cy - 6, 13, 13), Rect2(13 * (i % 3), 0, 13, 13))


static func key(ci: CanvasItem, x: float, y: float, label: String, w := 11) -> void:
	frame(ci, KEY, Rect2(x, y, w, 12), 2, 2, 2, 4)
	text(ci, x + w / 2 + 1, y + 2, label, INK, false, 1)


static func arrow_key(ci: CanvasItem, x: float, y: float, dir: String) -> void:
	frame(ci, KEY, Rect2(x, y, 11, 12), 2, 2, 2, 4)
	var t := KEY_ARROWS[dir]
	ci.draw_texture(t, Vector2(x + 5 - t.get_width() / 2, y + 5 - t.get_height() / 2))
