shader_type canvas_item;

uniform float fade_strength : hint_range(0.0, 1.0) = 0.5;
uniform vec2 player_screen_pos = vec2(0.0, 0.0);
uniform float radius_px = 120.0;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	float d = distance(FRAGCOORD.xy, player_screen_pos);
	float t = smoothstep(radius_px * 0.5, radius_px, d);
	// Dithered fade: pixels closer to player become more transparent.
	float alpha = mix(fade_strength, 1.0, t);
	col.a *= alpha;
	COLOR = col;
}