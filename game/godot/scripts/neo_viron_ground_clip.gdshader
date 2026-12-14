shader_type canvas_item;
uniform vec2 clip_origin;
uniform vec2 clip_end;
varying vec2 world_pos;
void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}
void fragment() {
    if (world_pos.x < clip_origin.x || world_pos.y < clip_origin.y || world_pos.x >= clip_end.x || world_pos.y >= clip_end.y) {
        discard;
    }
    // Retain material grain without competing with faces and readable objects.
    vec3 asphalt = vec3(0.145,0.196,0.216);
    vec3 slate = vec3(0.361,0.420,0.451);
    float tone = dot(COLOR.rgb,vec3(.25,.60,.15));
    float pool = mod(floor((world_pos.x+2.0*world_pos.y)/112.0),5.0);
    float light = pool == 2.0 ? .17 : .0;
    if (world_pos.y-clip_origin.y < 6.0) light -= .10;
    COLOR.rgb = mix(asphalt,slate,clamp(tone*.65+light,.0,1.0));
}
