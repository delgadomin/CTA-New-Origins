shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture;

uniform float vignette_strength : hint_range(0.0, 1.0) = 0.3;
uniform float grain_strength : hint_range(0.0, 0.2) = 0.05;
uniform vec3 color_tint = vec3(1.0, 1.0, 1.0);
uniform float saturation : hint_range(0.0, 2.0) = 0.85;

void fragment() {
	vec4 col = texture(SCREEN_TEXTURE, SCREEN_UV);
	// Saturation.
	float gray = dot(col.rgb, vec3(0.299, 0.587, 0.114));
	col.rgb = mix(vec3(gray), col.rgb, saturation);
	// Tint.
	col.rgb *= color_tint;
	// Vignette.
	vec2 center = UV - vec2(0.5);
	float dist = length(center);
	float vig = smoothstep(0.8, 0.3, dist);
	col.rgb *= mix(1.0 - vignette_strength, 1.0, vig);
	// Grain.
	float grain = (fract(sin(dot(UV, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) * grain_strength;
	col.rgb += grain;
	COLOR = col;
}