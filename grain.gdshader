shader_type canvas_item;

uniform float grain_amount : hint_range(0.0, 0.3) = 0.05;
uniform float scan_amount : hint_range(0.0, 0.3) = 0.04;
uniform float dark_amount : hint_range(0.0, 1.0) = 0.2;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	float g = hash(floor(uv * vec2(320.0, 180.0)) + floor(TIME * 24.0));
	float scan = sin(uv.y * 180.0 * 3.14159265) * 0.5 + 0.5;
	float d = length(uv - vec2(0.5));
	float a = g * grain_amount + scan * scan_amount + smoothstep(0.4, 0.85, d) * dark_amount;
	COLOR = vec4(0.0, 0.0, 0.0, clamp(a, 0.0, 1.0));
}
