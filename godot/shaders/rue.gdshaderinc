// La rue au crépuscule : tout l'éclairage est calculé ici (ciel, soleil rasant, réverbères, fenêtres, gyrophares), sans lampe en direct.
uniform sampler2D pierre : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D brique : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D enseignes : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D affiches : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D feuille : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 ciel = vec3(0.20, 0.27, 0.46);
uniform vec3 horizon = vec3(0.62, 0.36, 0.24);
uniform vec3 sol = vec3(0.10, 0.075, 0.06);
uniform vec3 soleil = vec3(2.3, 1.15, 0.50);
uniform vec3 vers_soleil = vec3(-0.42, 0.46, 0.80);
uniform float ombre_h = 9.0;   // sous cette hauteur, les immeubles d'en face cachent le soleil
uniform vec4 lampes[16];       // x, y, z, force
uniform int nb_lampes = 0;
global uniform vec4 gyro;      // bleu de la police : force gauche, force droite, z, écart
varying vec3 mp; varying vec3 mn; varying flat vec2 code; varying float ident;
float h1(float x) { return fract(sin(x * 127.1 + 3.7) * 43758.5453); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
vec3 ciel_vers(vec3 d) { float y = clamp(d.y, 0.0, 1.0); return mix(horizon * 0.8, ciel, pow(y, 0.45)) + soleil * 0.10 * pow(max(0.0, dot(d, normalize(vers_soleil))), 6.0); }
vec3 lumiere(vec3 n, float ao) {
	vec3 l = mix(sol, mix(horizon * 0.55, ciel, clamp(n.y * 0.5 + 0.5, 0.0, 1.0)), smoothstep(-1.0, 0.35, n.y)) * ao * 0.85;
	l += soleil * max(0.0, dot(n, normalize(vers_soleil))) * smoothstep(ombre_h - 2.0, ombre_h + 3.5, mp.y) * smoothstep(0.25, 0.7, ao);
	for (int i = 0; i < nb_lampes; i++) { vec3 v = lampes[i].xyz - mp; float q = dot(v, v); if (q < 260.0) { float a = 1.0 - q / 260.0; l += vec3(1.0, 0.60, 0.27) * lampes[i].w * a * a * (0.25 + 0.75 * max(0.0, dot(n, v) / sqrt(q))) / (1.6 + q * 0.11) * mix(0.45, 1.0, ao); } }
	for (int k = 0; k < 2; k++) { float f = k == 0 ? gyro.x : gyro.y; if (f > 0.0) { vec3 v = vec3(k == 0 ? -gyro.w : gyro.w, 1.7, gyro.z) - mp; float q = dot(v, v); l += vec3(0.06, 0.22, 1.0) * f * (0.2 + 0.8 * max(0.0, dot(n, v) / sqrt(q))) * 30.0 / (30.0 + q); } }
	return l;
}
