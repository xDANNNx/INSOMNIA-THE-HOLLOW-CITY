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
}
