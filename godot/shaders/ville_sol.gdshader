shader_type spatial;
// Chaussées et trottoirs : marquages et passages piétons calculés d'après la position dans la ville.
#include "ville.gdshaderinc"
global uniform float mouille;   // 0 sec, 1 sous la pluie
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
float hc(vec2 p) { uvec2 q = uvec2(ivec2(floor(p + 0.5))) * uvec2(1597334673u, 3812015801u); return float((q.x ^ q.y) * 1597334673u) / 4294967295.0; }   // en entiers : avec sin(), deux cases voisines ne tombaient pas d'accord sur une vraie carte graphique, et on voyait des carrés
float bruit(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); vec4 h = vec4(hc(i), hc(i + vec2(1, 0)), hc(i + vec2(0, 1)), hc(i + vec2(1, 1))); return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y); }
float hz(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
// une plaque d'égout en fonte (o : du centre, en mètres) : x = dedans, y = creux du dessin
vec2 plaque(vec2 o) { float l = length(o); float d = 1.0 - smoothstep(0.33, 0.345, l); vec2 k = abs(fract(o / 0.075) - 0.5); float m = smoothstep(0.20, 0.30, max(k.x, k.y)); return vec2(d, max(m * step(l, 0.27), smoothstep(0.012, 0.0, abs(l - 0.29)))); }
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 pl = aplat(mp); vec2 p = pl.xz; vec2 q = abs(mod(p + vec2(588.0, 372.0), PAS) - PAS * 0.5); float g = bruit(p * 0.13) * 0.6 + bruit(p * 0.9) * 0.4; vec3 c; vec3 nm; float r = 0.9; float dn = 0.8;
	if (sorte < 0.5) {
		vec4 gd = texture(goudron, p / 5.0); c = gd.rgb * mix(0.62, 1.05, g); nm = texture(goudron_n, p / 5.0).rgb; r = clamp(gd.a * mix(1.08, 0.80, smoothstep(0.55, 0.8, g)), 0.35, 1.0);
		vec2 d = vec2(42.0, 31.0) - q; bool vx = d.x < 5.5; bool vz = d.y < 5.5; float b = 0.0; float us = 0.55 + 0.45 * smoothstep(0.25, 0.6, bruit(p * 5.0));
		if (vz && !vx) { float l = q.x; b = max(b, step(d.y, 0.07) * step(0.45, fract(p.x / 6.0)) * step(l, 31.0)); b = max(b, step(abs(d.y - 3.3), 0.05) * step(0.6, fract(p.x / 3.1)) * step(l, 29.0)); b = max(b, step(32.0, l) * step(l, 35.2) * step(0.5, fract(p.y / 1.0))); b = max(b, step(abs(l - 31.0), 0.16) * step(d.y, 5.2)); }
		if (vx && !vz) { float l = q.y; b = max(b, step(d.x, 0.07) * step(0.45, fract(p.y / 6.0)) * step(l, 20.0)); b = max(b, step(abs(d.x - 3.3), 0.05) * step(0.6, fract(p.y / 3.1)) * step(l, 18.0)); b = max(b, step(21.0, l) * step(l, 24.2) * step(0.5, fract(p.x / 1.0))); b = max(b, step(abs(l - 20.0), 0.16) * step(d.x, 5.2)); }
		c = mix(c, vec3(0.62, 0.61, 0.57), b * us * 0.85); r = mix(r, 0.6, b);
		// l'usure des roues, les reprises de goudron, les taches d'huile
		float la = vz && !vx ? d.y : (vx && !vz ? d.x : 9.0); float lg = vz ? p.x : p.y; c *= 1.0 - 0.13 * (smoothstep(0.42, 0.0, abs(la - 0.95)) + smoothstep(0.42, 0.0, abs(la - 2.45))) * mix(0.6, 1.0, g);
		vec2 ca = floor(vec2(lg / 13.0, (vz ? p.y : p.x) / 2.75)); float h = hz(ca); if (h > 0.80 && la < 5.0) { vec2 u = fract(vec2(lg / 13.0, (vz ? p.y : p.x) / 2.75)); vec2 b2 = smoothstep(vec2(0.0), vec2(0.004, 0.018), u - vec2(0.12, 0.10)) * smoothstep(vec2(0.0), vec2(0.004, 0.018), vec2(0.30 + h * 0.5, 0.92) - u); float k = b2.x * b2.y; c *= mix(1.0, 0.70, k * (1.0 - b)); r = mix(r, 0.82, k); }
		{ vec2 tr = vz ? vec2(floor((p.x + 588.0) / 84.0), floor((p.y + 372.0 + 31.0) / 62.0) + 100.0) : vec2(floor((p.x + 588.0 + 42.0) / 84.0) + 300.0, floor((p.y + 372.0) / 62.0)); float ag = hc(tr); if (la < 5.5) { c *= mix(0.52, 0.98, smoothstep(0.0, 0.75, ag)) * vec3(0.97, 0.99, 1.03); float cr = bruit(p * 0.35 + 70.0); c *= 1.0 - 0.18 * smoothstep(0.45, 0.8, cr) * ag; } }
		float hu = smoothstep(0.62, 0.80, bruit(p * 0.55 + 31.0)) * smoothstep(0.35, 0.7, bruit(p * 3.0)); c *= 1.0 - 0.30 * hu * step(la, 3.2); r = mix(r, 0.42, hu * 0.6 * step(la, 3.2));
		// le caniveau en pavés de granit et ses grilles, contre le trottoir
		float cv = 5.5 - la; if (la < 5.5 && cv < 0.30) { vec2 u = vec2(lg / 0.20, cv / 0.15); float jo = smoothstep(0.02, 0.10, min(min(fract(u.x), 1.0 - fract(u.x)), min(fract(u.y), 1.0 - fract(u.y)))); c = vec3(0.30, 0.295, 0.285) * mix(0.75, 1.2, hz(floor(u))) * mix(0.45, 1.0, jo) * mix(0.7, 1.0, g); r = 0.75; b = 0.0;
			float gr = mod(lg + 4.0, 21.0); if (gr < 0.75) { c = vec3(0.075, 0.075, 0.08) * step(0.42, fract(gr / 0.062)) + vec3(0.004); r = 0.45; } }
		vec2 pc = vec2(mod(lg + 7.0, 28.0) - 14.0, la - 1.75); if (la < 5.0) { vec2 z = plaque(pc); c = mix(c, vec3(0.115, 0.11, 0.105) * mix(1.35, 0.55, z.y), z.x); c *= 1.0 - 0.5 * smoothstep(0.05, 0.0, abs(length(pc) - 0.36)); r = mix(r, 0.40, z.x); }
		// le bas-côté de la rue du bord, là où la ville s'arrête : du gravier, puis l'herbe
		float bc = max(min(d.x, d.y) - 5.5, 0.0) * step(8.5, max(d.x, d.y)); if (bc > 0.0) { float hb = smoothstep(0.7, 1.9, bc + g * 1.1 - 0.4); c = mix(texture(gravier, p / 2.2).rgb * 0.75, texture(herbe, p / 3.0).rgb * mix(vec3(0.24, 0.53, 0.24), vec3(0.38, 0.68, 0.33), g), hb); nm = vec3(0.5, 0.5, 1.0); r = 1.0; b = 0.0; }
		c *= mix(0.6, 1.0, smoothstep(0.0, 0.5, min(abs(d.x - 5.5) + step(5.5, d.y) * 0.0, 9.0)) * 0.5 + 0.5);
	} else {
		vec2 e = vec2(36.5, 25.5) - q; float bd = min(e.x, e.y); bool trot = bd < 3.6 && sorte < 4.5;
		if (trot || mn.y < 0.5) { vec4 gd = texture(dalles, p / 2.4); c = gd.rgb * mix(0.72, 1.12, g); nm = texture(dalles_n, p / 2.4).rgb; r = clamp(gd.a, 0.4, 1.0); 
			float gom = smoothstep(0.028, 0.020, length(fract(p / 0.9 + hz(floor(p / 0.9)) * 0.6) - 0.5) * 0.9) * step(0.62, hz(floor(p / 0.9) + 7.0)); c *= 1.0 - 0.38 * gom; c *= 1.0 - 0.22 * smoothstep(0.55, 0.85, bruit(p * 0.42 + 9.0));
			if (bd < 0.28 || mn.y < 0.5) {   // la bordure de granit : grain, joints, arête usée et plus claire
				float lo = e.x < e.y ? p.y : p.x; vec2 gp = (mn.y < 0.5 ? vec2(lo, pl.y) : p) * 62.0; float gn = hz(floor(gp)) * 0.5 + hz(floor(gp * 0.43)) * 0.5; float jt = smoothstep(0.0, 0.012, abs(fract(lo) - 0.5)); c = mix(vec3(0.27, 0.265, 0.26), vec3(0.50, 0.49, 0.475), gn) * mix(0.82, 1.08, g) * mix(0.38, 1.0, jt) * mix(0.9, 1.08, hz(vec2(floor(lo + 0.5), 3.0)));
				if (mn.y >= 0.5) c = mix(c * 1.22, c, smoothstep(0.0, 0.035, bd)); if (mn.y >= 0.5) c *= mix(0.45, 1.0, smoothstep(0.0, 0.015, abs(bd - 0.272))); else c *= mix(0.55, 1.05, smoothstep(0.0, 0.11, pl.y)); nm = vec3(0.5, 0.5, 1.0); r = 0.72; } }
		else if (sorte < 1.5 || sorte > 4.5) { vec4 gd = texture(paves, p / 2.6); c = gd.rgb; r = clamp(gd.a, 0.35, 1.0); float gp = dot(c, vec3(0.33)); c = mix(vec3(gp), c, 0.42) * mix(0.42, 0.80, g) * vec3(0.98, 0.99, 1.0); nm = texture(paves_n, p / 2.6).rgb; dn = 1.2;
			if (sorte < 1.5) {   // les cours et les places : pavés gris, mousse dans les joints, herbe par plaques loin du passage, terre au pied des arbres
				float mo = smoothstep(0.50, 0.78, bruit(p * 0.19 + 13.0) * 0.6 + bruit(p * 0.75 + 5.0) * 0.4); c = mix(c, texture(herbe, p / 3.0).rgb * vec3(0.30, 0.52, 0.24), mo * smoothstep(0.30, 0.62, 1.0 - gp + bruit(p * 4.0) * 0.35) * 0.85); r = mix(r, 1.0, mo);
				float ta = smoothstep(0.60, 0.82, bruit(p * 0.31 + 77.0)); c *= 1.0 - 0.25 * ta; float fi = step(0.985, max(abs(fract(p.x / 10.4) - 0.5), abs(fract(p.y / 10.4) - 0.5)) * 2.0); c = mix(c, c * 1.35, fi * (1.0 - mo)); } }
		else if (sorte < 2.5 || sorte > 3.5) { c = texture(herbe, p / 3.0).rgb * mix(vec3(0.24, 0.53, 0.24), vec3(0.38, 0.68, 0.33), g) * (0.86 + 0.28 * bruit(p * 7.0)); nm = texture(herbe_n, p / 3.0).rgb; r = 1.0; dn = 1.3;
			if (sorte > 3.5) { vec2 o = q; float al = min(min(abs(length(o) - 11.0), abs(o.x / 33.0 - o.y / 22.0) * 18.0 + step(length(o), 11.0) * 9.0), 9.0); al = min(al, max(o.x, 0.0) * 1.0 + step(length(o), 11.0) * 9.0); float k = 1.0 - smoothstep(1.3, 1.7, al + bruit(p * 2.0) * 0.4); c = mix(c, texture(gravier, p / 2.0).rgb * 0.8, k); } }
		else {      // les cours d'usine : dalles de bitume d'âges différents, joints où l'herbe pousse, huile, passages de camions
			c = texture(goudron, p / 4.0).rgb * mix(0.62, 1.05, g); nm = texture(goudron_n, p / 4.0).rgb; vec2 ce = p / vec2(12.0, 10.3); vec2 u = abs(fract(ce) - 0.5); float ag = hc(floor(ce)); c *= mix(0.62, 1.10, ag);
			float jo = min((0.5 - u.x) * 12.0, (0.5 - u.y) * 10.3); float ta = bruit(p * 0.9 + 3.0); c = mix(c, texture(herbe, p / 3.0).rgb * vec3(0.32, 0.50, 0.24), smoothstep(0.16, 0.03, jo + (0.62 - ta) * 0.35) * 0.9); c *= 1.0 - 0.35 * smoothstep(0.10, 0.0, abs(jo - 0.10));
			float hu = smoothstep(0.60, 0.78, bruit(p * 0.33 + 51.0)) * smoothstep(0.30, 0.65, bruit(p * 2.4)); c *= 1.0 - 0.45 * hu; r = mix(r, 0.45, hu * 0.7); c *= 1.0 - 0.16 * smoothstep(0.55, 0.0, abs(abs(q.y - 4.0) - 1.0)) * step(q.x, 31.0); }
	}
	if (mouille > 0.01 && mn.y > 0.5) {   // le sol foncé et brillant, les flaques dans les creux
		float fl = smoothstep(0.62, 0.72, bruit(p * 0.23 + 5.0) * 0.72 + bruit(p * 1.1) * 0.28 + mouille * 0.10) * mouille; if (sorte > 1.5 && sorte < 4.5 && r > 0.95) fl *= 0.25;
		c *= mix(1.0, 0.56, mouille * 0.85); r = mix(r, mix(0.30, 0.04, fl), mouille * 0.9); nm = mix(nm, vec3(0.5, 0.5, 1.0), fl * 0.95); c *= 1.0 - 0.45 * fl;
	}
	ALBEDO = c; NORMAL_MAP = nm; NORMAL_MAP_DEPTH = dn; ROUGHNESS = r; SPECULAR = mix(0.35, 0.6, mouille); EMISSION = c * reverberes(mp, normalize(mn)) * (1.0 + 0.5 * mouille) * (sorte < 0.5 ? 2.1 : 1.0);
	float dc = distance(mp, CAMERA_POSITION_WORLD); if (nuit > 0.02 && mouille > 0.05 && mn.y > 0.5 && dc < 110.0) { vec3 oe = normalize(mp - CAMERA_POSITION_WORLD); float fr = 0.04 + 0.96 * pow(1.0 - clamp(-oe.y, 0.0, 1.0), 5.0); float li = clamp(1.0 - r, 0.0, 1.0); EMISSION += reflets(mp, oe, li) * fr * mix(0.10, 1.0, li * li) * 2.4 * mouille * (1.0 - smoothstep(75.0, 110.0, dc)); }
}
