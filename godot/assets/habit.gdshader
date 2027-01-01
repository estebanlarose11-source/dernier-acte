shader_type spatial;
render_mode cull_disabled;
// Un vêtement découpé (scripts/habits.gd) : couleur, motif et imprimé. UV2 = place au repos (x, y en mètres) ; COLOR.r = pièce de raccord (0 rien, 0.25 tissu du haut, 0.5 du bas, 0.75 chaussette) ; COLOR.g = devant ou derrière.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D nor : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D zones : filter_linear_mipmap;
uniform sampler2D dessin : filter_linear_mipmap, repeat_disable;
uniform bool essai = false; uniform int piece = 0;         // 0 tête, 1 haut, 2 bas, 3 chaussures
uniform vec4 teinte = vec4(0.0); uniform vec3 moyenne = vec3(0.2);
uniform vec4 peau = vec4(0.0); uniform vec3 m_peau = vec3(0.4); uniform vec4 cheveux = vec4(0.0); uniform vec3 m_cheveux = vec3(0.1);
uniform vec4 cravate = vec4(0.0);
uniform vec3 c2 = vec3(0.8);   // deuxième couleur du motif
uniform int motif = 0; uniform float epaule = 0.0; uniform float coupe = 0.0;
uniform bool net = false;     // t-shirt, chemise, pull : tout le bas du corps est du même tissu, même là où l'image d'origine montre autre chose
uniform vec4 sous = vec4(0.0);   // couleur du raccord quand la moyenne du tissu ne veut rien dire
uniform bool suite = false;   // le raccord sous la chemise continue son tissu
uniform bool sans_peau = false; uniform float droit = 0.0; uniform float ceinture = 0.0; uniform float ourlet = 9.0; uniform bool long = false;
uniform float col = 0.0; uniform vec4 culotte = vec4(0.0); uniform vec3 m_culotte = vec3(0.1); uniform bool sans_cou = false; uniform bool natte_ = false; uniform float chapeau = 0.0; uniform bool tuyau = false; uniform bool tete_neuve = false; uniform bool net_bord = false; uniform float dessous = 0.020; uniform bool cache = false; uniform float fin = 0.0; uniform vec4 gorge = vec4(0.0); uniform float nuque = 0.0; uniform float bc = 0.0; uniform bool plein = false;   // couleur de peau de la tête, pour que le cou soit d’une seule pièce ; en dessous de « nuque », plus un cheveu
 uniform vec4 bas_peau = vec4(0.0);   // habits Meshy : hauteur du col, couleur du pantalon porté dessous, cheville affinée dans la chaussure
