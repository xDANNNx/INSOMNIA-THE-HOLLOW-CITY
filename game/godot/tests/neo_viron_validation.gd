extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func settle() -> void:
	for i in range(5):
		await physics_frame

func check_ground(scene: Node) -> void:
	var count := 0
	for child in scene.get_children():
		if not child is NeoVironGround:
			continue
		var ground := child as NeoVironGround
		count += 1
		assert(ground.tile_set.tile_size == Vector2i(64, 32))
		assert(ground.tile_set.tile_shape == TileSet.TILE_SHAPE_ISOMETRIC)
		assert(not ground.get_used_cells().is_empty())
		assert(not ground.collision_enabled and not ground.navigation_enabled)
		assert(ground.z_index < 0)
		# Sample tile coverage at regular points, including all four rectangle edges.
		for y in range(int(ground.bounds.position.y), int(ground.bounds.end.y), 8):
			for x in range(int(ground.bounds.position.x), int(ground.bounds.end.x), 8):
				assert(ground.surface_at(ground.to_global(Vector2(x, y))) == ground.surface)
		assert(ground.surface_at(ground.to_global(ground.bounds.end)) == "")
	assert(count > 0)

# Runtime regression: exactly one floor for each ordinary stage; none for
# full-screen vista/cutscene stages. Verify the actual material at its center.
func check_stage_ground(scene: Node2D, stage: int, expected: String) -> void:
	scene.set("stage", stage)
	var active: Array[NeoVironGround] = []
	for child in scene.get_children():
		if child is NeoVironGround and not child.active_stages.is_empty():
			if child.visible:
				active.append(child as NeoVironGround)
			else:
				assert(child.surface_at(child.to_global(child.bounds.get_center())) == "")
	assert(active.size() == (0 if expected.is_empty() else 1))
	assert(NeoVironWorld.has_stage_ground(scene) == (not expected.is_empty()))
	if not expected.is_empty():
		var ground := active[0]
		assert(ground.surface == expected)
		assert(ground.surface_at(ground.to_global(ground.bounds.get_center())) == expected)
		assert(NeoVironWorld.material_for(scene) == expected)
	var edges := scene.get_node("WorldEdges") as StaticBody2D
	assert(edges.collision_layer == 1 and edges.get_child_count() == 4)
	for child in edges.get_children():
		assert(child is CollisionShape2D and child.shape is RectangleShape2D)

func check_stage_props(chapter: Node2D, stage_index: int, expected_count: int) -> void:
	var active_count := 0
	for child in chapter.get_children():
		if not child.has_meta("neo_prop_stages"):
			continue
		var active: bool = child.get_meta("neo_prop_stages").has(stage_index)
		assert(child.visible == active)
		var sprite := child.get_child(0) as Sprite2D
		assert(sprite != null and sprite.texture != null and sprite.region_enabled)
		assert(is_zero_approx(sprite.position.y + sprite.region_rect.size.y * sprite.scale.y * 0.5))
		if active:
			active_count += 1
		if child is StaticBody2D:
			var collider := child.get_node("Footprint") as CollisionPolygon2D
			var occluder := child.get_node("ShadowFootprint") as LightOccluder2D
			assert(collider.disabled == (not active))
			assert(occluder.visible == active)
			assert(collider.polygon == occluder.occluder.polygon)
	assert(active_count == expected_count)

