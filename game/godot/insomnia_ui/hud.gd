extends Control
signal move_changed(direction: Vector2)
signal action_pressed(action: String)
signal dialogue_finished
signal menu_changed(open: bool)
const BASE = "res://insomnia_ui/"
var PIX: Font
var AR: Font
const D = Color("#253237")
const M = Color("#5C6B73")
const B = Color("#9DB4C0")
const W = Color("#D8E2DC")
const ORIGIN = Vector2(114,430)
const KEYS = {"attack":Vector2(852,433),"interact":Vector2(735,450),"sneak":Vector2(812,326),"pause":Vector2(900,52)}
@export var arabic := true
@export var touch_controls := true
var stats := Vector3(88,60,74)
var axis := Vector2.ZERO
var finger := -2
var held := {}
var icons := {}
var menu := false
var dialogue := false
var face: Texture2D
var speaker := ""
var body := Label.new()
var elapsed := 0.0

func _ready():
    PIX = load(BASE+"fonts/VironTerminal.ttf") as Font
    AR = load(BASE+"fonts/NotoKufiArabic-Regular.ttf") as Font
    process_mode = Node.PROCESS_MODE_ALWAYS
    for icon in ["health","insomnia","stamina","attack","interact","sneak","pause"]:
        icons[icon] = load(BASE+"icons/"+icon+".png")
    size = Vector2(960,540)
    get_viewport().size_changed.connect(fit)
    fit()
    add_child(body)
    body.mouse_filter = MOUSE_FILTER_IGNORE
    body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    body.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
    body.add_theme_color_override("font_color",D)
    body.hide()

func fit():
    var v := get_viewport_rect().size
    scale = Vector2.ONE * minf(v.x/960,v.y/540)
    position = (v-size*scale)/2

func set_stats(health:float,insomnia:float,stamina:float):
    stats = Vector3(health,insomnia,stamina).clamp(Vector3.ZERO,Vector3.ONE*100)
    queue_redraw()

func reset_input():
    finger = -2
    held.clear()
    axis = Vector2.ZERO
    move_changed.emit(axis)
    queue_redraw()

func _notification(what):
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_inside_tree():
        reset_input()

func say(id:String,who:String,line:String):
    reset_input()
    dialogue = true
    speaker = who
    face = load(BASE+"portraits/"+id+".png")
    body.position = Vector2(90 if arabic else 238,392)
    body.size = Vector2(630,106)
    body.add_theme_font_override("font",AR if arabic else PIX)
    body.add_theme_font_size_override("font_size",18 if arabic else 20)
    body.text_direction = Control.TEXT_DIRECTION_RTL if arabic else Control.TEXT_DIRECTION_LTR
    body.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if arabic else HORIZONTAL_ALIGNMENT_LEFT
    body.text = line
    body.visible_ratio = 0
    elapsed = 0
    body.visible = not menu
    queue_redraw()

func advance():
    if body.visible_ratio < 1:
        elapsed = 999
        body.visible_ratio = 1
    else:
        dialogue = false
        body.hide()
        queue_redraw()
        dialogue_finished.emit()

func toggle_menu():
    reset_input()
    menu = not menu
    body.visible = dialogue and not menu
    menu_changed.emit(menu)
    queue_redraw()

func _process(dt):
    if dialogue and not menu and body.visible_ratio < 1:
        elapsed += dt
        body.visible_ratio = minf(1,elapsed*32/maxi(1,body.text.length()))

func frame(r:Rect2,ink:Color=D):
    draw_rect(Rect2(r.position+Vector2(4,5),r.size),Color(0,0,0,.55))
    draw_rect(r,D)
    draw_rect(r.grow(-2),B,false,2)
    draw_rect(r.grow(-6),ink)
    for x in [r.position.x+5,r.end.x-9]:
        for y in [r.position.y+5,r.end.y-9]:
            draw_rect(Rect2(x,y,4,4),W)

func label_at(p:Vector2,en:String,ar:String,width:int,col:Color=W,n:int=20):
    draw_string(AR if arabic else PIX,p,ar if arabic else en,HORIZONTAL_ALIGNMENT_CENTER,width,n if not arabic else int(n*.83),col)

func disc(p:Vector2,r:float,on:bool):
    draw_circle(p,r,D)
    draw_circle(p,r-3,W if on else B,false,2)
    draw_circle(p,r-8,M if on else D)
    draw_circle(p,r-8,B if on else M,false,1)

