shader_type spatial;
render_mode cull_disabled;
// Mobilier et arbres de assets/decor/rue.glb, éclairés en direct (le shader rue.gdshader, lui, est fait pour le crépuscule des petits lieux).
#include "ville.gdshaderinc"
uniform sampler2D affiches : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D enseignes : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D feuille : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D ecorce : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ecorce_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool decoupe = false;
varying vec3 mp; varying vec3 mn; varying flat vec2 code;
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); code = UV2; if (UV2.x > 7.5 && UV2.x < 9.5) VERTEX += vec3(sin(TIME * 0.9 + mp.x * 0.7), 0.0, cos(TIME * 0.7 + mp.z * 0.6)) * 0.04 * smoothstep(2.5, 7.0, mp.y); }
void fragment() {
	vec3 n = normalize(mn); float t = code.x; vec3 c = COLOR.rgb; ROUGHNESS = 0.6; SPECULAR = 0.4;
	if (!decoupe && abs(COLOR.r / max(COLOR.b, 0.001) - 1.533) < 0.05 && abs(COLOR.g / max(COLOR.b, 0.001) - 1.333) < 0.05 && COLOR.r < 0.14) {   // tronc et branches : écorce photographiée
		vec3 w = abs(n) + 0.001; w.y = 0.0; w /= w.x + w.z + 0.001; c = (texture(ecorce, mp.zy * vec2(1.1, 0.8)).rgb * w.x + texture(ecorce, mp.xy * vec2(1.1, 0.8)).rgb * w.z) * 1.25; ROUGHNESS = 0.92; SPECULAR = 0.2;
		vec2 b = (texture(ecorce_n, w.x > w.z ? mp.zy * vec2(1.1, 0.8) : mp.xy * vec2(1.1, 0.8)).rg - 0.5) * 1.3; NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(w.x > w.z ? 0.0 : b.x, b.y, w.x > w.z ? b.x : 0.0, 0.0)).xyz);
	}
	if (decoupe) {
		if (t > 7.5) { vec4 f = texture(feuille, UV); if (f.a < 0.45) discard; if (fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) > smoothstep(2.0, 6.5, distance(mp, CAMERA_POSITION_WORLD))) discard; c = f.rgb * clamp(c.g / 0.15, 0.35, 1.5) * COLOR.a * vec3(0.88, 0.80, 0.80); ROUGHNESS = 0.8; SPECULAR = 0.15; BACKLIGHT = c * 0.75; NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.55)); }
		else if (code.y > 1.5) { c = texture(affiches, vec2(UV.x / 3.0, 1.0 - UV.y)).rgb; EMISSION = c * nuit * 0.5; }
		else { vec4 e = texture(enseignes, UV); if (e.a < 0.5) discard; c = e.rgb; if (code.y > 0.5) EMISSION = c * nuit; }
		ALBEDO = c; EMISSION += c * reverberes(mp, n);
	} else {
		if (t > 6.5 && t < 7.5) { EMISSION = c * 3.5 * nuit; ALBEDO = c * 0.7; } else { ALBEDO = c * COLOR.a; EMISSION = c * COLOR.a * reverberes(mp, n); }
		if (t < 2.0 && t > 0.5) ROUGHNESS = 0.1;
	}
}
