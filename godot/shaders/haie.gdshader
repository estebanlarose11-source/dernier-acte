shader_type spatial;
render_mode cull_disabled;
// Haies : un cœur sombre en feuillage, et des touffes de vraies feuilles qui dépassent (scripts/ville.gd _haie).
#include "ville.gdshaderinc"
uniform sampler2D feuille : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool touffe = false;
varying vec3 mp; varying vec3 mn;
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); if (touffe) VERTEX += vec3(sin(TIME * 1.1 + mp.x * 1.7), 0.0, cos(TIME * 0.9 + mp.z * 1.5)) * 0.008; }
void fragment() {
	vec3 n = normalize(mn); vec3 c;
	if (touffe) { vec4 f = texture(feuille, UV); if (f.a < 0.45) discard; c = f.rgb * vec3(0.50, 0.58, 0.46) * COLOR.r; BACKLIGHT = c * 0.4; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); }
	else { vec2 u = abs(n.y) > 0.6 ? mp.xz : abs(n.x) > abs(n.z) ? mp.zy : mp.xy; vec4 f = texture(feuille, u * 1.15 + vec2(0.0, floor(u.x * 1.15) * 0.37)); c = mix(vec3(0.010, 0.016, 0.006), f.rgb * vec3(0.17, 0.21, 0.15), smoothstep(0.3, 0.6, f.a)); }
	ALBEDO = c; ROUGHNESS = 0.75; SPECULAR = 0.2; EMISSION = c * reverberes(mp, n);
}
