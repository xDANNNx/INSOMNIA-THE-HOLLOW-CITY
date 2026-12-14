@tool
extends Control
@export var paper := false:
    set(value):
        paper = value
        queue_redraw()
func _draw():
    var r := Rect2(Vector2.ZERO,size)
    draw_rect(Rect2(Vector2(4,5),size),Color(0,0,0,.55))
    draw_rect(r,Color("#253237"))
    draw_rect(r.grow(-2),Color("#9DB4C0"),false,2)
    if paper:
        draw_rect(r.grow(-6),Color("#D8E2DC"))
    for x in [5,size.x-9]:
        for y in [5,size.y-9]:
            draw_rect(Rect2(x,y,4,4),Color("#D8E2DC"))
