extends Node2D
class_name NoirWorldTreatment
## Shared visual treatment for every chapter: restrained 2:1 isometric floor
## seams, hard pixel clusters, and drifting dust in the canonical four-colour palette.

const LIGHT := Color("#D8E2DC")
const MID := Color("#9DB4C0")
const SHADOW := Color("#5C6B73")
const DEEP := Color("#253237")

var _clock := 0.0
var _dust: Array[Vector2] = []

static func install(target: Node) -> NoirWorldTreatment:
	var treatment := NoirWorldTreatment.new()
	treatment.name = "NoirWorldTreatment"
	treatment.z_index = -10
	target.add_child(treatment)
	return treatment

func _ready() -> void:
	for i in range(18):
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
	# Fine 64x32 diamond seams reinforce the game's oblique ground plane
	# without replacing each chapter's authored room geometry.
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
			draw_polyline(diamond, Color(seam, 0.18), 1.0)
	# Sparse, low-contrast dust catches the cold ambient light.
	for i in range(_dust.size()):
		var p := _dust[i]
		var pulse := 0.28 + 0.18 * sin(_clock * 1.4 + float(i) * 0.7)
		var c := Color(MID, pulse) if i % 4 == 0 else Color(LIGHT, pulse * 0.55)
		draw_rect(Rect2(p.floor(), Vector2(1, 1)), c)
	# Architectural edge ticks provide a restrained graphic frame.
	for x in range(24, 620, 64):
		draw_rect(Rect2(float(x), 20.0, 5.0, 1.0), Color(SHADOW, 0.28))
