extends ColorRect
@export_range(0,100) var insomnia := 60.0:
    set(value):
        insomnia=clampf(value,0,100)
        sync()
@export var reduced_motion := false:
    set(value):
        reduced_motion=value
        sync()
func _ready():
    sync()
func sync():
    if not is_node_ready():return
    visible=insomnia>0
    material.set_shader_parameter("strength",insomnia*.01)
    material.set_shader_parameter("reduced_motion",reduced_motion)
