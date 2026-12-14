shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_nearest;
uniform float strength : hint_range(0.0,1.0) = 0.6;
uniform bool reduced_motion = false;
float hash(vec2 p){
    return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);
}
void fragment(){
    vec2 uv=SCREEN_UV;
    float s=strength*strength;
    float tick=reduced_motion?0.0:floor(TIME*9.0);
    float line=hash(vec2(floor(uv.y*46.0),tick));
    float shift=reduced_motion?0.0:step(.95,line)*(line-.975)*.66*s;
    uv.x+=shift;
    vec3 rgb=texture(scene,uv).rgb;
    float split=reduced_motion?0.0:SCREEN_PIXEL_SIZE.x*3.0*s;
    rgb.r=texture(scene,uv+vec2(split,0.0)).r;
    rgb.b=texture(scene,uv-vec2(split,0.0)).b;
    float grain=hash(floor(FRAGCOORD.xy/2.0)+tick)-.5;
    rgb+=s*(grain*.095-.032*mod(floor(FRAGCOORD.y),2.0));
    rgb*=1.0-s*.82*smoothstep(.22,.73,length(uv-.5));
    COLOR=vec4(rgb,1.0);
}
