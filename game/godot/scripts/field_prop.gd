extends Interactable
## The root is the object's contact with the floor. The optional height is
## applied only to the art (e.g. a mug resting on an existing desk).
var kind: String
var visual: Sprite2D
var actor: PlayerController
var flag: String

func _ready() -> void:
	super()
	actor = get_parent().get("player")
	flag = "field_" + get_parent().scene_file_path.get_file().get_basename() + "_" + kind
	interactable_id = flag
	evidence_id = ""
	one_shot = kind != "DeskLamp"
	var shape := CircleShape2D.new()
	shape.radius = INTERACTION_RADIUS
	var collider := CollisionShape2D.new()
	collider.shape = shape
	add_child(collider)
	activated.connect(_use)
	if GameState.puzzle_flags.get(flag,false):
		visual.call("interact")
		completed = one_shot

func can_interact() -> bool:
	return super() and not actor.is_defeated and not actor.is_hidden_in_spot and not DialogueManager.is_presenting()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and can_interact():
		interact()
		get_viewport().set_input_as_handled()

func _use(_id: String) -> void:
	visual.call("interact")
	GameState.puzzle_flags[flag] = bool(visual.get("active"))
	match kind:
		"Coffee":
			actor.stamina = minf(actor.MAX_STAMINA,actor.stamina+35.0)
			GameState.set_value("Stamina",actor.stamina)
			actor.stamina_changed.emit(actor.stamina,actor.MAX_STAMINA)
			GameState.set_value("Insomnia",minf(100.0,float(GameState.values.Insomnia)+5.0))
		"DeskLamp":
			InsomniaAudio.play_spatial("door_locker_locked",global_position,0.25)
		"Phone":
			InsomniaAudio.play_spatial("clue",global_position)
			var ar: bool = SettingsManager.get_setting("interface_language") == "ar"
			GameState.puzzle_flags["missed_call_seen"] = true
			get_parent().call("_show_status", "\u0660\u0667:10  /  C-4" if ar else "MISSED CALL  /  C-4  /  07:10")

static func place(scene: Node2D, asset: String, foot: Vector2, height: float, ratio: float) -> void:
	var item := (load("res://scripts/field_prop.gd") as GDScript).new() as Interactable
	item.name = asset
	item.position = foot
	item.set("kind",asset)
	var sprite := (load("res://neo_viron/props/"+asset+".tscn") as PackedScene).instantiate() as Sprite2D
	sprite.position.y = -height
	sprite.scale = Vector2.ONE*ratio
	item.add_child(sprite)
	item.set("visual",sprite)
	scene.add_child(item)
