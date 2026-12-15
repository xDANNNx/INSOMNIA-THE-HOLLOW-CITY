extends Node
const ROOT = "res://insomnia_audio/"
const MUSIC = ["01_Cadence","02_Seven_Rules","03_Project_Ash","04_Web_of_Lies","05_Ghosts","06_The_Pit","07_Ascent","08_Mirror"]
const AMBIENCE = ["Apartment_Clock","Rain_Alley","Metro","OmniCorp","Clinic_Pipes","Basement","Control_Room","Tower_Roof"]
@export_range(0,1) var music_volume := .7
@export_range(0,1) var ambience_volume := .6
@export_range(0,1) var sfx_volume := .8
@export_range(0,1) var heart_volume := .55
@export_range(0,100) var insomnia := 60.0
@export var heartbeat := false
@export_range(.05,8) var fade_seconds := 1.8
var beds := []
var voices := []
var current := [-1,-1]
var gains := [[0.0,0.0],[0.0,0.0]]
var last := {}
var countdown := 0.0
var cursor := 0
var _last_chapter := -1
var _last_place := ""
# Existing loops reused for analogous locations; no synthetic new recordings.
const SCENE_AMBIENCE := {
    "district": "Rain_Alley",
    "chapter_01_apartment": "Apartment_Clock", "chapter_01_street": "Rain_Alley",
    "chapter_01_metro": "Metro", "chapter_01_omnicorp": "OmniCorp",
    "chapter_01_clinic": "Clinic_Pipes", "chapter_01_fire": "Rain_Alley",
    "chapter_01_brawl": "Rain_Alley", "chapter_02_basement": "Basement",
    "chapter_02_financial_district": "Rain_Alley", "chapter_02_omnicorp": "OmniCorp",
    "chapter_03_car_chase": "Rain_Alley", "chapter_03_metro": "Metro",
    "chapter_03_office": "OmniCorp", "chapter_03_police_interview": "OmniCorp",
    "chapter_04_hospital_basement": "Clinic_Pipes", "chapter_04_safehouse": "Apartment_Clock",
    "chapter_04_sewer_approach": "Clinic_Pipes", "chapter_05_hunting_ghosts": "Rain_Alley",
    "chapter_06_betrayal_pit": "Basement", "chapter_07_ascending_hell": "OmniCorp",
    "chapter_08_mirror_fracture": "Control_Room", "Level_01_TheAlley": "Rain_Alley"
}
var spatial_voices: Array[AudioStreamPlayer2D] = []
var spatial_cursor := 0
var _last_scene_id := 0

static func resolve_ambience(scene_name: String, stage: int = -1) -> String:
    if scene_name == "chapter_05_hunting_ghosts":
        if stage == 1:
            return "Metro"
        if stage in [2, 3, 4]:
            return "Control_Room"
    return str(SCENE_AMBIENCE.get(scene_name, ""))

func player() -> AudioStreamPlayer:
    var p := AudioStreamPlayer.new()
    add_child(p)
    return p

func _ready():
    for i in 2:
        beds.append([player(),player()])
        for p in beds[i]: p.bus = &"Music" if i == 0 else &"Ambience"
    for i in 16: voices.append(player())
    for i in 8:
        var p := AudioStreamPlayer2D.new()
        p.bus = &"SFX"
        p.max_distance = 340.0
        p.attenuation = 1.0
        add_child(p)
        spatial_voices.append(p)

func change(group:int,clip:String):
    if clip.is_empty():
        current[group]=-1
        return
    var index:=0
    var file:=ROOT+("music/" if group==0 else "ambience/")+clip+".ogg"
    for j in 2:
        var old:AudioStreamPlayer=beds[group][j]
        if old.playing and old.stream.resource_path==file:
            current[group]=j
            return
    if gains[group][0]>gains[group][1]:index=1
    var p:AudioStreamPlayer=beds[group][index]
    var stream:=load(file) as AudioStreamOggVorbis
    if stream==null:return
    stream.loop=true
    p.stream=stream
    p.volume_db=-80
    gains[group][index]=0.0
    current[group]=index
    p.play()

func music(chapter:int):
    change(0,MUSIC[chapter-1] if chapter>=1 and chapter<=8 else "")

func ambience(place:String):
    if place in AMBIENCE or place=="":change(1,place)

