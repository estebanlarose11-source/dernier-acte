shader_type sky;
uniform vec3 haut : source_color = vec3(0.2, 0.4, 0.8);
uniform vec3 bas : source_color = vec3(0.7, 0.8, 0.95);
uniform vec3 lueur : source_color = vec3(1.0, 0.6, 0.3);   // du côté du soleil
uniform vec3 nuage : source_color = vec3(1.0);
uniform vec3 soleil = vec3(0.0, 1.0, 0.0);
uniform float etoiles = 0.0;
uniform float couvert = 0.45;
uniform sampler2D nuages : filter_linear, repeat_enable;   // vraies photos (tools/art/vraies_photos.py) : rouge lumière, vert où il y a un nuage, bleu ciel couvert
uniform float tour = 0.0;   // la photo tourne avec le soleil : les nuages restent éclairés du bon côté
float h2(vec2 p) { uvec2 q = uvec2(ivec2(floor(p + 0.5))) * uvec2(1597334673u, 3812015801u); return float((q.x ^ q.y) * 1597334673u) / 4294967295.0; }   // en entiers : avec sin(), deux cases voisines ne tombaient pas d'accord sur une vraie carte graphique, et on voyait des carrés
void sky() {
	vec3 d = EYEDIR; float y = max(d.y, 0.0); float s = max(0.0, dot(d, normalize(soleil)));
	vec3 c = mix(bas, haut, pow(y, 0.48)); c = mix(c, lueur, pow(s, 5.0) * 0.75 * (1.0 - y) + pow(s, 40.0) * 0.25);
	if (d.y > 0.015) {
		if (etoiles > 0.01 && !AT_CUBEMAP_PASS) { vec3 k = d * 260.0; vec3 g = floor(k); float e = h2(g.xy + g.z * 7.7); c += step(0.9972, e) * smoothstep(0.42, 0.05, length(fract(k) - 0.5)) * etoiles * (0.3 + 0.9 * fract(e * 971.0)) * smoothstep(0.05, 0.3, y); }
		vec2 uv = vec2(0.595 + (atan(d.z, d.x) - tour) / TAU, clamp(acos(clamp(d.y, 0.0, 1.0)) / (PI * 0.5), 0.004, 0.996)); vec3 ph = textureLod(nuages, uv, 0.0).rgb;
		float cou = smoothstep(0.50, 0.95, couvert); float n = mix(ph.r, 0.15 + ph.b * 0.62, cou); float k = max(ph.g * 0.94, cou * 0.97) * smoothstep(0.0, 0.10, d.y);
		vec3 w = nuage * mix(0.42, 1.22, n); w = mix(w, w * bas * 1.25, (1.0 - n) * 0.45); w = mix(w, lueur * mix(0.7, 1.5, n), pow(s, 6.0) * 0.6 * (1.0 - cou * 0.6)); c = mix(c, w, k);
	}
	if (!AT_CUBEMAP_PASS) { float lu = max(0.0, dot(d, normalize(vec3(0.35, 0.55, -0.5)))); c += vec3(0.95, 0.97, 1.0) * smoothstep(0.99965, 0.99975, lu) * etoiles; }
	if (d.y < 0.0) c = mix(bas, bas * 0.45, smoothstep(0.0, -0.25, d.y));
	COLOR = c + (AT_CUBEMAP_PASS ? vec3(0.0) : LIGHT0_COLOR * LIGHT0_ENERGY * smoothstep(0.99985, 0.99995, s) * 6.0 * step(etoiles, 0.5));
}
