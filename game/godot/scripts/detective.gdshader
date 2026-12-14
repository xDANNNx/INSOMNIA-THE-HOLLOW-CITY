shader_type canvas_item;
render_mode unshaded;
void fragment() {
	vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x * 4.0, 0.0);
	vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y * 4.0);
	float edge = max(max(texture(TEXTURE, UV+dx).a, texture(TEXTURE, UV-dx).a),
	                 max(texture(TEXTURE, UV+dy).a, texture(TEXTURE, UV-dy).a));
	if (COLOR.a < 0.5) {
		COLOR = vec4(vec3(11.,19.,30.)/255.,step(0.5, edge));
	} else {
		COLOR = vec4(COLOR.rgb * 1.43,1.0);
	}
}
