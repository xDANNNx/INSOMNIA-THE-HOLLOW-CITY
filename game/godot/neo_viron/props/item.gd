extends Sprite2D
signal state_changed(active: bool)
@export var active_texture: Texture2D
var inactive_texture: Texture2D
var active := false
func _ready() -> void:
    inactive_texture = texture
func interact() -> void:
    active = not active
    texture = active_texture if active else inactive_texture
    if has_node("Light"):
        $Light.visible = active
    state_changed.emit(active)
