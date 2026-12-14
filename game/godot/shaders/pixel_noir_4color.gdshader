shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
	vec4 source = texture(screen_tex, SCREEN_UV);
	float luminance = dot(source.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 mapped;
	if (luminance < 0.129) {
		mapped = vec3(0.0431, 0.0745, 0.1176); // #0B131E
	} else if (luminance < 0.302) {
		mapped = vec3(0.1098, 0.1922, 0.2667); // #1C3144
	} else if (luminance < 0.547) {
		mapped = vec3(0.2902, 0.4392, 0.4784); // #4A707A
	} else {
		mapped = vec3(0.5804, 0.6902, 0.7176); // #94B0B7
	}
	COLOR = vec4(mapped, 1.0);
}
