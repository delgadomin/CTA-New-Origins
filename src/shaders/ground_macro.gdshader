shader_type canvas_item;

uniform float macro_strength : hint_range(0.0, 0.16) = 0.08;
uniform float macro_scale : hint_range(0.001, 0.05) = 0.008;
uniform sampler2D macro_noise : repeat_enable;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	// Low-frequency noise based on world position (not screen).
	float n = texture(macro_noise, world_pos * macro_scale).r;
	n = n * 2.0 - 1.0;
	col.rgb *= (1.0 + macro_strength * n);
	COLOR = col;
}