shader_type spatial;
// L'eau des bassins, jacuzzis et aquariums (genre 0 : surface vue de dessus, 1 : la vitre d'un aquarium, 2 : reflets d'eau qui dansent sur un mur)
render_mode cull_disabled, shadows_disabled;
uniform int genre = 0; uniform vec3 teinte : source_color = vec3(0.10, 0.45, 0.55); uniform float remous = 0.0;
varying vec3 q;
void vertex() { q = VERTEX; }
float n(vec2 p, float t) { float s = 0.0; for (int i = 0; i < 3; i++) { p = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 1.35 + vec2(1.7, 0.4) * float(i); s += abs(sin(p.x + sin(p.y * 1.3 + t))); } return s / 3.0; }
void fragment() {
	float t = TIME; vec2 p = genre == 0 ? q.xz : q.xy; float c = pow(1.0 - n(p * 4.2 + t * 0.25, t * 1.1), 3.0);
	if (genre == 0) { float e = remous * smoothstep(0.45, 0.15, n(p * 7.0 - t * 1.4, t * 5.0)); ALBEDO = mix(teinte * 0.45, vec3(0.92), clamp(e, 0.0, 0.85)); EMISSION = teinte * (0.35 + 2.2 * c); ALPHA = 0.80 + 0.2 * e; ROUGHNESS = 0.06 + e * 0.5; NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(sin(p.x * 9.0 + t * 2.0), 0.0, cos(p.y * 8.0 - t * 1.7), 0.0)).xyz * 0.07); }
	else if (genre == 1) { ALBEDO = teinte * 0.3; EMISSION = teinte * (0.10 + 0.12 * c); ALPHA = 0.26; ROUGHNESS = 0.05; SPECULAR = 0.6; }
	else { ALBEDO = vec3(0.0); EMISSION = teinte * c * 1.6; ALPHA = c * 0.55 * smoothstep(0.5, 0.2, abs(UV.x - 0.5)) * smoothstep(0.5, 0.2, abs(UV.y - 0.5)); ROUGHNESS = 1.0; SPECULAR = 0.0; }
}