func play_sfx(clip:String,pitch:=1.0,level:=1.0):
    var file:=ROOT+"sfx/"+clip+".wav"
    if voices.is_empty() or not ResourceLoader.exists(file):return
    var p:AudioStreamPlayer=voices[cursor]
    cursor=(cursor+1)%voices.size()
    p.stop()
    p.bus = &"Heartbeat" if clip.begins_with("heart") else &"SFX"
    p.stream=load(file)
    p.pitch_scale=clampf(pitch,.5,1.5)
    p.set_meta("level",level)
    p.set_meta("heart",clip.begins_with("heart"))
    update_voice(p)
    p.play()

func play_spatial(clip: String, at: Vector2, level: float = 1.0) -> void:
    var file := ROOT + "sfx/" + clip + ".wav"
    if spatial_voices.is_empty() or not ResourceLoader.exists(file):
        return
    var stream := load(file) as AudioStream
    if stream == null:
        return
    var p := spatial_voices[spatial_cursor]
    spatial_cursor = (spatial_cursor + 1) % spatial_voices.size()
    p.stop()
    p.global_position = at
    p.stream = stream
    p.volume_db = linear_to_db(maxf(.0001, clampf(level, 0.0, 1.0) * sfx_volume))
    p.play()

func update_voice(p:AudioStreamPlayer):
    var level:float=p.get_meta("level")*(heart_volume if p.get_meta("heart") else sfx_volume)
    p.volume_db=linear_to_db(maxf(.0001,level))

func variant(base:String):
    var n:=randi_range(1,4)
    if n==last.get(base,0):n=n%4+1
    last[base]=n
    play_sfx(base+str(n),randf_range(.96,1.04))

func step(surface:String):
    variant("step_"+surface)

func _process(delta):
    insomnia = float(GameState.values.get("Insomnia", 0.0))
    var scene := get_tree().current_scene
    var scene_id: int = scene.get_instance_id() if scene != null else 0
    if scene_id != _last_scene_id:
        _last_scene_id = scene_id
        for p in spatial_voices:
            p.stop()
        for p in voices:
            p.stop()
        countdown = 0.0
    var scene_name := scene.scene_file_path.get_file().get_basename() if scene != null else ""
    var active := SCENE_AMBIENCE.has(scene_name)
    var scene_stage: int = int(scene.get("stage")) if scene_name == "chapter_05_hunting_ghosts" else -1
    var place := resolve_ambience(scene_name, scene_stage)
    if scene_name == "district":
        place = ["Rain_Alley","Rain_Alley","Metro","Clinic_Pipes","Rain_Alley","Basement","OmniCorp","Control_Room"][int(scene.get("id"))]
    if place != _last_place:
        _last_place = place
        ambience(place)
    var health := float(GameState.values.get("Health", 100.0))
    heartbeat = active and (insomnia >= 50.0 or health <= 30.0)
    var chapter := int(GameState.values.get("CurrentChapter", 1)) if active else 0
    if chapter != _last_chapter:
        _last_chapter = chapter
        music(chapter)
    for g in 2:
        for i in 2:
            var p:AudioStreamPlayer=beds[g][i]
            if not p.playing:continue
            var value:=move_toward(float(gains[g][i]),1.0 if current[g]==i else 0.0,delta/maxf(.05,fade_seconds))
            gains[g][i]=value
            p.volume_db=linear_to_db(maxf(.0001,sin(value*PI*.5)*(music_volume if g==0 else ambience_volume)))
            if value==0 and current[g]!=i:p.stop()
    for v in voices:
        if v.playing:update_voice(v)
    if heartbeat:
        countdown-=delta
        if countdown<=0:
            var f:=clampf(maxf(insomnia,100.0-health)*.01,0,1)
            play_sfx("heart"+str(1+int(f>.49)+int(f>.79)),1.0,.55+.45*f)
            countdown=60.0/lerpf(57,126,f)
    else:
        countdown = 0.0
        for v in voices:
            if v.playing and bool(v.get_meta("heart", false)):
                v.stop()

func stop_all():
    heartbeat=false
    _last_chapter = -1
    _last_place = ""
    countdown = 0.0
    current=[-1,-1]
    gains=[[0.0,0.0],[0.0,0.0]]
    for child in get_children():
        if child is AudioStreamPlayer or child is AudioStreamPlayer2D:
            child.stop()
            child.stream=null

func _exit_tree():
    stop_all()
    # Let the threaded mixer retire queued stop requests on fast scene exits.
    OS.delay_msec(100)
