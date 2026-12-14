shader_type canvas_item;
render_mode unshaded;

// Quantizes each imported sprite independently. This keeps the four-color
// treatment stable without sampling an empty screen buffer from another canvas.
uniform vec4 color_0 : source_color = vec4(0.043, 0.075, 0.118, 1.0);
uniform vec4 color_1 : source_color = vec4(0.110, 0.192, 0.267, 1.0);
uniform vec4 color_2 : source_color = vec4(0.290, 0.439, 0.478, 1.0);
uniform vec4 color_3 : source_color = vec4(0.580, 0.690, 0.718, 1.0);

uniform float threshold_1 : hint_range(0.0, 1.0) = 0.125;
uniform float threshold_2 : hint_range(0.0, 1.0) = 0.288;
uniform float threshold_3 : hint_range(0.0, 1.0) = 0.530;

void fragment() {
	vec4 source = COLOR;
	if (source.a <= 0.0) {
		COLOR = source;
	} else {
		float luminance = dot(source.rgb, vec3(0.299, 0.587, 0.114));
		vec4 palette_color = color_0;
		if (luminance > threshold_3) {
			palette_color = color_3;
		} else if (luminance > threshold_2) {
			palette_color = color_2;
		} else if (luminance > threshold_1) {
			palette_color = color_1;
		}
		COLOR = vec4(palette_color.rgb, source.a);
	}
}
