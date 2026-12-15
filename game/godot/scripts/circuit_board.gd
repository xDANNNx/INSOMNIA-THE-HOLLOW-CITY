extends Control
## Three manipulable trays. Legal shuffles always have an inverse.
signal restored
const L := Color("#D8E2DC")
const M := Color("#9DB4C0")
const S := Color("#5C6B73")
const D := Color("#253237")
var kind := 0
var cells: Array[int] = []
var cursor := 4
var first := -1
var history: Array[int] = []
var moves := 0

func start(case_id: int, source: int) -> void:
	kind = [0,1,1,0,2,2,0,1][case_id]
	cursor = 4
	first = -1
	history.clear()
	cells.clear()
	for i in 9:
		cells.append(1 if kind == 0 else i)
	var rng := RandomNumberGenerator.new()
	rng.seed = 183+case_id*53+source
	for i in range(5+case_id+source*2):
		var tile := rng.randi_range(0,8)
		if kind == 2:
			var blank := cells.find(8)
			var options := neighbors(blank)
			if history.size() > 0:
				options.erase(history.back())
			tile = options[rng.randi_range(0,options.size()-1)]
			history.append(blank)
		else:
			history.append(tile)
		apply(tile)
	if first >= 0:
		first = -1
		history.pop_back()
	if solved():
		history.append(8 if kind == 2 else 0)
		apply(0 if kind != 2 else 7)
		if kind == 1:
			history.append(1)
			apply(1)
	moves = 0
	visible = true
	queue_redraw()

func neighbors(index: int) -> Array[int]:
	var result: Array[int] = []
	for delta: int in [-3,-1,1,3]:
		var to := index+delta
		if to >= 0 and to < 9 and (absi(delta)==3 or to/3 == index/3):
			result.append(to)
	return result

func solved() -> bool:
	for i in 9:
		if cells[i] != (1 if kind == 0 else i):
			return false
	return true

func apply(tile: int) -> void:
	if kind == 0:
		cells[tile] ^= 1
		for n in neighbors(tile):
			cells[n] ^= 1
	elif kind == 1:
		if first < 0:
			first = tile
			return
		var other := cells[first]
		cells[first] = cells[tile]
		cells[tile] = other
		first = -1
	else:
		var blank := cells.find(8)
		if tile not in neighbors(blank):
			return
		cells[blank] = cells[tile]
		cells[tile] = 8
	moves += 1

func move_cursor(delta: int) -> void:
	cursor = (cursor+delta+9)%9
	queue_redraw()

func confirm() -> void:
	apply(cursor)
	queue_redraw()
	if solved():
		visible = false
		restored.emit()

func _draw() -> void:
	if cells.is_empty():
		return
	var ar := LocalizationManager.current_locale == "ar"
	var hints := ["Light all nine. Each press flips its neighbours too.","Sort 1–9. Select two records to exchange them.","Slide 1–8 into order. Leave the last slot empty."]
	if ar:
		hints = ["أضئ التسعة. كل ضغطة تعكس الخانات المجاورة أيضاً.","رتب من 1 إلى 9. اختر سجلين لتبديلهما.","حرك الأرقام بالترتيب من اليسار واترك الأخيرة فارغة."]
	draw_rect(Rect2(94,40,452,250),D)
	draw_rect(Rect2(94,40,452,250),M,false)
	draw_string(ThemeDB.fallback_font,Vector2(100,66),hints[kind],HORIZONTAL_ALIGNMENT_CENTER,440,14,L)
	for i in 9:
		var p := Vector2(249+(i%3)*49,82+(i/3)*49)
		var rect := Rect2(p,Vector2(44,44))
		draw_rect(rect,L if (cells[i] == 1 and kind == 0) or i == first else S)
		if kind != 0 and (kind != 2 or cells[i] != 8):
			draw_string(ThemeDB.fallback_font,p+Vector2(0,30),str(cells[i]+1),HORIZONTAL_ALIGNMENT_CENTER,44,21,D if first == i else L)
		if cursor == i:
			draw_rect(rect.grow(2),L,false,2)
			draw_rect(rect.grow(-2),D,false,2)
			draw_colored_polygon(PackedVector2Array([p+Vector2(4,4),p+Vector2(13,4),p+Vector2(4,13)]),D)
	draw_string(ThemeDB.fallback_font,Vector2(98,250),"W A S D   /   E     •     "+str(moves),HORIZONTAL_ALIGNMENT_CENTER,444,13,L)
	draw_string(ThemeDB.fallback_font,Vector2(98,272),"I   /   "+("رجوع" if ar else "Back"),HORIZONTAL_ALIGNMENT_CENTER,444,12,M)

