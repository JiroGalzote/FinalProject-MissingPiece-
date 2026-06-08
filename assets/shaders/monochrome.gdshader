shader_type canvas_item;

// Sample the screen behind this rect, convert to B&W
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform float contrast        : hint_range(0.5, 3.0) = 1.35;
uniform float brightness      : hint_range(-1.0, 1.0) = -0.05;
uniform float vignette_strength : hint_range(0.0, 2.0) = 0.55;
uniform float grain_strength  : hint_range(0.0, 0.1) = 0.016;

float rand(vec2 co) {
	return fract(sin(dot(co, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	// Read the actual rendered scene beneath this overlay
	vec4 col = texture(screen_texture, SCREEN_UV);

	// Perceptual grayscale
	float lum = dot(col.rgb, vec3(0.299, 0.587, 0.114));

	// Contrast & brightness
	lum = (lum - 0.5) * contrast + 0.5 + brightness;
	lum = clamp(lum, 0.0, 1.0);

	// Film grain
	float noise = rand(SCREEN_UV + vec2(TIME * 0.1, TIME * 0.07)) * 2.0 - 1.0;
	lum += noise * grain_strength;
	lum = clamp(lum, 0.0, 1.0);

	// Vignette — darkens edges
	vec2 uv_c = SCREEN_UV - 0.5;
	float vignette = 1.0 - dot(uv_c, uv_c) * vignette_strength * 2.0;
	lum *= clamp(vignette, 0.0, 1.0);

	COLOR = vec4(vec3(lum), 1.0);
}
