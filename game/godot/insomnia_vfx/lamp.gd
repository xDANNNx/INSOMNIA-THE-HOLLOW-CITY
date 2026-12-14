extends PointLight2D
@export var brightness := 1.25
@export var flicker := true
@export var radius := 164.0
@export var soft_pulse := false
var age := 0.0
func _ready():
    var grad := Gradient.new()
    grad.offsets=PackedFloat32Array([0,.22,.66,1])
    grad.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.72),Color(1,1,1,.14),Color.TRANSPARENT])
    var tex := GradientTexture2D.new()
    tex.width=256
    tex.height=256
    tex.fill=GradientTexture2D.FILL_RADIAL
    tex.fill_from=Vector2(.5,.5)
    tex.fill_to=Vector2(1,.5)
    tex.gradient=grad
    texture=tex
    _process(0)
func _process(dt):
    age+=dt
    texture_scale=radius/128
    energy=brightness
    if flicker: energy*=.94+.04*sin(age*8)+.02*sin(age*15)
    if soft_pulse: energy*=.8+.2*sin(age*3)
