shader_type spatial;
render_mode cull_disabled;
// Haies : un cœur sombre en feuillage, et des touffes de vraies feuilles qui dépassent (scripts/ville.gd _haie).
#include "ville.gdshaderinc"
uniform sampler2D feuille : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool touffe = false;
varying vec3 mp; varying vec3 mn; varying vec2 mu;
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); if (!touffe) { vec3 l = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz)); mu = UV * (COLOR.r < 0.25 ? l.yz : COLOR.r < 0.75 ? l.zx : l.xy); if (COLOR.r < 0.25) mu = mu.yx; } if (touffe) VERTEX += vec3(sin(TIME * 1.1 + mp.x * 1.7), 0.0, cos(TIME * 0.9 + mp.z * 1.5)) * 0.008; }
void fragment() {
	vec3 n = normalize(mn); vec3 c;
	if (touffe) { vec4 f = texture(feuille, UV); if (f.a < 0.45) discard; c = f.rgb * vec3(0.42, 0.50, 0.38) * COLOR.r; BACKLIGHT = c * 0.4; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); }
	else { vec2 u = mu + fract(MODEL_MATRIX[3].xz * 0.37); vec4 f = texture(feuille, u * 1.15 + vec2(0.0, floor(u.x * 1.15) * 0.37)); c = mix(vec3(0.016, 0.026, 0.009), f.rgb * vec3(0.30, 0.36, 0.26), smoothstep(0.3, 0.6, f.a)); }
	ALBEDO = c; ROUGHNESS = 0.75; SPECULAR = 0.2; EMISSION = c * reverberes(mp, n);
}
