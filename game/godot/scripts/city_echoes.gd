extends Node2D
## Optional street recordings. Keep these separate from the ending's clue count.
const Art = preload("res://scripts/noir_art.gd")
# Floor contact, English, Arabic. Each recording is attached to an existing prop.
const TAPES := {
	"01_apartment":[158,227,"A message on my desk. That's my voice asking me not to go to work.","رسالة على مكتبي. هذا صوتي يطلب مني ألا أذهب للعمل."],
	"01_street":[462,267,"A cab radio keeps calling for a pickup at a demolished address.","راديو تاكسي يطلب سيارة إلى عنوان هُدم منذ سنوات."],
	"01_metro":[575,295,"The last call from this booth lasted exactly seven hours. No voices.","آخر مكالمة من هذا الهاتف استمرت سبع ساعات بلا صوت."],
	"01_omnicorp":[191,144,"Every missing employee signed the same form. In the same handwriting.","كل موظف مفقود وقّع نفس الاستمارة وبنفس الخط."],
	"01_clinic":[166,296,"The engine is cold. The tape in the dashboard is still turning.","المحرك بارد. شريط المسجل ما زال يدور."],
	"01_fire":[555,233,"A half-burned dispatch log. The alarm was cancelled before the fire.","سجل طوارئ محترق. أُلغي الإنذار قبل الحريق."],
	"02_basement":[236,223,"Someone scratched a frequency under the chair. 07.10.","أحدهم حفر تردداً تحت الكرسي. 07.10."],
	"02_financial_district":[119,253,"A receipt for a deposit made tomorrow. The account is mine.","إيصال إيداع بتاريخ الغد. الحساب باسمي."],
	"02_omnicorp":[400,295,"The copier kept the original. My picture, a stranger's name.","احتفظت آلة النسخ بالأصل. صورتي واسم شخص غريب."],
	"03_police_interview":[363,247,"Under the seat, a microphone wired straight through the floor.","ميكروفون تحت المقعد يمتد سلكه عبر الأرضية."],
	"03_metro":[213,245,"Inside the crate, a clock ticking backwards toward 07:10.","داخل الصندوق ساعة تعود عقاربها إلى السابعة وعشر دقائق."],
	"04_safehouse":[160,230,"A lullaby on a pocket recorder. I know the missing verse.","تهويدة على مسجل صغير. أعرف المقطع الناقص."],
	"04_hospital_basement":[111,179,"My chart lists no admission date. Only a wake-up time.","ملفي الطبي بلا تاريخ دخول. فقط موعد للاستيقاظ."],
	"04_sewer_approach":[506,207,"A voice below the grate repeats my footsteps one beat early.","صوت تحت المصرف يسبق خطواتي بنبضة واحدة."],
	"05_hunting_ghosts":[132,273,"The archive hum splits into two voices when I hold my breath.","طنين الأرشيف ينقسم إلى صوتين حين أحبس أنفاسي."],
	"06_betrayal_pit":[510,190,"A betting slip with both names crossed out. Nobody wins here.","ورقة رهان شُطب منها الاسمان. لا أحد يفوز هنا."],
	"07_ascending_hell":[498,270,"A service bell rings below me. This stairwell has no lower floor.","جرس خدمة يرن تحتي. لا طابق أسفل هذا الدرج."],
	"08_mirror_fracture":[548,272,"The final recording is silent until I stop breathing. Then it says my name.","التسجيل الأخير صامت حتى أحبس أنفاسي. عندها ينطق اسمي."]
}
var key: String
const LISTEN_RADIUS := 40.0
var actor: PlayerController
var contact: Vector2
var clock := 0.0
var playback := 0.0
var wet := false
var ripples: Array[Vector3] = []
var step := 0.0
var caption: Label
var marker: Button
var active := false
var film: Control
var radio := AudioStreamPlayer.new()

