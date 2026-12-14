extends Node2D
## Chapter 03 — canonical Vance interrogation and the single-subject camera reveal.

const PALETTE := {"light": Color("#94B0B7"), "mid": Color("#4A707A"), "shadow": Color("#1C3144"), "deep": Color("#0B131E")}
var player: PlayerController
var interview_position := Vector2(260, 204)
var monitor_position := Vector2(530, 126)
var status_label: Label
var prompt_label: Label
var dialogue_started := false
var footage_reviewed := false
var safehouse_exit := Vector2(82, 286)

func _ready() -> void:
	y_sort_enabled = true
	NoirWorldTreatment.install(self)
	IsoWorldKit.install(self, "police_interview")
	GameState.set_value("CurrentChapter", 3)
	QuestManager.start_quest("Q03_VANCE_INTERROGATION")
	player = PlayerController.new()
	player.position = Vector2(90, 286)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 18.0
	collision.shape = shape
	player.add_child(collision)
	add_child(player)
	var camera := Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 640
	camera.limit_bottom = 360
	player.add_child(camera)
	var layer := CanvasLayer.new()
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(20, 12)
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", PALETTE.light)
	status_label.text = "NEW-VERON POLICE  /  INTERVIEW ROOM"
	layer.add_child(status_label)
	prompt_label = Label.new()
	prompt_label.position = Vector2(20, 326)
	prompt_label.add_theme_font_size_override("font_size", 10)
	prompt_label.add_theme_color_override("font_color", PALETTE.mid)
	layer.add_child(prompt_label)
	DialogueManager.dialogue_completed.connect(_on_dialogue_completed)
	queue_redraw()

func _process(_delta: float) -> void:
	var near_interview := player.global_position.distance_to(interview_position) <= 34.0
	var near_monitor := player.global_position.distance_to(monitor_position) <= 34.0
	if not dialogue_started and not GameState.completed_quests.has("Q03_BLACKOUT_ESCAPE") and not GameState.values.get("Chapter03EscapeComplete", false):
		prompt_label.text = " "
	elif near_interview and not dialogue_started:
		prompt_label.text = "E / A  —  BEGIN INTERROGATION"
	elif near_monitor and dialogue_started and not footage_reviewed:
		prompt_label.text = "E / A  —  REVIEW SECURITY FOOTAGE"
	elif footage_reviewed and player.global_position.distance_to(safehouse_exit) <= 34.0:
		prompt_label.text = "E / A  —  LEAVE FOR MAYA'S SAFEHOUSE"
	else:
		prompt_label.text = ""
	if Input.is_action_just_pressed("interact"):
		if near_interview and not dialogue_started:
			dialogue_started = DialogueManager.start_dialogue("D04_VANCE_INTERROGATION")
			if dialogue_started:
				status_label.text = "INTERVIEW  /  QUESTIONING IN PROGRESS"
		elif near_monitor and dialogue_started and not footage_reviewed:
			_review_footage()
		elif footage_reviewed and player.global_position.distance_to(safehouse_exit) <= 34.0:
			get_tree().change_scene_to_file("res://scenes/chapter_04_safehouse.tscn")
	queue_redraw()

func _on_dialogue_completed(dialogue_id: String) -> void:
	if dialogue_id != "D04_VANCE_INTERROGATION":
		return
	QuestManager.complete_objective("Q03_VANCE_INTERROGATION", "attend_vance_interview")
	QuestManager.complete_objective("Q03_VANCE_INTERROGATION", "respond_to_kai_accusation")
	status_label.text = "EVIDENCE REVIEW  /  ONE SUBJECT RECORDED"

func _review_footage() -> void:
	if footage_reviewed:
		return
	footage_reviewed = true
	QuestManager.complete_objective("Q03_VANCE_INTERROGATION", "review_security_footage")
	GameState.add_evidence("omnicorp_camera_single_subject", "OmniCorp security footage", "The corridor recording shows one person entering and leaving: Alex Mercer.")
	GameState.set_value("Chapter03Complete", true)
	status_label.text = "CHAPTER 03 COMPLETE  /  PROJECT ASH"
	prompt_label.text = "THE RECORDING SHOWS ALEX ALONE"
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), PALETTE.deep)
	draw_rect(Rect2(18, 18, 604, 324), Color("#1C3144"))
	draw_rect(Rect2(42, 56, 250, 250), Color("#0B131E"))
	draw_rect(Rect2(52, 66, 230, 230), PALETTE.shadow)
	draw_rect(Rect2(312, 56, 276, 180), Color("#0B131E"))
	draw_rect(Rect2(322, 66, 256, 160), PALETTE.deep)
	draw_rect(Rect2(338, 82, 224, 126), Color("#1C3144"))
	draw_rect(Rect2(344, 88, 212, 114), Color("#0B131E"))
	draw_rect(Rect2(428, 104, 44, 82), Color("#4A707A", 0.22))
	draw_rect(Rect2(444, 116, 12, 58), PALETTE.light)
	draw_rect(Rect2(446, 108, 8, 8), PALETTE.light)
	draw_rect(Rect2(338, 244, 224, 18), PALETTE.shadow)
	draw_string(ThemeDB.fallback_font, Vector2(54, 48), "DETECTIVE VANCE", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.mid)
	draw_string(ThemeDB.fallback_font, Vector2(330, 52), "CAMERA  /  LAB CORRIDOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, PALETTE.mid)
	if footage_reviewed:
		draw_rect(Rect2(340, 84, 220, 122), Color("#4A707A", 0.12), false, 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(360, 194), "SUBJECT COUNT: 01", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, PALETTE.light)
	draw_rect(Rect2(18, 18, 604, 324), Color("#4A707A", 0.55), false, 1.0)
