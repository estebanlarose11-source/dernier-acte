shader_type spatial;
// La ville vue de très loin : une boîte par bâtiment, avec ses toits, ses rangées de fenêtres et, la nuit, ses lumières
#include "ville.gdshaderinc"
varying vec3 q; varying vec3 no; varying vec3 ta; varying flat float al;
void vertex() { ta = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz)); q = (VERTEX + 0.5) * ta; no = NORMAL; al = fract(MODEL_MATRIX[3].x * 0.317 + MODEL_MATRIX[3].z * 0.731); }
float hh(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23)) + al * 41.0) * 43758.5); }
void fragment() {
	vec3 c = COLOR.rgb; float toit = step(0.5, no.y); c = mix(c, ta.y > 24.0 ? vec3(0.20, 0.20, 0.21) : mix(vec3(0.17, 0.18, 0.21), vec3(0.34, 0.16, 0.11), step(0.55, al)), toit);
	vec2 u = vec2(abs(no.x) > 0.5 ? q.z : q.x, q.y) / vec2(2.6, 3.1); vec2 k = floor(u); vec2 f = fract(u); vec2 w = fwidth(u);
	float fe = smoothstep(0.24 - w.x, 0.24 + w.x, f.x) * smoothstep(0.76 + w.x, 0.76 - w.x, f.x) * smoothstep(0.25 - w.y, 0.25 + w.y, f.y) * smoothstep(0.80 + w.y, 0.80 - w.y, f.y); fe = mix(fe, 0.27, smoothstep(0.35, 0.9, max(w.x, w.y))) * (1.0 - toit);
	ALBEDO = mix(c, vec3(0.10, 0.13, 0.17), fe * 0.8) * mix(1.0, 0.42, nuit); ROUGHNESS = 0.9; SPECULAR = 0.2;
	float on = mix(step(0.62, hh(k)), 0.15, smoothstep(0.5, 1.2, max(w.x, w.y))); EMISSION = mix(vec3(1.0, 0.62, 0.28), vec3(0.75, 0.85, 1.0), step(0.86, hh(k + 7.0))) * fe * on * nuit * 1.9 + vec3(1.0, 0.55, 0.22) * nuit * 0.10 * exp(-q.y * 0.35) * (1.0 - toit);
}
