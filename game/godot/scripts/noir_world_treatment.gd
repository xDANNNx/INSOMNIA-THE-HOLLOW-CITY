extends Node2D
class_name NoirWorldTreatment
## Shared 2:1 isometric floor treatment and final four-colour screen quantizer.

const LIGHT := Color("#94B0B7")
const MID := Color("#4A707A")
const SHADOW := Color("#1C3144")
const DEEP := Color("#0B131E")

var _clock := 0.0
var _dust: Array[Vector2] = []

static func install(target: Node) -> NoirWorldTreatment:
	var treatment := NoirWorldTreatment.new()
	treatment.name = "NoirWorldTreatment"
	treatment.z_index = 1
	target.add_child(treatment)
	treatment._install_palette_pass(target)
	return treatment

func _install_palette_pass(target: Node) -> void:
	var palette_layer := CanvasLayer.new()
	palette_layer.name = "PixelNoirPalette"
	palette_layer.layer = 100
	target.add_child(palette_layer)

	var palette_rect := ColorRect.new()
	palette_rect.name = "FourColorQuantizer"
	palette_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	palette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var palette_material := ShaderMaterial.new()
	palette_material.shader = load("res://shaders/pixel_noir_4color.gdshader") as Shader
	palette_rect.material = palette_material
	palette_layer.add_child(palette_rect)

func _ready() -> void:
	for i in range(6):
		_dust.append(Vector2(float((i * 97 + 41) % 620 + 10), float((i * 53 + 17) % 340 + 10)))
	queue_redraw()

func _process(delta: float) -> void:
	_clock += delta
	for i in range(_dust.size()):
		var p := _dust[i]
		p.y -= delta * (3.0 + float(i % 4))
		p.x += sin(_clock * 0.55 + float(i)) * delta * 2.0
		if p.y < 8.0:
			p.y = 350.0
			p.x = float((i * 97 + int(_clock * 7.0)) % 620 + 10)
		_dust[i] = p
	queue_redraw()

func _draw() -> void:
	# A strict 2:1 diamond grid. The chapter's authored geometry remains visible below.
	for row in range(-1, 13):
		for col in range(-1, 12):
			var center := Vector2(float(col * 64 + (row % 2) * 32), float(row * 32 + 16))
			var diamond := PackedVector2Array([
				center + Vector2(32, 0),
				center + Vector2(64, 16),
				center + Vector2(32, 32),
				center + Vector2(0, 16),
				center + Vector2(32, 0)
			])
			var seam := SHADOW if (row + col) % 3 == 0 else DEEP
			draw_polyline(diamond, seam, 1.0)
			# Tiny hard-edged floor chips make the plane read as pixel-art masonry.
			if (row * 7 + col * 3) % 11 == 0:
				draw_rect(Rect2(center + Vector2(-2, 1), Vector2(3, 1)), SHADOW)

	for i in range(_dust.size()):
		var p := _dust[i]
		var c := MID if i % 3 == 0 else LIGHT
		draw_rect(Rect2(p.floor(), Vector2(1, 1)), c)

	# Repeated stepped edge marks imply modular brutalist architecture.
	for x in range(24, 620, 64):
		draw_rect(Rect2(float(x), 20.0, 5.0, 1.0), SHADOW)
