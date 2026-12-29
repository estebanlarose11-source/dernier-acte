shader_type spatial;
// Carrosseries : la couleur est dans les sommets (alpha : 1 peinture, 0,8 mat, 0,6 chrome, 0,4 vitre, 0,2 phare, 0 feu arrière) ou dans une image qu'on repeint.
#include "ville.gdshaderinc"
#include "porte_auto.gdshaderinc"
uniform sampler2D image : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool imagee = false;
uniform bool tout = false;            // la peinture est aussi dans les parties mates (Duster)
uniform bool decoupe = false;         // passages de roue découpés dans l'image
uniform vec3 base = vec3(0.5);          // couleur de peinture d'origine
instance uniform vec4 peinture = vec4(1.0, 1.0, 1.0, 0.0);   // a = 1 : repeinte
instance uniform vec2 feux = vec2(0.0);                       // phares, freins
instance uniform float sale = 0.0;
instance uniform vec4 style = vec4(0.0);                       // finition, décoration, vitres, jantes teintées
instance uniform vec4 deux = vec4(1.0);                        // deuxième couleur, ou celle des jantes
uniform vec3 taille = vec3(1.8, 1.4, 4.2);
// les chocs (tole.gd) : où la tôle est enfoncée (w = de combien, en mètres), puis ce qui est cassé : vitres, feux, rayures, pare-chocs (négatif : on ne dessine que le morceau arraché)
instance uniform vec4 b0 = vec4(0.0); instance uniform vec4 b1 = vec4(0.0); instance uniform vec4 b2 = vec4(0.0); instance uniform vec4 b3 = vec4(0.0); instance uniform vec4 b4 = vec4(0.0); instance uniform vec4 b5 = vec4(0.0);
instance uniform vec4 casse = vec4(0.0);
varying float ab;
varying vec3 lp; varying vec3 ln;
varying vec3 mp; varying vec3 mn;
float hs(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float br(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hs(i), hs(i + vec2(1, 0)), f.x), mix(hs(i + vec2(0, 1)), hs(i + vec2(1, 1)), f.x), f.y); }
// la décoration : 0 = première couleur, 1 = deuxième
float motif(int d, vec3 p, vec3 n) {
	float a = abs(p.x) / taille.x; float e = fwidth(p.x / taille.x) + 0.0015; float y = p.y / taille.y; float z = p.z / taille.z;
	if (d == 1) return smoothstep(0.045 - e, 0.045 + e, a) * smoothstep(0.155 + e, 0.155 - e, a) * smoothstep(0.25, 0.45, max(n.y, abs(n.z)));
	if (d == 2) { float x = p.x / taille.x; return max(smoothstep(0.10 - e, 0.10 + e, x) * smoothstep(0.25 + e, 0.25 - e, x), smoothstep(0.27 - e, 0.27 + e, x) * smoothstep(0.285 + e, 0.285 - e, x)) * smoothstep(0.25, 0.45, max(n.y, abs(n.z))); }
	float f = fwidth(y) + 0.002; if (d == 3) return smoothstep(0.80 - f, 0.80 + f, y);
	if (d == 4) return smoothstep(0.40 + f, 0.40 - f, y);
	if (d == 5) { float c = smoothstep(0.45, 0.6, abs(n.x)); float k = fract(z * 5.0 + 0.25) ; float w = 0.45 + 0.13 * (k < 0.55 ? k / 0.55 : (1.0 - k) / 0.45) - 0.25 * z; return c * smoothstep(w - f, w + f, y) * smoothstep(w + 0.13 + f, w + 0.13 - f, y) * step(-0.40, z) * step(z, 0.38); }
	if (d == 6) return smoothstep(-0.30, 0.34, z + (br(p.zy * 7.0) - 0.5) * 0.10);
	return step(0.54, br(p.zy * vec2(2.6, 3.6) + p.x * 1.7) * 0.7 + br(p.zx * 5.0 + 9.0) * 0.3);
}
float br3(vec3 p) { return (br(p.xy + p.z * 3.1) + br(p.zy + p.x * 2.7 + 11.0)) * 0.5; }
vec3 bosse(vec4 b, vec3 p, inout float a) {
	if (b.w <= 0.0) return vec3(0.0);
	vec3 d = p - b.xyz; d.y *= 0.55; float R = 0.42 + b.w * 1.5; float g = exp(-dot(d, d) / (R * R) * 1.5); a = max(a, g * smoothstep(0.0, 0.16, b.w));
	vec3 s = abs(b.x) / taille.x > abs(b.z) / taille.z ? vec3(-sign(b.x), 0.0, 0.0) : vec3(0.0, 0.0, -sign(b.z)); float n = br3(p * 6.5);
	return (s * (0.55 + 0.9 * n) + vec3(n - 0.5, (n - 0.62) * 0.7, 0.0)) * b.w * g;
}
// un éclatement de verre : x = trait, y = morceau tombé
vec2 eclat(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); float d1 = 9.0; float d2 = 9.0; float h = 0.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = vec2(float(x), float(y)); vec2 o = vec2(hs(i + g), hs(i + g + 37.0)); float d = length(g + o - f); if (d < d1) { d2 = d1; d1 = d; h = hs(i + g + 71.0); } else d2 = min(d2, d); }
	return vec2(1.0 - smoothstep(0.0, 0.022 + fwidth(p.x) * 0.9, d2 - d1), h);
}
int morceau(vec3 p) { return p.y > taille.y * 0.40 ? 0 : (p.z > taille.z * 0.5 - 0.30 ? 1 : (p.z < 0.30 - taille.z * 0.5 ? 2 : 0)); }
void vertex() { lp = VERTEX; ab = 0.0;
	vec3 dv = bosse(b0, lp, ab) + bosse(b1, lp, ab) + bosse(b2, lp, ab) + bosse(b3, lp, ab) + bosse(b4, lp, ab) + bosse(b5, lp, ab);
	if (casse.z > 0.35 && lp.y > taille.y * 0.45 && lp.y < taille.y * 0.76) { float z = (lp.z / taille.z - 0.31) / 0.055; dv.y += (casse.z - 0.35) * 0.26 * exp(-z * z) * smoothstep(0.46, 0.30, abs(lp.x) / taille.x); }   // le capot se plie
	VERTEX += dv; ln = NORMAL; mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	if (jeter(lp)) discard;
	if (casse.w > 0.5) { if ((int(casse.w + 0.5) & morceau(lp)) != 0) discard; } else if (casse.w < -0.5) { if (morceau(lp) != int(0.5 - casse.w)) discard; }
	if (ab > 0.02) { vec3 fn = normalize(cross(dFdx(VERTEX), dFdy(VERTEX))); fn *= sign(dot(fn, NORMAL)); float r1 = br3(lp * 17.0) - 0.5; float r2 = br3(lp.zxy * 15.0 + 5.0) - 0.5; NORMAL = normalize(mix(NORMAL, fn, ab * 0.55) + vec3(r1, r2, 0.0) * ab * 1.1); }
	float k = COLOR.a; vec3 c = pow(COLOR.rgb, vec3(2.2)); if (imagee) { vec4 t = texture(image, UV); if (decoupe && t.a < 0.5) discard; c *= t.rgb; } float ro = 0.6; float me = 0.0; float pe = 0.0;
	if (k > 0.9 || (tout && k > 0.7)) {
		pe = 1.0; if (imagee) { vec3 b = pow(base, vec3(2.2)); float lb = max(0.02, max(b.r, max(b.g, b.b))); float lc = max(0.004, max(c.r, max(c.g, c.b))); vec3 e = c / lc - b / lb; float sb = 1.0 - min(b.r, min(b.g, b.b)) / lb; pe = smoothstep(0.55, 0.25, length(e)) * (sb > 0.25 ? 1.0 : smoothstep(0.35, 0.6, lc / lb) * smoothstep(3.5, 2.5, lc / lb)); c = mix(c, peinture.rgb * clamp(lc / lb, 0.0, 1.5), pe * peinture.a); } else c = mix(c, peinture.rgb, peinture.a);
		int fi = int(style.x + 0.5); int de = int(style.y + 0.5); if (de > 0) { float q = motif(de, lp, normalize(ln)); c = mix(c, de == 7 ? mix(deux.rgb, deux.rgb * 0.35, step(0.62, br(lp.zy * 4.5 + 3.0))) : deux.rgb, q * pe); }
		ro = mix(0.45, 0.22, pe); me = 0.25 * pe; CLEARCOAT = pe * 0.9; CLEARCOAT_ROUGHNESS = 0.06;
		if (fi == 1) { float g = hs(floor(lp.zy * 700.0) + floor(lp.x * 700.0)); me = 0.62 * pe; ro = mix(ro, 0.30, pe); c *= mix(1.0, 0.82 + 0.5 * g, pe * smoothstep(9.0, 2.5, length(VERTEX))); }
		else if (fi == 2) { ro = mix(ro, 0.78, pe); me = 0.0; CLEARCOAT = 0.0; }
		else if (fi == 3) { float fr = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 1.4); vec3 t2 = mix(deux.rgb, c.gbr, 0.35); c = mix(c, t2, fr * pe); me = 0.45 * pe; }
		else if (fi == 4) { c = mix(c, mix(vec3(0.92), c * 1.6 + 0.10, 0.55), pe); me = pe; ro = mix(ro, 0.06, pe); CLEARCOAT = 0.0; }
	} else if (k > 0.7) { ro = 0.7; if (style.w > 0.5 && max(c.r, max(c.g, c.b)) > 0.06) { c = deux.rgb; ro = 0.28; me = 0.5; } } else if (k > 0.5) { ro = 0.22; me = 0.95; c = max(c, vec3(0.35)); if (style.w > 0.5) { c = deux.rgb; me = 0.6; } } else if (k > 0.3) { c = vec3(0.015, 0.02, 0.022); ro = 0.05; int vi = int(style.z + 0.5); if (vi > 0) { me = 0.85; c = vi == 1 ? vec3(0.62) : (vi == 2 ? vec3(0.05, 0.16, 0.42) : (vi == 3 ? vec3(0.70, 0.42, 0.10) : vec3(0.45, 0.02, 0.02))); }
		int cv = int(casse.x + 0.5); if (cv > 0) { vec3 n = normalize(ln); int q = n.z > 0.35 ? 0 : (n.z < -0.35 ? 1 : (lp.x > 0.0 ? 2 : 3)); int e = (cv >> (q * 2)) & 3; if (e > 0) { vec2 u = q < 2 ? lp.xy : lp.zy; vec2 o = u - (q < 2 ? vec2(0.22, taille.y * 0.72) : vec2(0.1, taille.y * 0.76)); float rr = length(o); vec2 w = eclat(vec2(atan(o.y, o.x) * 2.6, log(rr + 0.05) * 3.4) + (br(u * 4.0) - 0.5) * 0.5); w.x *= e > 1 ? 1.0 : smoothstep(0.62, 0.30, rr); w = mix(w, eclat(u * 19.0), step(rr, 0.13)); if (e > 1 && w.y > 0.45) { c = vec3(0.004); ro = 1.0; me = 0.0; } else { c = mix(c, vec3(0.72, 0.78, 0.78), w.x * 0.85 + (e > 1 ? 0.10 : 0.03)); ro = mix(ro, 0.6, w.x); } } }
	} 
	else if (k > 0.1) { c = max(c, vec3(0.6)); ro = 0.1; bool mo = (int(casse.y + 0.5) & (lp.x > 0.0 ? 1 : 2)) != 0; if (mo) { c = vec3(0.03) + 0.35 * eclat(lp.xy * 22.0).x; ro = 0.7; } else EMISSION += vec3(1.0, 0.93, 0.78) * feux.x * 5.0; } else { c = vec3(0.35, 0.01, 0.01); ro = 0.15; if ((int(casse.y + 0.5) & (lp.x > 0.0 ? 4 : 8)) != 0) { c = vec3(0.05, 0.01, 0.01) + 0.2 * eclat(lp.xy * 22.0).x; ro = 0.7; } else EMISSION += vec3(1.0, 0.05, 0.02) * (feux.x * 1.2 + feux.y * 5.0); }
	if (pe > 0.0 && ab + casse.z > 0.05) { float u = br3(lp * vec3(5.0, 34.0, 5.0)) * 0.6 + br3(lp * 21.0) * 0.4; float m = smoothstep(0.80 - 0.34 * ab, 0.86 - 0.34 * ab, u + ab * 0.10) * smoothstep(0.05, 0.3, ab); float g2 = smoothstep(0.90 - 0.36 * ab, 0.92 - 0.36 * ab, u); c = mix(c, vec3(0.20, 0.20, 0.21), m); c = mix(c, vec3(0.035), g2 * m); me = mix(me, 0.7, m * (1.0 - g2)); ro = mix(ro, 0.55, max(m, ab * 0.35)); CLEARCOAT *= 1.0 - max(m, ab * 0.6); }
	c = mix(c, vec3(0.16, 0.13, 0.10), sale * smoothstep(1.3, 0.1, mp.y) * 0.6); ALBEDO = c; ROUGHNESS = mix(ro, 0.9, sale * 0.5); METALLIC = me; SPECULAR = 0.55; EMISSION += c * reverberes(mp, normalize(mn));
}
