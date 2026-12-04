class_name WorldGlance
extends Control
## A look at the world map from inside a town (Lehan's streets, Aubermont, Oggal): the known lands,
## the roads and where the party is, as on the world map screen, but only to look at. Travelling
## is still done by leaving town. Placed over the screen at the world map's own size, so the
## map's coordinates hold. `town`: the name of the town's own plan, for the button that goes back
## to it ("" when the place has none).

signal closed
signal to_plan

const WorldScreen := preload("res://scripts/screens/world.gd")
const MAP_RECT := Rect2(20, 52, 600, 370)

var town := ""
var here := ""   # where the party is, in words (else the map's name for its location)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Ui.place(self, Rect2(0, 0, 640, 480))
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.45)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	Ui.place(shade, Rect2(0, 0, 640, 480))
	Ui.frame(self, Rect2(10, 8, 620, 464))
	Ui.title(self, "The Known Lands", Vector2(0, 14), 24, 640, HORIZONTAL_ALIGNMENT_CENTER)
	Ui.frame(self, MAP_RECT.grow(4), Color("#2a1c0e"), Color("#a07a40"), 2)
	Ui.image(self, "world_map", MAP_RECT)
	var layer: Control = WorldScreen.MapLayer.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)
	Ui.place(layer, MAP_RECT)
	for key in Game.known:
		var loc: Dictionary = Game.LOCATIONS[key]
		var at: Vector2 = loc.at
		var lbl := Label.new()
		lbl.text = loc.name
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_color_override("font_color", Ui.INK)
		lbl.add_theme_color_override("font_outline_color", Color(0.93, 0.86, 0.7, 0.9))
		lbl.add_theme_constant_override("outline_size", 4)
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		layer.add_child(lbl)
		Ui.place(lbl, Rect2(at.x - 70, at.y + 11, 140, 20))
	var where: String = here if here != "" else Game.LOCATIONS[Game.location].name
	Ui.label(self, "The party is in %s. Leave by the road to travel." % where, Vector2(24, 440), 12, Ui.DIM, 380)
	var x := 556
	Ui.btn(self, "Close", Rect2(x, 432, 64, 30), func(): closed.emit(), "Back to the street (M / Esc)")
	if town != "":
		Ui.btn(self, "Town plan", Rect2(x - 94, 432, 88, 30), func(): to_plan.emit(), "The plan of %s" % town)
