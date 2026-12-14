extends Node2D
enum State {CLEAR, SUSPICIOUS, ALERT}
@export var state:State = State.SUSPICIOUS:
    set(v):
        state=v
        elapsed=0
        queue_redraw()
@export var height := 64.0
@export var reduced_motion := false
var elapsed := 0.0
func _ready():
    z_index = 20
func _process(dt):
    elapsed+=dt
    if state and not reduced_motion: queue_redraw()
func _draw():
    if state==State.CLEAR:return
    var y := -height
    if not reduced_motion: y -= roundf(7*exp(-elapsed*9)+sin(elapsed*4)*1.5)
    draw_set_transform(Vector2(0,y))
    var ink := Color("#253237")
    var paper := Color("#D8E2DC")
    var bg := ink if state==1 else paper
    var fg := paper if state==1 else ink
    draw_rect(Rect2(-14,-17,28,34),ink)
    draw_rect(Rect2(-12,-15,24,30),fg)
    draw_rect(Rect2(-10,-13,20,26),bg)
    for k in 4:
        draw_rect(Rect2(-6+k*1.5,16+k*2,12-k*3,2),fg)
    var glyph := [14,17,1,6,4,0,4] if state==1 else [14,14,14,4,4,0,4]
    for row in 7:
        for col in 5:
            if glyph[row] & (16>>col):
                draw_rect(Rect2(col*3-7,row*3-10,3,3),fg)