func _ready() -> void:
	name = "CityEchoes"
	key = get_parent().get_script().resource_path.get_file().get_basename().trim_prefix("chapter_")
	add_child(radio)
	radio.bus = "SFX"
	actor = get_parent().get("player") as PlayerController
	if not is_instance_valid(actor):
		set_process(false)
		set_process_unhandled_input(false)
		return
	wet = key in ["01_street","01_fire","01_clinic","01_brawl","04_sewer_approach"]
	if not TAPES.has(key):
		return
	caption = Label.new()
	marker = Button.new()
	contact = Vector2(TAPES[key][0],TAPES[key][1])
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	layer.add_child(marker)
	layer.add_child(caption)
	film = Control.new()
	film.clip_contents = true
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	film.position = Vector2(39,19)
	film.size = Vector2(110,56)
	film.draw.connect(_film_frame)
	layer.add_child(film)
	film.hide()
	marker.add_theme_font_size_override("font_size",11)
	marker.add_theme_color_override("font_color",Art.L)
	marker.pressed.connect(_listen)
	marker.focus_mode = Control.FOCUS_NONE
	marker.hide()
	caption.position = Vector2(149,19)
	caption.size = Vector2(452,56)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_font_size_override("font_size",12)
	caption.add_theme_color_override("font_color",Art.L)
	var box := StyleBoxFlat.new()
	box.bg_color = Art.D
	box.border_color = Art.M
	box.border_width_bottom = 2
	caption.add_theme_stylebox_override("normal",box)
	caption.hide()

func _unhandled_input(event: InputEvent) -> void:
	if active and event.is_action_pressed("listen") and not event.is_echo():
		_listen()
		get_viewport().set_input_as_handled()

func _listen() -> void:
	if not active or not is_instance_valid(actor) or actor.is_defeated or actor.is_hidden_in_spot or DialogueManager.is_presenting() or actor.position.distance_to(contact) > LISTEN_RADIUS:
		return
	GameState.puzzle_flags["echo_"+key] = true
	playback = 6.0
	radio.stream = _signal_tone()
	radio.play()
	var arabic := String(SettingsManager.get_setting("subtitle_language", "en")) == "ar"
	caption.text = TAPES[key][3 if arabic else 2]
	caption.text_direction = Control.TEXT_DIRECTION_RTL if arabic else Control.TEXT_DIRECTION_LTR
	var font := TypographyManager.dialogue_font(arabic)
	if font != null:
		caption.add_theme_font_override("font", font)
	GameState.state_changed.emit()

func _process(delta: float) -> void:
	if not is_instance_valid(actor):
		return
	clock += delta
	playback = maxf(0,playback-delta)
	if wet:
		step -= delta
		if actor.velocity.length() > 10 and step <= 0:
			ripples.append(Vector3(actor.position.x,actor.position.y,clock))
			step = 0.18 if actor.velocity.length() > 90 else 0.31
		while not ripples.is_empty() and clock-ripples[0].z > 0.55:
			ripples.pop_front()
	if TAPES.has(key):
		var allowed: bool = not actor.is_defeated and not actor.is_hidden_in_spot and not DialogueManager.is_presenting()
		if "stage" in get_parent():
			allowed = allowed and get_parent().get("stage") == 0
		if not allowed:
			radio.stop()
			playback = 0
		active = allowed and actor.position.distance_to(contact) <= LISTEN_RADIUS
		marker.visible = active and playback <= 0
		marker.position = contact - Vector2(15,71 + roundf(2*sin(clock*3)))
		var keys: Array = SettingsManager.get_keybinds("listen")
		var key_label := OS.get_keycode_string(int(keys[0])) if not keys.is_empty() else "Q"
		marker.text = key_label + " / RB  ♪" if not Input.get_connected_joypads().is_empty() else key_label + "  ♪"
		if GameState.puzzle_flags.has("echo_"+key):
			marker.text += " ✓"
		marker.size = Vector2(30,21)
		marker.position.x = contact.x - marker.size.x * 0.5
		marker.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
		caption.visible = playback > 0
		film.visible = caption.visible
		if film.visible:
			film.queue_redraw()
		caption.visible_ratio = clampf((6-playback)*0.85,0,1)
	queue_redraw()