func _draw():
    frame(Rect2(24,20,308,128))
    for i in 3:
        var y := 33+i*37
        var val := roundi(stats[i])
        draw_texture_rect(icons[["health","insomnia","stamina"][i]],Rect2(34,y,30,30),false)
        label_at(Vector2(68,y+17),["HEALTH","INSOMNIA","STAMINA"][i],["الصحة","الأرق","التحمل"][i],120,W,20)
        draw_string(PIX,Vector2(246,y+17),str(val)+"%",HORIZONTAL_ALIGNMENT_RIGHT,65,20,B)
        draw_rect(Rect2(74,y+23,236,6),M)
        draw_rect(Rect2(74,y+23,roundf(236.0*val/100),6),B if i==1 else W)
        for j in range(1,10):
            draw_rect(Rect2(74+roundi(23.6*j),y+23,2,6),D)
    if menu:
        draw_rect(Rect2(0,0,960,540),Color(0.03,.06,.1,.75))
        frame(Rect2(288,96,384,348))
        draw_string(PIX,Vector2(298,162),"INSOMNIA",HORIZONTAL_ALIGNMENT_CENTER,364,40,W)
        for i in 3:
            frame(Rect2(320,192+74*i,320,56),M if i==0 else D)
            label_at(Vector2(320,227+74*i),["RESUME","LANGUAGE","TOUCH  "+("ON" if touch_controls else "OFF")][i],["متابعة","تغيير اللغة","اللمس  "+("مفعّل" if touch_controls else "متوقف")][i],320)
        return
    if dialogue:
        frame(Rect2(64,324,832,188),W)
        var x := 744 if arabic else 88
        draw_rect(Rect2(x-3,351,134,134),D)
        draw_texture_rect(face,Rect2(x,354,128,128),false)
        draw_rect(Rect2(90 if arabic else 238,342,630,40),D)
        label_at(Vector2(90 if arabic else 238,369),speaker,speaker,630)
        draw_string(PIX,Vector2(100 if arabic else 822,498),"...",HORIZONTAL_ALIGNMENT_LEFT,40,20,D)
        return
    if touch_controls:
        disc(ORIGIN,80,finger!=-2)
        for i in 8:
            draw_rect(Rect2(ORIGIN+Vector2.RIGHT.rotated(i*PI/4)*63-Vector2(2,2),Vector2(4,4)),B)
        disc(ORIGIN+axis*47,32,true)
    for key in KEYS:
        if touch_controls or key=="pause":
            var r := radius(key)
            disc(KEYS[key],r,key in held.values())
            draw_texture_rect(icons[key],Rect2(KEYS[key]-Vector2.ONE*r*.61,Vector2.ONE*r*1.22),false)

func radius(key:String)->float:
    return 52 if key=="attack" else (32 if key=="pause" else 42)

func steer(p:Vector2):
    axis = ((p-ORIGIN)/47).limit_length()
    if axis.length()<.13:
        axis = Vector2.ZERO
    move_changed.emit(axis)
    queue_redraw()

func pointer(id:int,p:Vector2,down:bool,drag:bool):
    if drag:
        if id==finger:
            steer(p)
            return true
        return held.has(id)
    if not down:
        var used := held.has(id) or id==finger
        held.erase(id)
        if id==finger:
            finger = -2
            steer(ORIGIN)
        queue_redraw()
        return used
    if menu:
        for i in 3:
            if Rect2(320,192+74*i,320,56).has_point(p):
                if i==0:
                    toggle_menu()
                elif i==1:
                    arabic = not arabic
                    action_pressed.emit("language")
                else:
                    touch_controls = not touch_controls
                queue_redraw()
        return true
    if dialogue:
        advance()
        return true
    if touch_controls and p.distance_to(ORIGIN)<=84 and finger==-2:
        finger=id
        steer(p)
        return true
    for key in KEYS:
        if (touch_controls or key=="pause") and p.distance_to(KEYS[key])<=radius(key):
            if key=="pause":
                toggle_menu()
            else:
                held[id]=key
                action_pressed.emit(key)
            queue_redraw()
            return true
    return false

func _input(e:InputEvent):
    if e.device == InputEvent.DEVICE_ID_EMULATION:
        return
    var used := false
    if e is InputEventScreenTouch or e is InputEventScreenDrag:
        var drag := e is InputEventScreenDrag
        used = pointer(e.index,(e.position-position)/scale,false if drag else e.pressed,drag)
    elif e is InputEventMouseButton and e.button_index==1:
        used = pointer(-1,(e.position-position)/scale,e.pressed,false)
    elif e is InputEventMouseMotion and finger==-1:
        used = pointer(-1,(e.position-position)/scale,false,true)
    elif e is InputEventKey and e.pressed and not e.echo:
        if e.keycode==KEY_ESCAPE and not dialogue:
            toggle_menu()
            used=true
        elif dialogue and e.keycode in [KEY_ENTER,KEY_SPACE]:
            advance()
            used=true
    if used:
        get_viewport().set_input_as_handled()