func run() -> void:
	root.get_node("SaveManager").set("_restoring_checkpoint", true)
	for material in ["wet", "concrete", "ceramic", "metal", "wood", "carpet", "industrial", "paving"]:
		var tex := NeoVironWorld.texture(NeoVironWorld.ROOT + material + ".png")
		assert(tex != null and tex.get_size() == Vector2(640, 360))
		assert(NeoVironWorld.texture(NeoVironWorld.ROOT + material + ".png") == tex)
	change_scene_to_file("res://scenes/chapter_01_apartment.tscn")
	await settle()
	var apartment := current_scene as Node2D
	assert(NeoVironWorld.sound_material(apartment, Vector2(89,184)) == "concrete")
	assert(NeoVironWorld.sound_material(apartment, Vector2(110,278)) == "wood")
	var wardrobe := apartment.get_node("Wardrobe") as StaticBody2D
	assert(wardrobe != null and wardrobe.get_child_count() == 3)
	assert(wardrobe.get_child(1) is CollisionPolygon2D)
	assert(wardrobe.get_child(2) is LightOccluder2D)
	assert(apartment.y_sort_enabled)
	change_scene_to_file("res://scenes/chapter_03_office.tscn")
	await settle()
	assert(current_scene.get_node("Desk520") is StaticBody2D)
	assert(current_scene.get_node("Chair476") is StaticBody2D)
	assert(NeoVironWorld.sound_material(current_scene, Vector2(78,278)) == "carpet")
	change_scene_to_file("res://scenes/chapter_04_safehouse.tscn")
	await settle()
	assert(current_scene.get_node("MapDesk") is StaticBody2D)
	assert(current_scene.get_node("Locker") is StaticBody2D)
	assert(current_scene.get_node("Chair") is StaticBody2D)
	for scene_name in ["chapter_01_apartment", "chapter_01_metro", "chapter_01_omnicorp", "chapter_01_brawl", "chapter_01_clinic", "chapter_01_fire", "chapter_02_basement", "chapter_02_omnicorp", "chapter_03_metro", "chapter_03_office", "chapter_03_police_interview", "chapter_04_hospital_basement", "chapter_04_safehouse", "chapter_01_street", "chapter_02_financial_district", "chapter_03_car_chase", "chapter_04_sewer_approach"]:
		assert(change_scene_to_file("res://scenes/" + scene_name + ".tscn") == OK)
		await settle()
		check_ground(current_scene)
		if scene_name in ["chapter_02_financial_district", "chapter_03_car_chase", "chapter_04_sewer_approach"]:
			var ground := current_scene.get_node("GroundLayer") as NeoVironGround
			var backdrop := current_scene.get_node("VistaBackdrop") as Node2D
			assert(backdrop.z_index < ground.z_index and ground.modulate.a == 1.0)
		if scene_name == "chapter_01_street":
			var ground := current_scene.get_node("GroundLayer") as NeoVironGround
			assert(ground.material_only and ground.modulate.a == 0.0)
			assert(NeoVironWorld.sound_material(current_scene, Vector2(254, 289)) == "wet")
	var stage_cases := {
		"chapter_05_hunting_ghosts": ["concrete", "metal", "industrial", "metal", "concrete", ""],
		"chapter_06_betrayal_pit": ["industrial", "industrial", "concrete", "concrete", "concrete", "concrete", "concrete", "concrete", "concrete", "concrete"],
		"chapter_07_ascending_hell": ["", "carpet", "carpet", "carpet", "carpet"],
		"chapter_08_mirror_fracture": ["industrial", "concrete", "metal", "", "industrial", "industrial", "industrial"]
	}
	for scene_name in stage_cases:
		assert(change_scene_to_file("res://scenes/" + scene_name + ".tscn") == OK)
		await settle()
		var chapter := current_scene as Node2D
		chapter.set_process(false)
		var expected_materials: Array = stage_cases[scene_name]
		for stage_index in range(expected_materials.size()):
			check_stage_ground(chapter, stage_index, String(expected_materials[stage_index]))
			await settle()
			var counts := {"chapter_05_hunting_ghosts": [3, 0, 1, 1, 1, 0], "chapter_06_betrayal_pit": [4, 4, 2, 2, 2, 2, 2, 2, 2, 2], "chapter_07_ascending_hell": [0, 0, 0, 1, 1], "chapter_08_mirror_fracture": [0, 0, 0, 0, 0, 0, 0]}
			check_stage_props(chapter, stage_index, int(counts[scene_name][stage_index]))
		if scene_name == "chapter_05_hunting_ghosts":
			chapter.set("stage", 0)
			chapter.set("file_step", 1)
			chapter.call("_update_prop_frames")
			assert(bool(chapter.get_node("FileCabinet0").get_meta("neo_prop_alt")))
			assert(not bool(chapter.get_node("FileCabinet1").get_meta("neo_prop_alt")))
		if scene_name == "chapter_07_ascending_hell":
			assert(bool(chapter.get_node("TowerSecurity").get_meta("neo_prop_alt")))
	print("Neo-Viron floor and footprint validation passed")
	quit()
