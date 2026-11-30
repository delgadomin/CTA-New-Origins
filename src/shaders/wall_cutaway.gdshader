shader_type canvas_item;

// World position of the player's feet, updated each frame.
uniform vec2 player_world_pos = vec2(0.0, 0.0);
uniform bool cutaway_enabled = true;
uniform float cutaway_radius = 96.0;
uniform float min_alpha = 0.28;

varying vec2 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV) * COLOR;
	if (cutaway_enabled && tex_color.a > 0.01) {
		// Center the cutaway slightly below player's feet so walls in front (higher Y) fade out.
		vec2 focus = player_world_pos + vec2(0.0, 18.0);
		float dist = distance(v_world_pos, focus);
		// Only fade pixels that are near the player and visually in front or overlapping the character body
		if (v_world_pos.y > player_world_pos.y - 36.0 && dist < cutaway_radius) {
			float t = smoothstep(cutaway_radius * 0.45, cutaway_radius, dist);
			tex_color.a *= mix(min_alpha, 1.0, t);
		}
	}
	COLOR = tex_color;
}
