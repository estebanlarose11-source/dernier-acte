// La ville : réverbères calculés (la ville se répète tous les 84 × 62 m), sans une seule lampe en direct sur les murs.
global uniform float nuit;   // 0 en plein jour, 1 la nuit
const vec2 PAS = vec2(84.0, 62.0);
const vec3 SODIUM = vec3(1.0, 0.60, 0.28);
global uniform sampler2D pli_ville : filter_linear, repeat_disable;
// du monde vers le plan carré de la ville (scripts/pli.gd), hauteur comptée depuis la rue
vec3 aplat(vec3 w) {
	vec2 g = (w.xz + vec2(1260.0, 726.0)) / 4.0; vec2 t = vec2(631.0, 395.0); if (g.x < 0.0 || g.y < 0.0 || g.x > t.x - 1.0 || g.y > t.y - 1.0) return w;
	vec4 d = textureLod(pli_ville, (g + 0.5) / t, 0.0); return vec3(w.x + d.x, w.y - d.z, w.z + d.y);
}
vec3 reverberes(vec3 p, vec3 n) {
	if (nuit < 0.02) return vec3(0.0);
	p = aplat(p); if ( p.y > 12.0 || p.y < -20.0) return vec3(0.0);
	vec2 q = mod(p.xz + vec2(588.0, 372.0), PAS) - PAS * 0.5; vec2 s = sign(q); q = abs(q); vec2 m = n.xz * s; vec3 l = vec3(0.0);
	for (int i = 0; i < 2; i++) { vec2 a = i == 0 ? vec2(22.0, 25.0) : vec2(36.0, 9.0); vec3 v = vec3(a.x - q.x, 4.0 - p.y, a.y - q.y); float d = dot(v, v);
		if (d < 560.0) { float k = 1.0 - d / 560.0; l += SODIUM * k * k * (0.22 + 0.78 * max(0.0, dot(vec3(m.x, n.y, m.y), v) / sqrt(d))) / (0.35 + d * 0.055); } }
	return l * 1.5 * nuit;
}
// le reflet des réverbères et des vitrines sur le sol : une longue traînée quand c'est mouillé. oe : de l'œil vers le point ; lisse : 0 sec, 1 flaque
vec3 reflets(vec3 p, vec3 oe, float lisse) {
	if (nuit < 0.02) return vec3(0.0);
	vec3 f = aplat(p); vec3 v = normalize(aplat(p + oe * 3.0) - f); v.y = oe.y; v = normalize(v); vec3 r = vec3(v.x, -v.y, v.z); vec2 c = floor((f.xz + vec2(588.0, 372.0)) / PAS); vec3 l = vec3(0.0); float ex = mix(40.0, 420.0, lisse * lisse);
	vec2 cs = sign(fract((f.xz + vec2(588.0, 372.0)) / PAS) - 0.5);
	for (int k = 0; k < 4; k++) { vec2 b = (c + cs * vec2(float(k & 1), float(k >> 1)) + 0.5) * PAS - vec2(588.0, 372.0);
		for (int i = 0; i < 8; i++) { vec2 a = i < 4 ? vec2(22.0, 25.0) : vec2(36.0, 9.0); a *= vec2((i & 1) == 0 ? 1.0 : -1.0, (i & 2) == 0 ? 1.0 : -1.0); vec3 q = vec3(b.x + a.x - f.x, 3.9, b.y + a.y - f.z); float d = dot(q, q); if (d > 2600.0) continue;
			q /= sqrt(d); vec2 h1 = normalize(q.xz); vec2 h2 = normalize(r.xz + vec2(1e-4)); float az = max(dot(h1, h2), 0.0); if (az < 0.9) continue; float el = (r.y - q.y) * mix(1.6, 2.0, lisse); l += SODIUM * pow(az, ex) * exp(-el * el * mix(3.0, 6.0, lisse)) * (1.0 - d / 2600.0); } }
	return l * nuit;
}
float _hv(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
// Ce qu'on devine derrière une vitre : une pièce par travée, avec sa profondeur (murs, sol, plafond et sa lampe, meubles au fond, rideaux). r : du regard vers la vitre ; n : vers la rue.
vec3 piece(vec3 p, vec3 r, vec3 n, float id, out float lampe) {
	const vec3 T = vec3(3.6, 3.5, 4.2);
	vec3 tg = normalize(vec3(n.z, 0.0, -n.x)); vec2 u = vec2(dot(p, tg), p.y - 0.1) / T.xy; vec2 k = floor(u); vec3 q = vec3(fract(u) * T.xy, 0.0); vec3 d = vec3(dot(r, tg), r.y, max(-dot(r, n), 0.02)); d.xy += vec2(lessThan(abs(d.xy), vec2(1e-3))) * 2e-3;
	vec3 m = vec3(((d.x > 0.0 ? T.x : 0.0) - q.x) / d.x, ((d.y > 0.0 ? T.y : 0.0) - q.y) / d.y, T.z / d.z); float t = min(m.x, min(m.y, m.z)); vec3 h = q + d * t;
	float a = _hv(k + floor(id * 97.0)); vec3 mur = mix(vec3(0.42, 0.37, 0.30), mix(vec3(0.30, 0.34, 0.36), vec3(0.44, 0.27, 0.20), step(0.5, fract(a * 7.0))), step(0.4, a)); vec3 c = mur; lampe = 0.35;
	if (m.y <= t) { if (d.y > 0.0) { c = vec3(0.55); vec2 z = abs(h.xz - vec2(1.8, 2.0)); lampe = 0.5 + 2.6 * smoothstep(0.55, 0.45, z.x) * smoothstep(0.22, 0.16, z.y); } else { c = vec3(0.26, 0.17, 0.10) * (0.8 + 0.3 * step(0.5, fract(h.x * 3.0))); lampe = 0.45; } }
	else if (m.z <= t) {   // le mur du fond : des rayonnages ou un tableau
		vec2 g = h.xy; lampe = 0.75; if (a < 0.62) { vec2 e = fract(vec2(g.x * 6.0, g.y * 2.4)); float b = _hv(floor(vec2(g.x * 6.0, g.y * 2.4)) + a); if (g.y < 2.3 && abs(g.x - 1.8) < 1.55) c = e.y < 0.10 ? vec3(0.20, 0.13, 0.08) : (e.y < 0.35 + 0.5 * b && e.x > 0.10 ? mix(vec3(0.55, 0.40, 0.24), mix(vec3(0.16, 0.26, 0.38), vec3(0.50, 0.14, 0.10), step(0.6, b)), step(0.35, b)) : vec3(0.10, 0.08, 0.07)); }
		else if (abs(g.x - 1.8) < 0.7 && abs(g.y - 1.7) < 0.45) c = abs(g.x - 1.8) > 0.63 || abs(g.y - 1.7) > 0.38 ? vec3(0.35, 0.24, 0.10) : mix(vec3(0.20, 0.32, 0.38), vec3(0.55, 0.45, 0.28), smoothstep(1.5, 1.9, g.y + 0.2 * sin(g.x * 5.0)));
	} else lampe = 0.55;
	float zt = 1.5 / d.z; vec3 w = q + d * zt;   // un comptoir ou un bureau à mi-chemin
	if (zt < t && w.y < 0.95 && abs(w.x - 1.8) < 1.0 + 0.4 * a) { c = w.y > 0.88 ? vec3(0.40, 0.28, 0.17) : vec3(0.17, 0.11, 0.07); lampe = 0.6; h.z = 1.5; }
	c *= mix(1.0, 0.42, clamp(h.z / T.z, 0.0, 1.0));
	float ri = abs(q.x - 1.8); if (p.y > 3.9 && a > 0.35 && ri > 1.15) { c = mix(vec3(0.52, 0.49, 0.43), vec3(0.42, 0.30, 0.26), step(0.75, a)) * (0.75 + 0.25 * sin(q.x * 42.0)); lampe = 0.5; }
	return c;
}
