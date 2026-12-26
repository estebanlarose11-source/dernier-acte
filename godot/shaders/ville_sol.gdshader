shader_type spatial;
// Chaussées et trottoirs : marquages et passages piétons calculés d'après la position dans la ville.
#include "ville.gdshaderinc"
uniform sampler2D goudron : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D goudron_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dalles : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dalles_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paves : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paves_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D herbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D herbe_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravier : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
instance uniform float sorte = 0.0;   // 0 chaussée, 1 îlot : cour pavée, 2 îlot : jardin, 3 îlot : bitume, 4 parc, 5 quai
varying vec3 mp; varying vec3 mn;
float bruit(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1, 0), vec2(127.1, 311.7)), dot(i + vec2(0, 1), vec2(127.1, 311.7)), dot(i + vec2(1, 1), vec2(127.1, 311.7)))) * 43758.5); return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y); }
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec2 p = mp.xz; vec2 q = abs(mod(p + vec2(588.0, 372.0), PAS) - PAS * 0.5); float g = bruit(p * 0.13) * 0.6 + bruit(p * 0.9) * 0.4; vec3 c; vec3 nm; float r = 0.9; float dn = 0.8;
	if (sorte < 0.5) {
		c = texture(goudron, p / 5.0).rgb * mix(0.62, 1.05, g); nm = texture(goudron_n, p / 5.0).rgb; r = mix(0.95, 0.62, smoothstep(0.55, 0.8, g));
		vec2 d = vec2(42.0, 31.0) - q; bool vx = d.x < 5.5; bool vz = d.y < 5.5; float b = 0.0; float us = 0.55 + 0.45 * smoothstep(0.25, 0.6, bruit(p * 5.0));
		if (vz && !vx) { float l = q.x; b = max(b, step(d.y, 0.07) * step(0.45, fract(p.x / 6.0)) * step(l, 31.0)); b = max(b, step(abs(d.y - 3.3), 0.05) * step(0.6, fract(p.x / 3.1)) * step(l, 29.0)); b = max(b, step(32.0, l) * step(l, 35.2) * step(0.5, fract(p.y / 1.0))); b = max(b, step(abs(l - 31.0), 0.16) * step(d.y, 5.2)); }
		if (vx && !vz) { float l = q.y; b = max(b, step(d.x, 0.07) * step(0.45, fract(p.y / 6.0)) * step(l, 20.0)); b = max(b, step(abs(d.x - 3.3), 0.05) * step(0.6, fract(p.y / 3.1)) * step(l, 18.0)); b = max(b, step(21.0, l) * step(l, 24.2) * step(0.5, fract(p.x / 1.0))); b = max(b, step(abs(l - 20.0), 0.16) * step(d.x, 5.2)); }
		c = mix(c, vec3(0.62, 0.61, 0.57), b * us * 0.85); r = mix(r, 0.6, b);
		c *= mix(0.6, 1.0, smoothstep(0.0, 0.5, min(abs(d.x - 5.5) + step(5.5, d.y) * 0.0, 9.0)) * 0.5 + 0.5);
	} else {
		vec2 e = vec2(36.5, 25.5) - q; float bd = min(e.x, e.y); bool trot = bd < 3.6 && sorte < 4.5;
		if (trot || mn.y < 0.5) { c = texture(dalles, p / 2.4).rgb * mix(0.72, 1.12, g); nm = texture(dalles_n, p / 2.4).rgb; r = 0.8; if (bd < 0.28 || mn.y < 0.5) { c = vec3(0.36, 0.35, 0.335) * mix(0.8, 1.1, g) * mix(0.5, 1.0, smoothstep(0.0, 0.04, abs(fract((e.x < e.y ? p.y : p.x) / 1.0) - 0.5))); nm = vec3(0.5, 0.5, 1.0); } }
		else if (sorte < 1.5 || sorte > 4.5) { c = texture(paves, p / 2.6).rgb * mix(0.55, 0.95, g); nm = texture(paves_n, p / 2.6).rgb; dn = 1.2; }
		else if (sorte < 2.5 || sorte > 3.5) { c = texture(herbe, p / 3.0).rgb * mix(vec3(0.42, 0.62, 0.30), vec3(0.62, 0.78, 0.40), g); nm = texture(herbe_n, p / 3.0).rgb; r = 1.0; dn = 1.3;
			if (sorte > 3.5) { vec2 o = q; float al = min(min(abs(length(o) - 11.0), abs(o.x / 33.0 - o.y / 22.0) * 18.0 + step(length(o), 11.0) * 9.0), 9.0); al = min(al, max(o.x, 0.0) * 1.0 + step(length(o), 11.0) * 9.0); float k = 1.0 - smoothstep(1.3, 1.7, al + bruit(p * 2.0) * 0.4); c = mix(c, texture(gravier, p / 2.0).rgb * 0.8, k); } }
		else { c = texture(goudron, p / 4.0).rgb * mix(0.8, 1.3, g); nm = texture(goudron_n, p / 4.0).rgb; }
	}
	ALBEDO = c; NORMAL_MAP = nm; NORMAL_MAP_DEPTH = dn; ROUGHNESS = r; SPECULAR = 0.35; EMISSION = c * reverberes(mp, normalize(mn));
}
