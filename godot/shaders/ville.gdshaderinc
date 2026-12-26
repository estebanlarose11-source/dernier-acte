// La ville : réverbères calculés (la ville se répète tous les 84 × 62 m), sans une seule lampe en direct sur les murs.
global uniform float nuit;   // 0 en plein jour, 1 la nuit
const vec2 PAS = vec2(84.0, 62.0);
const vec3 SODIUM = vec3(1.0, 0.60, 0.28);
vec3 reverberes(vec3 p, vec3 n) {
	if (nuit < 0.02 || p.y > 12.0 || p.y < -20.0) return vec3(0.0);
	vec2 q = mod(p.xz + vec2(588.0, 372.0), PAS) - PAS * 0.5; vec2 s = sign(q); q = abs(q); vec2 m = n.xz * s; vec3 l = vec3(0.0);
	for (int i = 0; i < 2; i++) { vec2 a = i == 0 ? vec2(22.0, 25.0) : vec2(36.0, 9.0); vec3 v = vec3(a.x - q.x, 4.0 - p.y, a.y - q.y); float d = dot(v, v);
		if (d < 380.0) { float k = 1.0 - d / 380.0; l += SODIUM * k * k * (0.22 + 0.78 * max(0.0, dot(vec3(m.x, n.y, m.y), v) / sqrt(d))) / (0.35 + d * 0.055); } }
	return l * 1.5 * nuit;
}
