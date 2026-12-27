shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Une colonne de fumée vue de loin : un seul panneau tourné vers la caméra, du bruit qui monte et que le vent couche.
uniform vec3 teinte : source_color = vec3(0.10, 0.10, 0.11);
uniform vec3 braise : source_color = vec3(1.0, 0.42, 0.12);
uniform float force = 1.0;
global uniform float nuit;
varying float loin;
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 4; i++) { s += a * n(p); p = p * 2.03 + 7.1; a *= 0.5; } return s; }
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz; vec3 d = normalize((CAMERA_POSITION_WORLD - c) * vec3(1, 0, 1)); vec3 r = vec3(d.z, 0.0, -d.x);
	vec3 w = c + r * VERTEX.x + vec3(0, VERTEX.y, 0); loin = distance(CAMERA_POSITION_WORLD, c); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment() {
	float y = 1.0 - UV.y; float x = UV.x - 0.5 - 0.20 * y * y; float l = mix(0.045, 0.30, pow(y, 0.7)); float t = TIME * 0.11;
	float b = fbm(vec2(UV.x * 5.0 - y * 1.2, y * 9.0 - t * 9.0)); float g = fbm(vec2(UV.x * 13.0 + 3.0, y * 24.0 - t * 17.0));
	float a = smoothstep(l, l * 0.25, abs(x + (b - 0.5) * 0.16 * (0.3 + y))) * smoothstep(0.18, 0.62, b * 0.75 + g * 0.45) * smoothstep(1.0, 0.45, y) * smoothstep(0.0, 0.012, y);
	vec3 c = mix(teinte * 0.7, teinte * 2.4, g) * mix(1.0, 0.16, nuit); c += braise * smoothstep(0.10, 0.0, y) * mix(0.8, 2.4, nuit);
	ALBEDO = c; ALPHA = clamp(a * force * 0.93, 0.0, 1.0) * smoothstep(3.0, 14.0, loin);
}
