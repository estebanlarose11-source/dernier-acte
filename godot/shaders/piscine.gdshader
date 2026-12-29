shader_type spatial;
// L'eau d'une piscine posée à plat : on voit au travers le vrai fond carrelé, les parois et l'échelle de lumière (rien n'est creusé, tout est calculé).
render_mode shadows_disabled;
uniform vec3 taille = vec3(4.0, 1.5, 7.0); uniform vec3 eau : source_color = vec3(0.10, 0.52, 0.62); uniform float nuit = 0.0;
varying vec3 q; varying vec3 oeil;
void vertex() { q = VERTEX; oeil = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
float n(vec2 p, float t) { float s = 0.0; for (int i = 0; i < 3; i++) { p = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * p * 1.35 + vec2(1.7, 0.4) * float(i); s += abs(sin(p.x + sin(p.y * 1.3 + t))); } return s / 3.0; }
float v(vec2 p) { return n(p * 1.9, TIME * 0.7) * 0.7 + n(p * 5.3 + 4.0, TIME * 1.3) * 0.3; }
void fragment() {
	vec2 e = vec2(0.03, 0.0); float h = v(q.xz); vec3 no = normalize(vec3(h - v(q.xz + e.xy), 0.34, h - v(q.xz + e.yx)));
	vec3 d = refract(normalize(q - oeil), no, 0.75); vec3 b = taille * 0.5; vec3 o = vec3(q.x, 0.0, q.z);
	float fond = mix(taille.y * 0.62, taille.y, smoothstep(-0.25, 0.25, q.z / taille.z)); float ty = fond / max(-d.y, 0.05); float tx = (sign(d.x) * b.x - o.x) / (abs(d.x) < 1e-4 ? 1e-4 : d.x); float tz = (sign(d.z) * b.z - o.z) / (abs(d.z) < 1e-4 ? 1e-4 : d.z);
	float t = min(ty, min(tx, tz)); vec3 p = o + d * t; vec2 u = t == ty ? p.xz : (t == tx ? p.zy : p.xy); float m = t == ty ? 0.22 : 0.11;
	vec2 g = abs(fract(u / m) - 0.5); float jo = smoothstep(0.5, 0.47, max(g.x, g.y)); float va = fract(sin(dot(floor(u / m), vec2(12.98, 78.2))) * 43758.5);
	vec3 c = mix(vec3(0.50, 0.66, 0.68), vec3(0.62, 0.82, 0.84), va) * mix(0.72, 1.0, jo); if (t != ty && p.y > -0.22) c = mix(vec3(0.02, 0.10, 0.28), vec3(0.05, 0.22, 0.44), va) * mix(0.6, 1.0, jo);
	if (t == ty) c = mix(c, vec3(0.03, 0.12, 0.30), step(abs(p.x), 0.13) * step(abs(p.z), b.z - 0.7));
	float ca = pow(1.0 - n(p.xz * 3.1 + p.y, TIME * 0.9), 3.0); c *= 0.62 + 1.5 * ca; c = mix(eau * 0.42, c * mix(vec3(1.0), eau * 1.6, 0.55), exp(-t * 0.34));
	float bo = min(b.x - abs(q.x), b.z - abs(q.z)); c += vec3(0.10, 0.13, 0.13) * smoothstep(0.035, 0.0, bo);
	ALBEDO = c * 0.72; EMISSION = c * mix(0.06, 0.85, nuit) + eau * nuit * 0.25; NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(mix(vec3(0.0, 1.0, 0.0), no, 0.30), 0.0)).xyz); ROUGHNESS = 0.04; SPECULAR = 0.55;
}
