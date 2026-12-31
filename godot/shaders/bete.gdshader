shader_type spatial;
// Les animaux (tools/art/betes.py). UV.x : morceau (0 corps, 1 à 4 pattes, 5 tête, 6 et 7 ailes, 8 queue). La marche et le vol se font ici : un seul dessin par bête.
render_mode cull_disabled;
uniform vec4 hanche = vec4(0.9, 0.42, -0.5, 0.0);   // hauteur des hanches, devant, derrière
uniform vec2 cou = vec2(1.15, 0.5);                 // d'où part le cou : hauteur, avancée
instance uniform vec4 pas = vec4(0.0);              // phase, amplitude, tête baissée, vol
varying vec3 loc;
varying float part;
vec2 tourne(vec2 p, vec2 c, float a) { p -= c; return c + vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a)); }
void vertex() {
	loc = VERTEX; part = floor(UV.x + 0.5); vec3 p = VERTEX; vec3 n = NORMAL;
	if (part > 0.5 && part < 4.5) {
		float av = part < 2.5 ? 1.0 : 0.0; float z = av > 0.5 ? hanche.y : hanche.z; float d = mix(pas.y > 0.7 ? 0.5 : 3.14159, 0.0, step(0.5, mod(part, 2.0))) + (av > 0.5 ? 0.0 : (pas.y > 0.7 ? 3.14159 : 1.57));
		float s = smoothstep(hanche.x * 1.02, hanche.x * 0.70, p.y); float a = sin(pas.x + d) * pas.y * s; float plie = max(0.0, cos(pas.x + d)) * pas.y * smoothstep(hanche.x * 0.55, hanche.x * 0.35, p.y);
		p.yz = tourne(p.yz, vec2(hanche.x, z), a); p.yz = tourne(p.yz, vec2(hanche.x * 0.48, z), plie * 0.9); p.y += plie * hanche.x * 0.05; n.yz = tourne(n.yz, vec2(0.0), a);
	} else if (part > 4.5 && part < 5.5) {
		float l = smoothstep(0.0, 0.35, length(p.yz - cou)); float a = (pas.z * 1.75 + sin(pas.x * 2.0) * pas.y * 0.05) * l; p.yz = tourne(p.yz, cou, a); n.yz = tourne(n.yz, vec2(0.0), a);
	} else if (part > 5.5 && part < 7.5) {
		float c = part < 6.5 ? 1.0 : -1.0; if (pas.w < 0.05) { p.x = c * (0.075 + abs(p.x) * 0.06); p.y -= 0.02; p.z -= 0.03; } else { p.xy = tourne(p.xy, vec2(c * 0.05, 0.19), c * sin(pas.x) * 0.75 * pas.w); }
	}
	if (pas.w > 0.05 && part > 0.5 && part < 4.5) p.y += 0.06;
	p.y += abs(sin(pas.x)) * pas.y * hanche.x * (part < 0.5 || part > 4.5 ? 0.035 : 0.0);
	VERTEX = p; NORMAL = n;
}
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float bruit(vec3 p) { vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2)); c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.70); float g = 60.0 / max(hanche.x, 0.12) * 0.9;
	float poil = bruit(loc * vec3(g * 1.6, g * 1.6, g * 0.35)) * 0.6 + bruit(loc * vec3(g * 3.6, g * 3.2, g * 0.8)) * 0.4;   // le poil, couché vers l'arrière
	c *= 0.70 + 0.55 * poil; c *= 0.86 + 0.28 * bruit(loc * 5.0 / max(hanche.x, 0.12) * 0.8);
	ALBEDO = c; ROUGHNESS = 0.88 - 0.12 * poil; SPECULAR = 0.25; if (!FRONT_FACING) NORMAL = -NORMAL;
}
