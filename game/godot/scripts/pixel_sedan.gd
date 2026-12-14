extends StaticBody2D
class_name PixelSedan
## Imported isometric sedan sprite with a solid collision footprint and hard shadow caster.

@export var sprite_scale := Vector2(0.48, 0.48)

func _ready() -> void:
	z_index = 0
	var sprite := Sprite2D.new()
	sprite.name = "VintageSedanSprite"
	sprite.texture = load("res://insomnia_hollow_city_assets_godot48/assets/sprites/props/prop_vintage_sedan.png")
	sprite.scale = sprite_scale
	sprite.position = Vector2(0, -7)
	add_child(sprite)

	var collision := CollisionShape2D.new()
	collision.name = "SedanCollision"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(106.0, 58.0)
	collision.shape = shape
	collision.rotation = -0.22
	add_child(collision)

	var occluder := LightOccluder2D.new()
	occluder.name = "SedanShadowOccluder"
	var polygon := OccluderPolygon2D.new()
	polygon.polygon = PackedVector2Array([
		Vector2(-53, -17), Vector2(-16, -34), Vector2(46, -19),
		Vector2(54, 2), Vector2(16, 29), Vector2(-48, 13)
	])
	occluder.occluder = polygon
	add_child(occluder)
