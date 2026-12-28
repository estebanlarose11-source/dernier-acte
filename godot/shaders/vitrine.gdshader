shader_type spatial;
render_mode cull_disabled;
// Devantures de magasin (vitrines.gd) : la vitre montre l'intérieur du magasin en profondeur ; menuiserie, enseigne peinte, store en toile, lampes, rideau de fer.
// COLOR.r × 10 : 0 vitre, 1 menuiserie, 2 enseigne, 3 store, 4 lambrequin du store, 5 métal, 6 ampoule, 7 poignée, 8 pilastre. UV : repères de la pièce.
#include "ville.gdshaderinc"
uniform sampler2D salles : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D usure : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 cases = vec2(6.0, 5.0);
instance uniform vec4 teinte = vec4(0.3, 0.1, 0.1, -1.0);   // couleur du magasin, numéro de la photo (-1 : rideau baissé)
instance uniform float milieu = 0.0;
varying vec3 p; varying vec3 mp; varying vec3 mn; varying flat float part; varying vec3 oeil;
float h(vec2 q) { return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5); }
void vertex() { p = VERTEX; part = floor(COLOR.r * 10.0 + 0.5); mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize(MODEL_NORMAL_MATRIX * NORMAL); oeil = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
vec3 piece(vec3 d, float cel) {
	float k = 2.4 / max(0.12, -d.z); vec2 q = p.xy + d.xy * k; vec2 u = vec2((q.x - milieu) / 8.6, (1.55 - q.y) / 4.84) + 0.5;
	u.x = 1.0 - abs(1.0 - mod(u.x + 2.0, 2.0)); u.y = clamp(u.y, 0.01, 0.99); u.x = clamp(u.x, 0.006, 0.994);
	vec2 c = vec2(mod(cel, cases.x), floor(cel / cases.x)); vec3 r = textureGrad(salles, (c + u) / cases, dFdx(p.xy) / 8.6 / cases, dFdy(p.xy) / 4.84 / cases).rgb;
	float s = 0.42 / max(0.12, -d.z); vec2 e = p.xy + d.xy * s;   // le socle de la vitrine
	if (e.y < 0.62) r = mix(vec3(0.20, 0.13, 0.08), vec3(0.34, 0.24, 0.15), smoothstep(0.30, 0.62, e.y)) * 0.8;
	return r;
}
void fragment() {
	vec3 t = teinte.rgb; vec3 us = texture(usure, p.xy * 0.42).rgb; float u = dot(us, vec3(0.33)); vec3 nl = vec3(0.0); float ferme = step(teinte.a, -0.5);
	vec3 bois = mix(t * 0.42, vec3(0.045), 0.35); vec3 a = bois * (0.7 + 0.7 * u); float r = 0.5; float m = 0.0; vec3 e = vec3(0.0); SPECULAR = 0.45;
	if (part < 0.5) {
		if (ferme > 0.5) {   // rideau de fer baissé
			float f = fract(p.y / 0.085); nl = vec3(0.0, cos(f * 6.2832) * 0.55, 1.0); a = mix(vec3(0.34, 0.35, 0.36), t * 0.5, 0.28) * (0.55 + 0.7 * u) * (0.8 + 0.2 * smoothstep(0.0, 0.25, f)); a *= mix(0.55, 1.0, smoothstep(0.1, 0.9, p.y)); r = 0.5; m = 0.55;
		} else {
			vec3 c = piece(normalize(p - oeil), teinte.a); a = vec3(0.012); r = 0.045; SPECULAR = 0.75; e = c * mix(0.62, 0.95, nuit);
			float sal = smoothstep(0.55, 1.0, texture(usure, p.xy * 0.9).g) * 0.05; a += sal; r += sal;
		}
	} else if (part < 1.5) { r = 0.42; a *= mix(0.6, 1.0, smoothstep(0.0, 0.5, p.y)); }
	else if (part < 2.5) {   // enseigne : panneau peint, filet doré
		vec2 b = min(UV, UV2 - UV); float bd = min(b.x, b.y); a = t * (0.62 + 0.62 * u) * 0.95; r = 0.38;
		if (bd < 0.05) { a = bois * 1.3; nl = vec3(0.0, UV.y < 0.05 ? -0.5 : (UV2.y - UV.y < 0.05 ? 0.5 : 0.0), 1.0); }
		else if (bd > 0.085 && bd < 0.10) { a = vec3(0.70, 0.50, 0.20); m = 0.7; r = 0.3; }
		e = a * nuit * 0.9 * exp(-pow((fract(UV.x / (UV2.x / 3.0)) - 0.5) * 2.4, 2.0)) * vec3(1.0, 0.80, 0.55) * smoothstep(-0.3, 1.0, UV.y / UV2.y);
	} else if (part < 4.5) {   // store en toile rayée
		float ray = step(0.5, fract(UV.x / 0.46)); vec3 toile = mix(t * 0.95 + 0.02, vec3(0.80, 0.76, 0.67), ray * 0.88);
		float tr = 0.90 + 0.10 * sin(p.x * 900.0) * sin(UV.y * 900.0); float pli = sin(UV.x * 6.2832 / 1.15 * 1.0); a = toile * tr * (0.72 + 0.45 * u) * (0.95 + 0.05 * pli); r = 0.95; SPECULAR = 0.15; nl = vec3(0.0);
		if (part > 3.5) { float o = 0.13 + 0.07 * sqrt(max(0.0, 1.0 - pow(fract(UV.x / 0.23) * 2.0 - 1.0, 2.0))); if (UV.y > o) discard; if (UV.y > o - 0.018) a = t * 0.4; }
		BACKLIGHT = toile * 0.35; e = toile * nuit * 0.10 * vec3(1.0, 0.75, 0.45);
	} else if (part < 5.5) { a = vec3(0.045); r = 0.35; m = 0.6; }
	else if (part < 6.5) { a = vec3(0.9, 0.85, 0.7); e = vec3(1.0, 0.72, 0.38) * 6.0 * nuit; }
	else if (part > 7.5) {   // pilastre à panneau mouluré
		vec2 b = min(UV, UV2 - UV); float bd = min(b.x, b.y); a = bois * (0.9 + 0.8 * u); r = 0.42; float bo = smoothstep(0.05, 0.065, bd) - smoothstep(0.08, 0.095, bd); a *= 1.0 - 0.45 * bo;
		if (bo > 0.05) nl = b.x < b.y ? vec3(UV.x < UV2.x * 0.5 ? 0.7 : -0.7, 0.0, 1.0) : vec3(0.0, UV.y < UV2.y * 0.5 ? 0.7 : -0.7, 1.0);
	}
	else { a = vec3(0.70, 0.48, 0.20); m = 1.0; r = 0.25; }
	ALBEDO = a; ROUGHNESS = r; METALLIC = m; EMISSION = e + a * reverberes(mp, normalize(mn)) * (part < 0.5 && ferme < 0.5 ? 0.0 : 1.0);
	if (nl != vec3(0.0)) NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(nl), 0.0)).xyz);
}
