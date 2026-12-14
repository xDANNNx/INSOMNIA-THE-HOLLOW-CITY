shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
    float l = dot(textureLod(screen_texture, SCREEN_UV, 0.0).rgb, vec3(0.299,0.587,0.114));
    vec3 ink = l > 0.53 ? vec3(216.,226.,220.) :
        l > 0.288 ? vec3(157.,180.,192.) :
        l > 0.125 ? vec3(92.,107.,115.) : vec3(37.,50.,55.);
    vec3 original = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;
    COLOR = vec4(mix(original, ink / 255.0, 0.18), 1.0);
}
