shader_type spatial;
// Terrain de la campagne : une seule grille plate par morceau, montée à la bonne hauteur par la carte graphique (data/campagne_h.bin).
#include "ville.gdshaderinc"
uniform sampler2D hauteurs : filter_nearest, repeat_disable;
uniform sampler2D couleur : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D herbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D herbe_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravier : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dalle : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 cours[12];        // cours des lieux : centre x, z, demi-largeurs ; au bord, l'herbe reprend par taches
uniform vec4 cours_t[12];      // couleur, et 1 si c'est une dalle de béton
uniform sampler2D roche : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D roche_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paroi : source_color, filter_linear_mipmap_anisotropic, repeat_enable;   // la vraie falaise des pentes raides
uniform sampler2D paroi_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D golf : filter_linear_mipmap_anisotropic, repeat_disable;   // le golf (tools/art/golf.py) : rouge allée, vert green, bleu sable, rouge et bleu goudron
uniform vec4 golf_r = vec4(-648.0, -1088.0, 1256.0, 456.0);
uniform sampler2D routes : filter_linear, repeat_disable;
varying vec3 mp; varying vec3 nw;
float H(ivec2 i) { return texelFetch(hauteurs, clamp(i, ivec2(0), ivec2(768, 736)), 0).r; }
void vertex() {
	mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ivec2 i = ivec2(round((mp.xz + vec2(3584.0, 3200.0)) / 8.0)); float h = H(i); VERTEX.y += h; mp.y = VERTEX.y;
	NORMAL = normalize(vec3(H(i - ivec2(1, 0)) - H(i + ivec2(1, 0)), 16.0, H(i - ivec2(0, 1)) - H(i + ivec2(0, 1)))); nw = NORMAL; TANGENT = vec3(1.0, 0.0, 0.0); BINORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec3 c = texture(couleur, (mp.xz + vec2(3584.0, 3200.0)) / vec2(6144.0, 5888.0)).rgb; float d = length(mp - CAMERA_POSITION_WORLD);
	// le bas-côté : un liseré de gravier contre la chaussée, puis de l'herbe folle par taches
	float rr = textureLod(routes, (mp.xz + vec2(3584.0, 3200.0)) / vec2(6144.0, 5888.0), 0.0).r * 32.0 - 8.0; if (rr < 12.0) { float ta = texture(gravier, mp.xz / 23.0).g + texture(herbe, mp.xz / 9.0).g; c = mix(c, mix(vec3(0.115, 0.135, 0.045), vec3(0.215, 0.185, 0.090), smoothstep(0.45, 0.85, ta)), smoothstep(0.7, 1.8, rr + ta * 0.6) * smoothstep(10.0, 5.0, rr) * 0.8); }
	vec3 a = texture(herbe, mp.xz / 2.7).rgb; vec3 g = texture(gravier, mp.xz / 2.2).rgb; float v = smoothstep(-0.02, 0.10, c.g - c.r); vec3 t = mix(g, a, max(v, 0.35)); mat2 to = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80)); vec3 t2 = (texture(herbe, mp.xz / 31.0).rgb + texture(herbe, to * mp.xz / 43.0).rgb + texture(gravier, to * mp.zx / 340.0).rgb * 0.33) / 3.0;   // trois photos tournées : plus de rayures vues d'avion
	float l = dot(t, vec3(0.33)) / 0.26; float l2 = dot(t2, vec3(0.33)) / 0.26; c *= mix(mix(l, 1.0, smoothstep(30.0, 160.0, d)), l2, 0.35) * 0.95; float gr = dot(c, vec3(0.35, 0.5, 0.15)); c = mix(vec3(gr), c, 0.72) * vec3(0.86, 0.80, 0.80); ALBEDO = c;
	float dur = 0.0; float ras = 0.0; vec2 gu = (mp.xz - golf_r.xy) / golf_r.zw;
	if (gu.x > 0.0 && gu.y > 0.0 && gu.x < 1.0 && gu.y < 1.0) {
		vec3 k = texture(golf, gu).rgb; float go = min(k.r, k.b); float sa = smoothstep(0.3, 0.7, k.b - go); float al = smoothstep(0.35, 0.65, k.r - go); float ve = smoothstep(0.55, 0.85, k.g); go = smoothstep(0.4, 0.6, go);
		float bd = smoothstep(0.0, 0.05, min(min(gu.x, 1.0 - gu.x) * 2.75, min(gu.y, 1.0 - gu.y))); float b1 = texture(gravier, mp.xz / 61.0).g; float loin = smoothstep(40.0, 200.0, d);
		vec3 fin = mix(texture(herbe, mp.xz / 1.3).rgb, vec3(0.25), 0.35 + 0.4 * loin) / 0.25; float lf = dot(fin, vec3(0.33));
		vec3 dru = vec3(0.060, 0.105, 0.030) * (0.62 + 0.38 * l) * (0.80 + 0.5 * b1); ALBEDO = mix(ALBEDO, dru, bd);
		float ty = sin((mp.x * 0.82 + mp.z * 0.57) * 0.52); float tz = sin((mp.x * -0.57 + mp.z * 0.82) * 0.52); float ba = smoothstep(-0.25, 0.25, ty) * 0.5 + smoothstep(-0.25, 0.25, tz) * 0.5;
		vec3 ras_c = mix(vec3(0.082, 0.150, 0.036), vec3(0.112, 0.196, 0.050), ba) * (0.72 + 0.28 * lf) * (0.92 + 0.2 * b1); ALBEDO = mix(ALBEDO, ras_c, al);
		float bv = smoothstep(-0.3, 0.3, sin((mp.x * 0.3 + mp.z * 0.95) * 2.1)); vec3 ver = mix(vec3(0.110, 0.215, 0.062), vec3(0.128, 0.245, 0.074), bv) * (0.88 + 0.12 * lf); ALBEDO = mix(ALBEDO, ver, ve);
		float rat = 0.5 + 0.5 * sin((mp.x + mp.z * 0.4 + b1 * 6.0) * 21.0); vec3 sab = vec3(0.70, 0.62, 0.46) * (0.86 + 0.10 * rat * (1.0 - loin) + 0.18 * texture(gravier, mp.xz / 5.0).g); sab *= mix(0.55, 1.0, smoothstep(0.55, 0.95, k.b)); ALBEDO = mix(ALBEDO, sab, sa);
		vec3 gou = texture(gravier, mp.xz / 1.4).rgb * vec3(0.30, 0.29, 0.28) + vec3(0.045); ALBEDO = mix(ALBEDO, gou, go);
		ras = max(max(al * 0.65, ve * 0.93), max(sa * 0.8, go * 0.7)); dur = go * 0.6;
	}
	for (int i = 0; i < 12; i++) {
		vec2 e = abs(mp.xz - cours[i].xy) - cours[i].zw; if (cours[i].z < 0.1 || max(e.x, e.y) > 3.0) continue; if (cours_t[i].a < 0.5 && cours[i].w > 12.0) { float ro = 9.0; vec2 k = max(e + ro, vec2(0.0)); e = vec2(length(k) - ro + (texture(gravier, mp.xz / 83.0).g - 0.35) * 14.0 + 1.5); }   // les cours de terre : coins arrondis, bords mangés par l'herbe
	
		vec3 g2 = texture(gravier, mp.xz / 7.3).rgb; float b = dot(g2, vec3(0.33)) * 3.0 + dot(a, vec3(0.33)) * 2.5; float m = smoothstep(1.4, -0.9, max(e.x, e.y) + (b - 1.2) * 2.2);
		float tache = smoothstep(0.42, 0.60, dot(texture(gravier, mp.xz / 47.0).rgb, vec3(0.33)) * 1.3);
		vec3 s = mix(mix(g, g2, 0.45) / 0.42 * cours_t[i].rgb, texture(dalle, mp.xz / 4.0).rgb / 0.5 * cours_t[i].rgb * mix(1.0, dot(g2, vec3(0.33)) / 0.42, 0.35), cours_t[i].a);
		ALBEDO = mix(ALBEDO, s * mix(0.82, 1.06, tache), m); dur = max(dur, m * mix(0.45, 0.95, cours_t[i].a));
	}
	vec3 nn = texture(herbe_n, mp.xz / 2.7).rgb; float nk = 1.1 * (1.0 - max(dur, ras)) * (1.0 - smoothstep(20.0, 90.0, d)); ROUGHNESS = 1.0; SPECULAR = 0.1;
	// la montagne : la roche perce dans les pentes, la neige tient sur les hauteurs
	float haut = smoothstep(26.0, 60.0, mp.y);
	if (haut > 0.0) {
		vec3 n = normalize(nw); vec2 r1 = abs(n.x) > abs(n.z) ? mp.zy : mp.xy; float w = smoothstep(0.80, 0.66, n.y); vec3 ra = texture(roche, mp.xz / 13.0).rgb; vec2 rp = r1 + (texture(roche, r1 / 211.0).rg - 0.3) * 9.0; vec3 rb = texture(paroi, rp / vec2(17.0, 21.0)).rgb; vec3 rc = texture(paroi, rp.yx / vec2(61.0, 47.0) + 0.37).rgb; rb = mix(rb, texture(paroi, rp * vec2(-1.0, 1.0) / vec2(29.0, 26.0) + 0.2).rgb, smoothstep(0.24, 0.40, texture(roche, r1 / 173.0).g)) * (0.66 + rc.g * 0.90); rb = mix(rb, texture(paroi, rp / vec2(190.0, 150.0) + 0.6).rgb * (0.55 + rc.g * 1.1), smoothstep(120.0, 620.0, d) * 0.85); vec3 rl = texture(roche, mp.xz / 97.0).rgb;
		vec3 ro = mix(ra, rb, w) * (0.55 + rl.g * 1.1); float br = dot(ro, vec3(0.33)); float pente = 1.0 - n.y; float rk = smoothstep(0.13, 0.27, pente + (br - 0.30) * 0.30 + (rl.r - 0.35) * 0.22 + smoothstep(210.0, 330.0, mp.y) * 0.05) * haut * (1.0 - dur);
		ALBEDO = mix(ALBEDO, mix(vec3(br), ro, 0.62) * vec3(0.98, 0.98, 1.02) * 1.02, rk); nn = mix(nn, w > 0.5 ? texture(paroi_n, rp / vec2(17.0, 21.0)).rgb : texture(roche_n, mp.xz / 13.0).rgb, rk); nk = mix(nk, 1.5, rk);
		float ne = smoothstep(268.0, 318.0, mp.y + (rl.g - 0.35) * 70.0 + (br - 0.3) * 40.0 - pente * 105.0); ALBEDO = mix(ALBEDO, vec3(0.60, 0.655, 0.735) * (0.80 + 0.16 * l2 + 0.10 * texture(gravier, mp.xz / 9.0).g), ne); nk = mix(nk, 0.35, ne); ROUGHNESS = mix(1.0, 0.72, ne); SPECULAR = mix(0.1, 0.35, ne);
	}
	NORMAL_MAP = nn; NORMAL_MAP_DEPTH = nk;
}
