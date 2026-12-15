extends Node2D

const Art = preload("res://scripts/noir_art.gd")
var kind := ""
var width := 40
var visited := false
var marker := ""

func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-width*.48,0),Vector2(0,-width*.22),Vector2(width*.48,0),Vector2(0,width*.10)]),Color("#253237"))
	if kind in Art.PROPS:
		Art.prop(self,kind,0,3,width)
	else:
		Art.asset_prop(self,kind,Vector2.ZERO,width,visited)
	if marker != "":
		var y := -74 if kind != "stairs" else -95
		draw_rect(Rect2(-12,y,24,17),Color("#253237"))
		draw_rect(Rect2(-12,y,24,17),Art.M if visited else Art.L,false)
		draw_string(ThemeDB.fallback_font,Vector2(-11,y+13),"+" if visited else marker,HORIZONTAL_ALIGNMENT_CENTER,22,12,Art.L)
		draw_line(Vector2(0,y+17),Vector2(0,y+24),Art.L,2)

