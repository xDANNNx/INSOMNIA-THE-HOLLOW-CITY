extends Node2D
signal finished
enum Kind {SMOKE, RAIN, SPARKS, DUST, IMPACT, SWING, BLOCK, RIPPLE, DODGE}
@export var kind: Kind
@export var area := Vector2(960,540)
@export_range(0,2,0.05) var intensity := 1.0
@export var autoplay := true
@export var free_after := false
@export var direction := Vector2.RIGHT
@export var seed_value := 0
var ATLAS: Texture2D
const ICE = Color("#D8E2DC")
const BLUE = Color("#9DB4C0")
const LIFE = [0,0,0.66,0,0.25,0.24,0.38,0.42,0.45]
var age := 0.0
var _quality_density := 1.0
var _quality_visible := true
var _playing := false

func _apply_quality() -> void:
    var atmospheric := kind in [Kind.SMOKE, Kind.RAIN, Kind.DUST]
    _quality_density = clampf(float(SettingsManager.get_setting("effect_density", 0.55)), 0.0, 1.0)
    _quality_visible = bool(SettingsManager.get_setting("particles", true)) and (not atmospheric or bool(SettingsManager.get_setting("ambient_effects", true))) and _quality_density > 0.0
    if LIFE[kind] <= 0 and _playing:
        set_process(_quality_visible)
    queue_redraw()
var particles: Array[Vector4] = []
var rng := RandomNumberGenerator.new()
func _ready():
    ATLAS = load("res://insomnia_vfx/Atlas.png") as Texture2D
    texture_filter = TEXTURE_FILTER_NEAREST
    if seed_value: rng.seed = seed_value
    else: rng.randomize()
    SettingsManager.settings_changed.connect(_apply_quality)
    if autoplay: play(direction)
    else:
        hide()
        set_process(false)
    _apply_quality()

func play(facing := Vector2.RIGHT):
    direction = facing.normalized() if facing != Vector2.ZERO else Vector2.RIGHT
    age = 0
    _playing = true
    particles.clear()
    for i in [12,550,60,150,36,0,48,0,30][kind]:
        particles.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
    show()
    set_process(true)
    _apply_quality()

func _process(dt):
    age += dt
    if LIFE[kind]>0 and age>=LIFE[kind]:
        _playing = false
        hide()
        set_process(false)
        finished.emit()
        if free_after: queue_free()
    else: queue_redraw()

func sprite(row:int,t:float,pos:Vector2,w:float,alpha:float,angle:=0.0,flip:=false):
    draw_set_transform(pos.round(),angle,Vector2(-1 if flip else 1,1))
    draw_texture_rect_region(ATLAS,Rect2(-w/2,-w/2,w,w),Rect2(128*clampi(int(t*4),0,3),128*row,128,128),Color(1,1,1,clampf(alpha,0,1)))
    draw_set_transform(Vector2.ZERO)

func _draw():
    if intensity<=0 or not _quality_visible or ATLAS == null: return
    var t:float = age/maxf(LIFE[kind],0.001)
    var gain := minf(intensity,1.0)
    if kind==Kind.SWING:
        sprite(2,t,Vector2.ZERO,92,gain,direction.angle(),true)
    elif kind==Kind.IMPACT:
        sprite(1,t,Vector2.ZERO,68,gain,direction.angle())
    elif kind==Kind.RIPPLE:
        sprite(3,t,Vector2.ZERO,42,gain)
    elif kind==Kind.BLOCK:
        for j in 2:
            var r := 16+12*t+j*4
            draw_arc(Vector2.ZERO,r,direction.angle()-1.15,direction.angle()+1.15,10,Color(ICE,(1-t)*gain),3-j)
    for i in mini(particles.size(),ceili(particles.size()*intensity*.5*_quality_density)):
        var q := particles[i]
        match kind:
            Kind.RAIN:
                var phase := fposmod(q.z+age*(.84+q.w*.67),1)
                var depth := area.y*(.45+.55*q.y)
                var p := Vector2(fposmod(area.x*q.x-phase*depth*.27,area.x),depth*phase)-area*.5
                if phase>.84 and i%3==0:
                    var end := Vector2(fposmod(area.x*q.x-.84*depth*.27,area.x),depth*.84)-area*.5
                    sprite(3,(phase-.84)/.16,end,14+12*q.y,.55*gain)
                elif phase<=.84 or i%3!=0:
                    draw_line(p.round(),(p+Vector2(-.27,1)*(5+12*q.w)).round(),Color(BLUE,(.16+.44*q.w)*gain),1)
            Kind.SMOKE:
                var u := fposmod(age*(.31+.2*q.z)+q.x,1)
                sprite(0,u,Vector2(sin(q.w*TAU+u*3)*12*u+17*u,-14-54*u),36+u*46,sin(u*PI)*.64*gain,0,q.y>.5)
            Kind.DUST:
                var p := Vector2(fposmod(q.x*area.x+age*9+8*sin(q.z*TAU+age),area.x),fposmod(q.y*area.y-age*(3+q.w*12),area.y))-area*.5
                draw_rect(Rect2(p.round(),Vector2.ONE*(1+int(q.z>.75))),Color(ICE,(.26+.22*sin(age*2+q.y*TAU))*gain))
            _:
                var speed := (55+q.y*165)
                var v := direction.rotated((q.x-.5)*(TAU if kind==Kind.IMPACT else 2.8))*speed
                if kind==Kind.DODGE:
                    var p := Vector2(-direction.x*45*t+q.z*27-13,-q.y*19*sin(t*PI)+8*q.w)
                    draw_rect(Rect2(p.round(),Vector2(3,2)),Color(BLUE,(1-t)*gain))
                else:
                    var grav := Vector2(0,430 if kind==Kind.SPARKS else 120)
                    var p := v*age+grav*age*age*.5
                    draw_line(p.round(),(p-(v+grav*age)*.032).round(),Color(ICE if q.w>.4 else BLUE,(1-t)*gain),1+int(q.y>.8))
