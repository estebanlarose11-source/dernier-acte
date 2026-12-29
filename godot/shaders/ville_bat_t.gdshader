shader_type spatial;
render_mode cull_disabled;
// Façades de la ville. Alpha de l'image : 1 = mur, 0,55 à 0,88 = vitre (chaque fenêtre a son numéro et s'allume à son heure), 0 = trou.
#include "ville.gdshaderinc"
uniform sampler2D image : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float relief_k = 0.0;
uniform float rugosite = 0.85;
uniform float metal = 0.0;
instance uniform vec4 genre = vec4(1.0, 1.0, 1.0, 0.0);   // teinte, numéro du bâtiment
instance uniform float eclairees = 0.45;   // part des fenêtres allumées le soir
varying vec3 mp; varying vec3 mn;
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec4 a = texture(image, UV); if (a.a < 0.35) discard;
	float v = 1.0 - smoothstep(0.88, 0.95, a.a); vec3 c = a.rgb * genre.rgb; vec3 n = normalize(mn) * (FRONT_FACING ? 1.0 : -1.0);
	c *= mix(0.72, 1.0, smoothstep(-0.2, 1.8, mp.y));
	if (relief_k > 0.0) { NORMAL_MAP = texture(relief, UV).rgb; NORMAL_MAP_DEPTH = relief_k; }
	float id = fract(a.a * 211.7 + genre.a * 7.31); if (eclairees > 0.2 && eclairees < 0.3) { vec2 q = floor(vec2((abs(n.x) > abs(n.z) ? mp.z : mp.x) / 3.1, mp.y / 3.3)); id = fract(id + fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5)); }   // tours de verre : bureau par bureau
	float on = step(id, eclairees) * smoothstep(0.25, 0.6, nuit - id * 0.25);
	vec3 jour = mix(vec3(1.0, 0.62, 0.28), vec3(1.0, 0.82, 0.58), fract(id * 17.0)); if (fract(id * 41.0) < 0.07) jour = vec3(0.45, 0.65, 1.0);
	if (distance(mp, CAMERA_POSITION_WORLD) < 45.0) on *= 1.0 - smoothstep(0.015, 0.05, fwidth(a.a));   // pas de liseré allumé autour des vitres
	vec3 lum = vec3(dot(a.rgb, vec3(0.33))); float pl = 0.0; vec3 pc = vec3(0.0); float dv = distance(mp, CAMERA_POSITION_WORLD);
	if (v > 0.5 && dv < 70.0 && abs(n.y) < 0.4 && !(eclairees > 0.2 && eclairees < 0.3)) {   // de près, on voit dans la pièce ; le soir, la lampe est allumée
		float la; pc = piece(mp, normalize(mp - CAMERA_POSITION_WORLD), normalize(vec3(n.x, 0.0, n.z)), id, la); pl = (1.0 - smoothstep(45.0, 70.0, dv)) * v; c = mix(c, pc * 0.26, pl * 0.92); lum = mix(lum, pc * la * 0.65, pl);
	}
	ALBEDO = mix(c, c * 0.6, v); ROUGHNESS = mix(rugosite, 0.08, v); METALLIC = mix(metal, 0.0, v); SPECULAR = mix(0.35, 0.9, v);
	EMISSION = c * reverberes(mp, n) * (1.0 - 0.5 * v) + v * on * jour * (0.35 * (1.0 - 0.75 * pl) + 1.2 * lum) * 1.25 + pc * pl * 0.05 * (1.0 - nuit);
}
