shader_type spatial;
// Les surfaces lumineuses des boîtes : piste (genre 0), mur d'images derrière le DJ (1), plafond (2). « temps » est compté en temps de musique.
render_mode specular_schlick_ggx;
uniform int genre = 0;
uniform vec3 ca : source_color = vec3(1.0, 0.1, 0.6);
uniform vec3 cb : source_color = vec3(0.1, 0.7, 1.0);
uniform vec2 grille = vec2(8.0, 8.0);
uniform float force = 2.0;
uniform float fete = 0.0;             // 1 : le DJ fait monter la salle
global uniform float club_temps;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
void fragment() {
	float t = club_temps; float b = floor(t); float f = fract(t); float tap = exp(-f * 3.2); vec2 u = UV; vec3 c = vec3(0.0);
	if (genre == 0) {
		vec2 g = u * grille; vec2 i = floor(g); vec2 q = fract(g) - 0.5; float bord = smoothstep(0.5, 0.455, max(abs(q.x), abs(q.y))); float bloc = floor(t / 16.0); float r = h(i + b * 0.37); float mo = mod(bloc, 3.0);
		float on = mo < 1.0 ? step(0.55, r) : (mo < 2.0 ? step(0.5, fract((i.x + i.y + b) * 0.25)) : smoothstep(0.35, 0.0, abs(fract(length(i - grille * 0.5 + 0.5) * 0.16 - t * 0.25) - 0.5)));
		float cc = step(0.5, fract((i.x + i.y * 3.0 + b) * 0.5)); c = mix(ca, cb, cc) * (0.10 + on * (0.45 + 0.75 * tap)) * bord * (1.0 + 0.35 * smoothstep(0.5, 0.0, length(q))); c = mix(c, vec3(1.0), fete * step(0.85, h(i + floor(t * 4.0))) * bord * 0.7);
		ROUGHNESS = 0.14; ALBEDO = vec3(0.03);
	} else if (genre == 1) {
		vec2 g = u * grille; vec2 i = floor(g) / grille; float pt = smoothstep(0.50, 0.32, length(fract(g) - 0.5)); float mo = mod(floor(t / 16.0), 4.0); float asp = grille.x / grille.y; vec2 p = (i - 0.5) * vec2(asp, 1.0); float v = 0.0; float m = 0.0;
		if (mo < 1.0) { float k = floor(i.x * 24.0); float hh = 0.18 + 0.72 * h(vec2(k, b)) * (0.45 + 0.55 * tap); float y = abs(p.y) * 2.0; v = step(y, hh); m = y; }
		else if (mo < 2.0) { float r = length(p); v = smoothstep(0.62, 1.0, sin(r * 22.0 - t * 3.14159)); m = fract(r * 1.6 - t * 0.25); }
		else if (mo < 3.0) { float a = max(abs(p.x) * 0.55, abs(p.y)); v = smoothstep(0.55, 1.0, sin(log(a + 0.02) * 9.0 + t * 3.14159)); m = step(0.5, fract(log(a + 0.02) * 0.72 + t * 0.25)); }
		else { v = smoothstep(0.55, 0.95, sin((p.x + p.y * (p.x > 0.0 ? 1.0 : -1.0)) * 16.0 - t * 3.14159)); m = step(0.0, p.x); }
		c = mix(ca, cb, clamp(m, 0.0, 1.0)) * v * (0.55 + 0.6 * tap) * pt; c += vec3(1.0) * fete * step(0.5, fract(t * 2.0)) * pt * 0.6; ROUGHNESS = 0.5; ALBEDO = vec3(0.01);
	} else {
		vec2 p = abs(u - 0.5) * 2.0; float a = max(p.x, p.y); float k = floor(a * 5.0); float l = smoothstep(0.10, 0.04, abs(fract(a * 5.0) - 0.5)); float on = 0.18 + 1.1 * exp(-3.0 * fract(t * 0.5 - k * 0.16)); c = mix(ca, cb, mod(k + floor(t / 8.0), 2.0)) * l * on; ROUGHNESS = 0.5; ALBEDO = vec3(0.02);
	}
	EMISSION = c * force;
}
