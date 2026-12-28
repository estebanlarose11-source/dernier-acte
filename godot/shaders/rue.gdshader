shader_type spatial;
render_mode unshaded, cull_back;
#include "rue.gdshaderinc"
uniform sampler2D asphalte : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ecorce : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); code = UV2; ident = floor(MODEL_MATRIX[3].x * 3.0) + floor(MODEL_MATRIX[3].z); }
vec3 piece(vec2 p, vec3 v, vec3 c, float num) {   // l'intérieur d'une boutique : fond, étagères, articles, sol, plafonnier
	vec3 d = normalize(v); float k = 1.6 / max(0.2, abs(d.z)); vec2 q = p + d.xy * k; float t = floor(num * 7.0);
	vec3 r = c * mix(0.30, 0.62, smoothstep(0.0, 2.8, q.y));
	float e = floor(q.y / 0.48); float f = fract(q.y / 0.48); float la = 0.12 + 0.16 * h2(vec2(e, t)); float i = floor(q.x / la); float g = fract(q.x / la); float a = h2(vec2(i, e + t));
	if (q.y < 0.05) r = c * 0.16; else if (q.y < 2.1) { if (f > 0.08 && f < 0.40 + 0.45 * a && g > 0.10 && g < 0.90) r = mix(vec3(0.42, 0.12, 0.08), mix(vec3(0.10, 0.22, 0.30), vec3(0.70, 0.62, 0.44), step(0.6, a)), step(0.3, a)) * (0.45 + 0.45 * f); if (f < 0.07) r = c * 0.10; }
	r += c * 1.6 * smoothstep(0.16, 0.0, abs(q.y - 2.75)) * step(0.35, fract(q.x * 0.55));
	return r;
}
void fragment() {
	vec3 n = normalize(mn); vec3 vue = normalize(mp - CAMERA_POSITION_WORLD); float ao = COLOR.a; float t = code.x; vec3 c = COLOR.rgb; vec3 r;
	if (abs(COLOR.r / max(COLOR.b, 0.001) - 1.533) < 0.05 && abs(COLOR.g / max(COLOR.b, 0.001) - 1.333) < 0.05 && COLOR.r < 0.14) {   // tronc et branches : écorce photographiée
		vec3 w = abs(n) + 0.001; w.y = 0.0; w /= w.x + w.z + 0.001; c = (texture(ecorce, mp.zy * vec2(1.1, 0.8)).rgb * w.x + texture(ecorce, mp.xy * vec2(1.1, 0.8)).rgb * w.z) * 1.25; r = c * lumiere(n, ao);
	} else if (t < 0.5) {   // pierre de taille
		vec2 u = UV / 1.35; vec3 p = texture(pierre, u).rgb; float s = texture(pierre, UV * 0.13).g; c *= p * 2.15 * mix(0.80, 1.10, s); c *= mix(0.72, 1.0, smoothstep(0.0, 1.6, mp.y)) * mix(0.70, 1.0, smoothstep(0.30, 0.85, ao)); r = c * lumiere(n, ao);
	} else if (t < 1.5) {   // vitre d'un logement
		float a = h1(code.y * 37.0 + ident); vec3 rf = ciel_vers(reflect(vue, n)); float fr = 0.10 + 0.75 * pow(1.0 - abs(dot(vue, n)), 4.0);
		vec3 in_ = vec3(0.012, 0.014, 0.022); if (a < 0.36) { float ri = smoothstep(0.16, 0.30, abs(UV.x)); vec3 cl = mix(vec3(1.35, 0.72, 0.30), vec3(1.05, 0.80, 0.52), h1(a * 91.0)); in_ = cl * (0.35 + 0.45 * smoothstep(0.2, 2.0, UV.y)) * mix(1.0, 0.45 + 0.12 * sin(UV.x * 70.0), ri); if (a < 0.03) in_ = vec3(0.20, 0.42, 1.0) * 0.6; } else if (a < 0.62) in_ = vec3(0.10, 0.095, 0.09) * (0.6 + 0.3 * sin(UV.x * 60.0));
		r = in_ * (0.6 + 0.4 * ao) + rf * fr * ao;
	} else if (t < 2.5) {   // zinc à joints debout
		float j = abs(fract(UV.x / 0.55) - 0.5); c *= mix(0.45, 1.0, smoothstep(0.0, 0.06, 0.5 - j)) * (0.85 + 0.25 * texture(pierre, UV * 0.2).g); r = c * lumiere(n, ao) + ciel_vers(reflect(vue, n)) * 0.10 * ao;
	} else if (t < 3.5) {   // peinture
		r = c * lumiere(n, ao) + ciel_vers(reflect(vue, n)) * (0.025 + 0.25 * pow(1.0 - abs(dot(vue, n)), 5.0)) * ao;
	} else if (t < 4.5) {   // vitrine
		vec3 x = normalize(vec3(n.z, 0.0, -n.x) + 1e-4); r = piece(UV, vec3(dot(vue, x), vue.y, dot(vue, -n)), COLOR.rgb, code.y + ident) * 1.15 + ciel_vers(reflect(vue, n)) * (0.05 + 0.5 * pow(1.0 - abs(dot(vue, n)), 4.0));
	} else if (t < 6.5) { c = texture(brique, UV * 0.55).rgb * (code.y > 0.4 ? vec3(1.0, 0.92, 0.84) : vec3(0.95, 0.70, 0.60)); r = c * lumiere(n, ao);
	} else if (t < 7.5) { r = COLOR.rgb * 4.2;
	} else if (t > 9.5) {   // chaussée, dalles du trottoir
		c = texture(asphalte, UV * 0.33).rgb * (code.y > 0.5 ? 3.4 : 1.5) * c; if (code.y > 0.5) { vec2 d = abs(fract(UV / 0.8) - 0.5); c *= mix(0.55, 1.0, smoothstep(0.0, 0.03, 0.5 - max(d.x, d.y))); } r = c * lumiere(n, ao);
	} else { if (code.y > 0.5) c *= 0.70 + 0.35 * abs(fract(UV.y / 0.11) - 0.5) * 2.0; r = c * lumiere(n, ao) + ciel_vers(reflect(vue, n)) * 0.06 * ao; }
	ALBEDO = r;
}
