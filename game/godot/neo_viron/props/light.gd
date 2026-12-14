extends PointLight2D
func _ready() -> void:
    var ramp := Gradient.new()
    ramp.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.24),Color.TRANSPARENT])
    ramp.offsets = PackedFloat32Array([0.0,0.46,1.0])
    var glow := GradientTexture2D.new()
    glow.width = 512
    glow.height = 512
    glow.fill = GradientTexture2D.FILL_RADIAL
    glow.fill_from = Vector2(0.5,0.5)
    glow.fill_to = Vector2(1.0,0.5)
    glow.gradient = ramp
    texture = glow
