shader_type spatial;
render_mode cull_disabled;
// Mobilier et arbres de assets/decor/rue.glb, éclairés en direct (le shader rue.gdshader, lui, est fait pour le crépuscule des petits lieux).
#include "ville.gdshaderinc"
uniform sampler2D affiches : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D enseignes : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D feuille : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D ecorce : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ecorce_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bois : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D use : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool decoupe = false;
uniform vec3 coeur = vec3(0.0, 5.2, 0.0);   // le milieu de la couronne de l'arbre
varying vec3 mp; varying vec3 mn; varying flat vec2 code; varying vec3 op; varying vec3 on;
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); code = UV2; op = VERTEX; on = NORMAL; if (UV2.x > 7.5 && UV2.x < 9.5) VERTEX += vec3(sin(TIME * 0.9 + mp.x * 0.7), 0.0, cos(TIME * 0.7 + mp.z * 0.6)) * 0.04 * smoothstep(2.5, 7.0, mp.y); }
void fragment() {
	vec3 n = normalize(mn); float t = code.x; vec3 c = COLOR.rgb; ROUGHNESS = 0.6; SPECULAR = 0.4;
	if (!decoupe && abs(COLOR.r / max(COLOR.b, 0.001) - 1.533) < 0.05 && abs(COLOR.g / max(COLOR.b, 0.001) - 1.333) < 0.05 && COLOR.r < 0.14) {   // tronc et branches : écorce photographiée
		vec3 w = abs(n) + 0.001; w.y = 0.0; w /= w.x + w.z + 0.001; c = (texture(ecorce, mp.zy * vec2(1.1, 0.8)).rgb * w.x + texture(ecorce, mp.xy * vec2(1.1, 0.8)).rgb * w.z) * 1.25; ROUGHNESS = 0.92; SPECULAR = 0.2;
		vec2 b = (texture(ecorce_n, w.x > w.z ? mp.zy * vec2(1.1, 0.8) : mp.xy * vec2(1.1, 0.8)).rg - 0.5) * 1.3; NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(w.x > w.z ? 0.0 : b.x, b.y, w.x > w.z ? b.x : 0.0, 0.0)).xyz);
	}
	if (!decoupe && t > 2.5 && t < 3.5) {   // bancs, corbeilles, lampadaires : lames de bois vernies, fonte peinte et un peu passée
		vec3 w = abs(on); vec2 u = w.x > max(w.y, w.z) ? op.zy : w.y > w.z ? op.xz : op.xy;
		if (c.r > c.g * 2.0 && c.r > 0.06) { c = texture(bois, u * vec2(0.8, 3.0)).rgb * vec3(0.80, 0.62, 0.48); ROUGHNESS = 0.45; }
		else { float k = dot(texture(use, u * 1.3).rgb, vec3(0.33)); float g = dot(texture(use, u * 0.31 + 0.2).rgb, vec3(0.33)); c = mix(c * (0.55 + 1.5 * k), vec3(0.075, 0.052, 0.035), smoothstep(0.30, 0.12, op.y) * smoothstep(0.35, 0.6, k) * 0.5); c = mix(c, c * 0.6 + vec3(0.012, 0.011, 0.009), g); ROUGHNESS = mix(0.32, 0.62, k); SPECULAR = 0.5; }
	}
	if (decoupe) {
		if (t > 7.5) { vec4 f = texture(feuille, UV); if (f.a < 0.45) discard; if (fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) > smoothstep(2.0, 6.5, distance(mp, CAMERA_POSITION_WORLD))) discard; 
			// un feuillage plein : la lumière suit la boule de la couronne et non chaque branche ; le cœur et le dessous restent à l'ombre
			vec3 r = op - coeur; vec3 rn = normalize(r * vec3(1.0, 0.9, 1.0)); float cr = smoothstep(0.6, 3.0, length(r)); float gr = dot(f.rgb, vec3(0.30, 0.59, 0.11));
			c = mix(vec3(gr), f.rgb, 0.80) * vec3(0.66, 0.68, 0.62) * mix(1.0, clamp(c.g / 0.15, 0.6, 1.25), 0.45) * COLOR.a * mix(0.42, 1.0, cr) * mix(0.62, 1.0, smoothstep(-0.7, 0.5, rn.y)); ROUGHNESS = 0.85; SPECULAR = 0.12; BACKLIGHT = c * vec3(0.45, 0.50, 0.18);
			NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * MODEL_MATRIX * vec4(rn + vec3(0.0, 0.25, 0.0), 0.0)).xyz, 0.80)); }
		else if (code.y > 1.5) { c = texture(affiches, vec2(UV.x / 3.0, 1.0 - UV.y)).rgb; EMISSION = c * nuit * 0.5; }
		else { vec4 e = texture(enseignes, UV); if (e.a < 0.5) discard; c = e.rgb; if (code.y > 0.5) EMISSION = c * nuit; }
		ALBEDO = c; EMISSION += c * reverberes(mp, n);
	} else {
		if (t > 6.5 && t < 7.5) { EMISSION = c * 3.5 * nuit; ALBEDO = c * 0.7; } else { ALBEDO = c * COLOR.a; EMISSION = c * COLOR.a * reverberes(mp, n); }
		if (t < 2.0 && t > 0.5) ROUGHNESS = 0.1;
	}
}
