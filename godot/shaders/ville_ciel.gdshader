shader_type sky;
uniform vec3 haut : source_color = vec3(0.2, 0.4, 0.8);
uniform vec3 bas : source_color = vec3(0.7, 0.8, 0.95);
uniform vec3 lueur : source_color = vec3(1.0, 0.6, 0.3);   // du côté du soleil
uniform vec3 nuage : source_color = vec3(1.0);
uniform vec3 soleil = vec3(0.0, 1.0, 0.0);
uniform float etoiles = 0.0;
uniform float couvert = 0.45;
uniform float derive = 0.0;
float h2(vec2 p) { uvec2 q = uvec2(ivec2(floor(p + 0.5))) * uvec2(1597334673u, 3812015801u); return float((q.x ^ q.y) * 1597334673u) / 4294967295.0; }   // en entiers : avec sin(), deux cases voisines ne tombaient pas d'accord sur une vraie carte graphique, et on voyait des carrés
float b(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float a = 0.5; float s = 0.0; for (int i = 0; i < 5; i++) { s += a * b(p); p = p * 2.03 + 17.3; a *= 0.5; } return s; }
void sky() {
	vec3 d = EYEDIR; float y = max(d.y, 0.0); float s = max(0.0, dot(d, normalize(soleil)));
	vec3 c = mix(bas, haut, pow(y, 0.48)); c = mix(c, lueur, pow(s, 5.0) * 0.75 * (1.0 - y) + pow(s, 40.0) * 0.25);
	if (d.y > 0.015) {
		if (etoiles > 0.01 && !AT_CUBEMAP_PASS) { vec3 k = d * 260.0; vec3 g = floor(k); float e = h2(g.xy + g.z * 7.7); c += step(0.9972, e) * smoothstep(0.42, 0.05, length(fract(k) - 0.5)) * etoiles * (0.3 + 0.9 * fract(e * 971.0)) * smoothstep(0.05, 0.3, y); }
		vec2 p = d.xz / (d.y + 0.12) * 0.9 + derive; float n = fbm(p); float o = fbm(p + normalize(soleil).xz * 0.25); float k = smoothstep(1.0 - couvert, 1.25 - couvert, n + 0.18) * smoothstep(0.015, 0.16, d.y);
		vec3 w = nuage * mix(0.55, 1.15, clamp((n - o) * 3.0 + 0.5, 0.0, 1.0)); w = mix(w, lueur * 1.3, pow(s, 6.0) * 0.6); c = mix(c, w, k * 0.85);
	}
	if (!AT_CUBEMAP_PASS) { float lu = max(0.0, dot(d, normalize(vec3(0.35, 0.55, -0.5)))); c += vec3(0.95, 0.97, 1.0) * smoothstep(0.99965, 0.99975, lu) * etoiles; }
	if (d.y < 0.0) c = mix(bas, bas * 0.45, smoothstep(0.0, -0.25, d.y));
	COLOR = c + (AT_CUBEMAP_PASS ? vec3(0.0) : LIGHT0_COLOR * LIGHT0_ENERGY * smoothstep(0.99985, 0.99995, s) * 6.0 * step(etoiles, 0.5));
}