void vertex() {   // ce qui passe dessous rentre un peu, pour ne pas percer le tissu du dessus
	float d = 0.0; if (COLOR.r > 0.1 && (COLOR.r < 0.4 || COLOR.r > 0.6)) d = (droit > 0.0 ? 0.003 : 0.012) + 0.022 * smoothstep(ceinture + 0.05, ceinture, UV2.y) * step(COLOR.r, 0.4); else if (piece == 2) d = dessous * smoothstep(ourlet - 0.05, ourlet - 0.005, UV2.y); else if (piece == 0 && textureLod(zones, UV, 0.0).a > 0.5) d = max(0.007 * smoothstep(1.50, 1.47, UV2.y), col > 0.0 ? 0.020 * COLOR.b * smoothstep(col + 0.03, col - 0.005, UV2.y) : 0.0); else if (piece == 3) d = 0.006 * smoothstep(0.09, 0.13, UV2.y);
	if (fin > 0.0 && COLOR.r > 0.6) d = fin;
	if (d > 0.0) VERTEX -= normalize(NORMAL) * d / length(MODEL_MATRIX[0].xyz);
	// ce qui est porté dessous recule aussi un peu dans la profondeur, sans bouger à l'écran : quoi que fasse le mouvement, le tissu du dessus reste devant
	float b = 0.0; if (COLOR.r > 0.1 && COLOR.r < 0.4) b = piece == 1 ? 0.035 : 0.042; else if (piece == 2) b = 0.035 * smoothstep(ourlet - 0.03, ourlet + 0.01, UV2.y); else if (piece == 0 && textureLod(zones, UV, 0.0).a > 0.5) b = 0.022 * smoothstep(1.485 - bc, 1.465 - bc, UV2.y); else if (COLOR.r > 0.6) b = 0.03;
	if (piece == 0 && COLOR.r < 0.1 && UV2.y + bc < 1.56 && textureLod(zones, UV, 0.0).a < 0.5) b = -0.03;   // les longs cheveux tombent sur l’habit, jamais dedans
	if (b != 0.0) { vec3 v = transpose(mat3(MODEL_MATRIX)) * (CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz) / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz); vec3 r = VERTEX - v; VERTEX += normalize(r) * b / length(MODEL_MATRIX[0].xyz); }
}
float lum(vec3 c) { return dot(c, vec3(0.3, 0.59, 0.11)); }
float ha(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float br(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(ha(i), ha(i + vec2(1, 0)), f.x), mix(ha(i + vec2(0, 1)), ha(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec4 t = texture(tex, UV); vec4 z = texture(zones, UV); vec3 c = t.rgb; vec3 n = texture(nor, UV).rgb; vec2 p = UV2; float r = 0.78;
	bool mixte = COLOR.r > 0.4 && COLOR.r < 0.6; bool pan = mixte && piece == 1 && droit > 0.0 && z.g > z.r;   // chemise rentrée : la ceinture d’origine devient du tissu, sinon on voit le jour
	bool comble = plein && piece == 2 && UV2.y > 0.62 && (mixte && z.r > z.g || net_bord && z.r > 0.5);   // là où l’image d’origine montrait un autre haut : du tissu du pantalon, pas un trou
	if (mixte && !pan && !comble && !(net && piece == 1 && teinte.a > 0.5 && p.y > ceinture - 0.02) && (piece == 1 ? z.g > z.r : z.r > z.g)) discard; if (!mixte && COLOR.r > 0.1 && COLOR.r < 0.4 && UV2.y < ceinture && culotte.a < 0.5) discard;
	if (chapeau > 0.0 && COLOR.r < 0.1 && z.a < 0.5 && UV2.y > chapeau + 0.04 * (COLOR.g - 0.5)) discard;   // les cheveux sont sous le chapeau
	if (tuyau && piece == 1 && !mixte && COLOR.r > 0.1 && COLOR.r < 0.4) discard;   // le pantalon monte jusqu’à la chemise : pas de bande de tissu entre les deux
	bool natte = natte_ && COLOR.r < 0.1 && z.a < 0.5 && UV2.y + bc < 1.53; if (natte) { c = moyenne; z = vec4(1.0, 0.0, 0.0, 1.0); n = vec3(0.5, 0.5, 1.0); }   // ses longs cheveux dans le dos : du tissu, pour les autres têtes
	bool gorge_ici = false; if (sans_cou && COLOR.r < 0.1 && UV2.y + bc > 1.33) {   // un haut récent : son tissu, la peau de sa gorge (teinte comme la nôtre), et rien de sa tête (carte faite par tools/art/zones_meshy.py)
		if (z.b > 0.5) { if (UV2.y + bc > 1.50 || abs(UV2.x) > 0.16) discard; gorge_ici = true; } else if (z.r < 0.5 || z.a < 0.5) discard; }
	if (tete_neuve && COLOR.r < 0.1 && UV2.y + bc < 1.60 && (z.r > 0.5 || z.b > 0.5 && (abs(UV2.x) > 0.075 || UV2.y + bc < 1.575 && COLOR.g < 0.35))) discard;   // une tête récente portée avec un autre haut : ni reste de son col, ni éclat de peau autour du cou (la gorge refaite est dessous)
	if (net && piece == 2 && UV2.y > ourlet + 0.012 && abs(UV2.x) < 0.30) discard;   // sous le t-shirt, rien du pantalon ne doit percer
	if (cache && piece == 2 && UV2.y > ourlet + 0.10 && (abs(UV2.x) > 0.125 || COLOR.g < 0.45)) discard;   // sous le manteau, on ne garde que ce qui se voit devant
	if (net_bord && (COLOR.r < 0.1 || mixte)) {   // la coupe suit l’image, au pixel près : ni bout de pantalon sous une veste, ni bout de chaussure sous un ourlet
		if (piece == 1 && z.g > 0.5 && UV2.y < 1.25) discard;
		if (piece == 2 && !comble && (z.r > 0.5 || max(z.r, max(z.g, z.b)) < 0.4 && UV2.y < 0.32 && z.a > 0.5)) discard;
		if (piece == 3 && z.g > 0.5) discard; }
	if (sans_peau && z.b > 0.5) discard;
	if (piece == 1 && COLOR.r < 0.1 && droit > 0.0 && UV2.y < ceinture && abs(UV2.x) < 0.24) discard;
	float s = clamp(pow(lum(c) / max(lum(moyenne), 0.004), 0.8), 0.0, 2.0); float v = piece == 3 ? 1.0 - smoothstep(0.3, 0.7, z.b) : smoothstep(0.3, 0.7, piece == 1 ? z.r : z.g); if (piece == 0) v = 0.0;
	if (long && UV2.y < 0.35) v = 1.0 - smoothstep(0.3, 0.7, z.b);
	if (teinte.a > 0.5 && (piece == 1 || piece == 2)) { vec4 zf = vec4(0.0); vec2 px = 7.0 / vec2(textureSize(zones, 0)); for (int i = 0; i < 8; i++) { float an = float(i) * 0.7854; zf = max(zf, texture(zones, UV + vec2(cos(an), sin(an)) * px * (i % 2 == 0 ? 1.0 : 0.6))); } v = max(v, smoothstep(0.4, 0.6, piece == 1 ? zf.r : zf.g) * (1.0 - smoothstep(0.45, 0.75, z.b)) * (1.0 - smoothstep(0.3, 0.6, piece == 1 ? z.g : z.r)) * (piece == 1 && UV2.y + bc > 1.36 && abs(UV2.x) < 0.12 ? 1.0 - smoothstep(0.05, 0.2, z.b) : 1.0)); }   // les ourlets et les coutures, au bord de la zone, prennent aussi la couleur
	float sk = smoothstep(0.3, 0.7, z.b); if (teinte.a > 0.5 && piece == 1) { float mx = max(t.r, max(t.g, t.b)); float gr = (1.0 - smoothstep(0.18, 0.32, (mx - min(t.r, min(t.g, t.b))) / max(mx, 0.01))) * smoothstep(0.12, 0.25, mx); sk *= 1.0 - gr; v = max(v, gr * smoothstep(0.3, 0.7, z.b)); } vec3 q = mix(c, teinte.rgb * s, teinte.a);
	if (piece == 0 && COLOR.r > 0.1) { v = 0.0; sk = 1.0; } else if (COLOR.r > 0.1 && !mixte || pan || comble) { v = 1.0; sk = 0.0; q = COLOR.r > 0.65 ? vec3(0.03) : mix(moyenne, teinte.rgb, teinte.a); s = 1.0; n = vec3(0.5, 0.5, 1.0);
		if (suite && COLOR.r < 0.65) { vec3 b = texture(tex, vec2(0.25 + p.x * 0.33, 0.74 + (0.95 - p.y) * 0.33)).rgb; q = mix(b, teinte.rgb * clamp(pow(lum(b) / max(lum(moyenne), 0.004), 0.8), 0.0, 2.0), teinte.a); } }
	if (net && piece == 1 && (COLOR.r < 0.1 || mixte) && !pan && teinte.a > 0.5) { float k = smoothstep(ceinture + 0.13, ceinture + 0.11, p.y) * step(abs(p.x), 0.24) * (1.0 - smoothstep(0.3, 0.7, z.r)) * (1.0 - sk); q = mix(q, teinte.rgb * 0.9, k); v = max(v, k); s = mix(s, 0.9, k); }
	if (culotte.a > 0.5 && COLOR.r > 0.1 && COLOR.r < 0.4) q = culotte.rgb * clamp(pow(lum(t.rgb) / max(lum(m_culotte), 0.004), 0.8), 0.85, 1.12);
	if (bas_peau.a > 0.5 && COLOR.r > 0.65) { q = bas_peau.rgb; r = 0.62; }
	if (sous.a > 0.0 && COLOR.r > 0.1 && COLOR.r < 0.4) q = mix(sous.rgb, teinte.rgb, teinte.a);
	if (motif > 0 && COLOR.r < 0.65 && !(culotte.a > 0.5 && COLOR.r > 0.1 && COLOR.r < 0.4)) {
		float m = 0.0; float w = fwidth(p.y) * 1.2 + 0.0005;
		if (motif == 1) m = smoothstep(-w, w, abs(fract(p.y / 0.046) - 0.5) * 0.046 - 0.0125);
		else if (motif == 2) m = 1.0 - smoothstep(0.0, w + 0.0008, abs(fract(p.x / 0.022) - 0.5) * 0.022 - 0.0008);
		else if (motif == 3) { float a = smoothstep(-w, w, abs(fract(p.x / 0.07) - 0.5) * 0.07 - 0.0175); float b = smoothstep(-w, w, abs(fract(p.y / 0.07) - 0.5) * 0.07 - 0.0175); m = (a + b) * 0.5; }
		else if (motif == 4) { float a = br(p * 13.0 + 3.0) * 0.65 + br(p * 31.0) * 0.35; m = smoothstep(0.50, 0.53, a); q = mix(q, q * 0.35, smoothstep(0.60, 0.62, br(p * 11.0 + 40.0) * 0.7 + br(p * 27.0) * 0.3)); }
		else if (motif == 5) m = smoothstep(-w, w, 0.045 - abs(p.y - 1.30));
		else if (motif == 6) { vec2 g = p / 0.034; vec2 i = floor(g); m = smoothstep(0.24, 0.18, length(fract(g + vec2(0.5 * mod(i.y, 2.0), 0.0)) - 0.5)); }
		else if (motif >= 10 && piece == 1) { vec2 g = vec2(p.x, 1.255 - p.y) / 0.21 + 0.5; vec4 im = texture(dessin, g); m = im.a * step(0.0, g.x) * step(g.x, 1.0) * step(0.0, g.y) * step(g.y, 1.0) * smoothstep(0.55, 0.62, COLOR.g); if (motif == 10) { q = mix(q, im.rgb, m); m = 0.0; } }
		q = mix(q, c2 * mix(1.0, s, 0.8), m);
	}
	c = mix(c, q, v);
	vec3 pe = mix(m_peau, peau.rgb, peau.a); if (piece == 1 && gorge.a > 0.5) { sk = mix(sk, 1.0, smoothstep(0.4, 0.8, COLOR.a)); v *= 1.0 - smoothstep(0.4, 0.8, COLOR.a); }
	if (piece == 0 && gorge.a < 0.5) { float k = step(UV2.y, 1.52) * z.a * (1.0 - sk); c = mix(c, pe, k); n = mix(n, vec3(0.5, 0.5, 1.0), k); }   // le col de son ancien habit devient de la peau
	if (cravate.a > 0.0) { float k = (1.0 - v) * (1.0 - sk) * smoothstep(0.062, 0.05, abs(p.x)) * step(p.y, 1.47) * step(1.0, p.y) * step(0.5, COLOR.g); c = mix(c, cravate.rgb * clamp(lum(c) / 0.10, 0.25, 1.6), k * smoothstep(0.55, 0.35, lum(c))); }
	if (epaule > 0.0) { float e = smoothstep(-0.003, 0.003, abs(p.x) - (epaule + 0.045 * smoothstep(1.42, 1.22, p.y))); c = mix(c, pe * mix(1.0, clamp(s, 0.7, 1.25), 0.35), e * v); n = mix(n, vec3(0.5, 0.5, 1.0), 0.7 * e * v); r = mix(r, 0.62, e * v); }
	c = mix(c, peau.rgb * clamp(t.rgb / max(m_peau, vec3(0.01)), 0.0, 1.9), sk * peau.a);
	if (piece == 1 && gorge.a > 0.5) { float yy = p.y + bc; if (gorge_ici) { sk = 1.0; c = t.rgb; } if (COLOR.r < 0.1) sk = max(sk, smoothstep(1.38, 1.42, yy) * step(abs(p.x), 0.10) * (1.0 - smoothstep(0.15, 0.4, max(z.r, z.g)))); float g = smoothstep(1.33, 1.42, yy) * step(abs(p.x), 0.16) * sk; c = mix(c, gorge.rgb * mix(clamp(lum(t.rgb) / max(lum(m_peau), 0.01), 0.8, 1.1), 1.0, smoothstep(1.40, 1.46, yy)), g); r = mix(r, 0.7, g); n = mix(n, vec3(0.5, 0.5, 1.0), g * smoothstep(1.40, 1.46, yy)); }
	if (piece == 0) { float h = smoothstep(0.3, 0.7, 1.0 - z.a); c = mix(c, cheveux.rgb * clamp(pow(lum(t.rgb) / max(lum(m_cheveux), 0.004), 0.8), 0.0, 2.2), h * cheveux.a); }
	if (piece == 0 && gorge.a > 0.5) {   // sous le menton, la peau devient unie et rejoint celle du haut : un seul cou, sans couture ni reste de col ou de cheveux
		float yy = UV2.y + bc; bool rac = COLOR.r > 0.1; float dos = smoothstep(0.60, 0.48, COLOR.g) * 0.055; float bs = rac ? 1.0 : smoothstep(1.60, 1.555, yy - dos) * (nuque > 0.0 ? 1.0 : max(z.a, smoothstep(0.55, 0.75, lum(t.rgb) / max(lum(gorge.rgb), 0.01))));   // derrière, plus haut : la nuque n’a ni barbe ni menton à garder

		if (nuque > 0.0 && !rac) bs = max(bs, smoothstep(nuque, nuque - 0.012, UV2.y) * smoothstep(0.525, 0.425, COLOR.g));
		if (!rac) bs *= smoothstep(0.06, 0.14, COLOR.g);   // une queue de cheval reste des cheveux
		c = mix(c, gorge.rgb * (rac ? 1.0 : mix(clamp(lum(t.rgb) / max(lum(gorge.rgb), 0.01), 0.75, 1.15), 1.0, smoothstep(1.575, 1.545, yy - dos))), bs); n = mix(n, vec3(0.5, 0.5, 1.0), bs); r = mix(r, 0.7, bs); }
	if (piece == 3) r = 0.45;
	ALBEDO = clamp(c, 0.0, 1.0); ROUGHNESS = r; NORMAL_MAP = n;
	if (essai && !FRONT_FACING) { ALBEDO = vec3(0.0); EMISSION = vec3(1.0, 0.0, 1.0); SPECULAR = 0.0; }
	if (coupe > 0.0 && COLOR.r < 0.1) { ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = coupe; }
}