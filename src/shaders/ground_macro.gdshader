shader_type canvas_item;

uniform float macro_strength : hint_range(0.0, 0.3) = 0.12;
uniform float macro_scale : hint_range(0.001, 0.05) = 0.008;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	// Low-frequency noise based on screen/world position.
	float n = sin(FRAGCOORD.x * macro_scale) * cos(FRAGCOORD.y * macro_scale);
	n = n * 0.5 + 0.5;
	col.rgb *= (1.0 - macro_strength + macro_strength * n);
	COLOR = col;
}