# A moving, tightly framed memory beside the transcript, without blocking play.
func _film_frame() -> void:
	var index := TAPES.keys().find(key)
	var plates := [6,1,2,6,7,1,9,6,11,4,8,7,10,3,5,11,6,12]
	var t := 6-playback if not SettingsManager.get_setting("reduced_motion",false) and SettingsManager.get_setting("ambient_effects",true) else 2.0
	film.draw_set_transform(Vector2(-12-floorf(t*5),-18),0,Vector2(0.26,0.26))
	Art.vista(film,plates[index])
	film.draw_set_transform(Vector2.ZERO)
	if index in [1,4,7,16]:
		Art.prop(film,"car",138-floorf(t*27),54,72)
	elif index in [0,3,8,9,11,12,17]:
		Art.prop(film,"desk",87-floorf(t*3),55,64)
		Art.person(film,Vector2(25,55),"Cross" if index == 12 else "Vance")
	else:
		Art.person(film,Vector2(64,56),"Kai",true)
		for i in 3:
			film.draw_rect(Rect2(fmod(45*i+55*t,135)-10,0,6,56),Art.D)
	var shutter := 4+roundi(24*maxf(0,1-minf(t,playback)*3))
	for y in [0,56-shutter]:
		film.draw_rect(Rect2(0,y,110,shutter),Art.D)

func _draw() -> void:
	if key == "02_financial_district":
		Art.prop(self,"booth",119,253,51)
	elif key == "05_hunting_ghosts" and get_parent().get("stage") == 0:
		Art.prop(self,"boxes",132,273,66)
	elif key == "04_sewer_approach":
		draw_rect(Rect2(481,200,50,12),Art.D)
		for x in range(484,531,5):
			draw_rect(Rect2(x,201,2,10),Art.M)
	if playback > 0:
		for i in 22:
			var amp := 1 + int(absf(sin(clock*8+i*1.7))*6)
			draw_rect(Rect2(contact.x-22+i*2,contact.y-51-amp,1,amp*2),Art.L)
	if not SettingsManager.get_setting("ambient_effects",true):
		return
	if wet:
		if not bool(SettingsManager.get_setting("particles", true)):
			return
		var density := clampf(float(SettingsManager.get_setting("effect_density", 0.55)), 0.0, 1.0)
		for r in ripples:
			var radius := roundf((clock-r.z)*23)
			for side in [-1,1]:
				draw_line(Vector2(r.x-radius,r.y),Vector2(r.x,r.y+side*radius*0.5),Art.M)
				draw_line(Vector2(r.x,r.y+side*radius*0.5),Vector2(r.x+radius,r.y),Art.M)
		if key != "01_street":
			for i in range(roundi(52.0 * density)):
				var y := int(clock*210+i*83)%360
				var x := (i*193+640-y/4)%640
				draw_line(Vector2(x,y),Vector2(x-1,y+4),Art.M)
		if key == "01_fire":
			for i in range(roundi(31.0 * density)):
				var rise := int(clock*28+i*17)%113
				draw_rect(Rect2(81+(i*47)%157+int(sin(i+clock)*6)+rise/5,130-rise,2,2),Art.L)
	elif key.ends_with("metro"):
		for x in range(42,610,24):
			draw_rect(Rect2(x,191,5,2),Art.L if (x/24+int(clock*6))%6 == 0 else Art.M)
	else:
		for i in 22:
			var y := int(fmod(clock*6+i*73,151))
			draw_rect(Rect2((i*197)%622+8+int(sin(clock+i)*6),y+35,1,1),Art.L if i%5==0 else Art.M)


# Shortwave tuning noise followed by a different three-note station ID per tape.
func _signal_tone() -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.mix_rate = 11025
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	var rng := RandomNumberGenerator.new()
	rng.seed = key.hash()
	var samples := PackedByteArray()
	samples.resize(22050)
	var frequencies := [293.66,349.23,440.0,523.25,587.33]
	var sequence := [rng.randi()%5,rng.randi()%5,rng.randi()%5]
	for i in 11025:
		var t := float(i)/11025
		var v := rng.randf_range(-1,1)*exp(-12*t)*0.11
		if t >= 0.1:
			var beat := (t-0.1)/0.3
			var phase := fmod(beat,1.0)
			var hz: float = frequencies[sequence[int(beat)]]
			v += 0.12*sin(TAU*hz*t)*sin(PI*phase)*exp(-2*phase)
		samples.encode_s16(i*2,int(v*32767))
	sound.data = samples
	return sound
