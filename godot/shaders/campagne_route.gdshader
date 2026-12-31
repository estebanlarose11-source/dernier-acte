shader_type spatial;
// Routes de campagne (UV : x de −1 à 1 en travers, y en mètres) ; sorte 1 : piste d'atterrissage, 2 : autoroute, 3 : chemin de terre
#include "ville.gdshaderinc"
global uniform float mouille;
uniform sampler2D goudron : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D goudron_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float sorte = 0.0; uniform float demi = 3.9;
varying vec3 mp;
float hr(vec2 p) { uvec2 q = uvec2(ivec2(floor(p)) + 60000); uint n = q.x * 1597334677u ^ q.y * 3812015801u; n = (n ^ (n >> 15u)) * 2246822519u; return float((n ^ (n >> 13u)) & 65535u) / 65535.0; }
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 m = vec2(UV.x * demi, UV.y); vec3 c = texture(goudron, mp.xz / 5.0).rgb * 0.95; float b = 0.0; float a = abs(m.x);
	if (sorte < 0.5) { b = step(a, 0.07) * step(0.55, fract(m.y / 9.0)); b = max(b, step(abs(a - demi + 0.55), 0.07)); }
	else if (sorte > 2.5) {   // de la terre, deux ornières et de l'herbe au milieu
		float t = texture(goudron, mp.xz / 2.1).g; float o = smoothstep(0.55, 0.15, abs(a - 0.95 + (texture(goudron, mp.xz / 19.0).g - 0.3) * 0.5)); c = mix(vec3(0.235, 0.165, 0.095), vec3(0.155, 0.105, 0.06), o) * (0.45 + t * 1.9); c = mix(c, vec3(0.13, 0.17, 0.05) * (0.5 + t * 1.6), smoothstep(0.36, 0.12, a + (t - 0.3) * 0.7) * 0.8); }
	else if (sorte > 1.5) { b = step(abs(a - 0.35), 0.08); b = max(b, step(abs(a - demi * 0.5), 0.07) * step(0.6, fract(m.y / 13.0))); b = max(b, step(abs(a - demi + 0.7), 0.1)); }
	else { b = step(a, 0.22) * step(0.5, fract(m.y / 50.0)); b = max(b, step(abs(a - demi + 0.8), 0.15)); b = max(b, step(m.y, 36.0) * step(6.0, m.y) * step(0.45, fract(m.x / 2.6)) * step(a, demi - 2.0)); c *= 0.85; }
	if (sorte < 0.5 || (sorte > 1.5 && sorte < 2.5)) {   // la vie de la route : traces des roues, reprises de goudron, gouttes d'huile, terre au bord
		float g1 = texture(goudron, mp.xz / 27.0).g; float vo = sorte < 0.5 ? abs(a - demi * 0.5) : abs(mod(a, demi * 0.5) - demi * 0.25); c *= mix(0.80, 1.06, smoothstep(0.25, 0.75, abs(vo - 0.75) + (g1 - 0.3) * 0.5)) * mix(0.90, 1.12, smoothstep(0.2, 0.45, g1));
		vec2 k = vec2(step(0.0, m.x), floor(m.y / 23.0)); float al = hr(k + 7.0); if (al > 0.80) { vec2 z = vec2(a - demi * (0.30 + 0.25 * fract(al * 57.0)), mod(m.y, 23.0) - 11.5); vec2 t = vec2(0.6 + fract(al * 91.0), 1.2 + 5.0 * fract(al * 23.0)); float o = max(abs(z.x) - t.x, abs(z.y) - t.y); c = mix(c, vec3(dot(c, vec3(0.33))) * 0.58, smoothstep(0.04, -0.04, o)); c *= 1.0 - 0.45 * smoothstep(0.06, 0.0, abs(o)); b *= 1.0 - 0.75 * step(o, 0.0); }
		vec2 h = floor(m / vec2(1.3, 4.1)); float ho = hr(h + 31.0); vec2 hp = (fract(m / vec2(1.3, 4.1)) - 0.5) * vec2(1.3, 4.1); c *= 1.0 - 0.5 * step(0.9, ho) * smoothstep(0.34, 0.05, length(hp * vec2(1.0, 0.7)) + (texture(goudron, mp.xz / 0.9).g - 0.3) * 0.4) * step(vo, 1.2);
		c = mix(c, vec3(0.20, 0.165, 0.11) * (0.5 + texture(goudron, mp.xz / 1.3).g * 1.6), smoothstep(demi - 1.1, demi - 0.1, a + (g1 - 0.3) * 1.6) * 0.65); b *= 0.72 + 0.5 * smoothstep(0.16, 0.36, texture(goudron, mp.xz / 1.1).g) * step(0.1, g1); }
	float bord = smoothstep(demi - 0.42, demi, a + (texture(goudron, mp.xz / 1.7).r - 0.3) * 0.8); c = mix(c, vec3(0.62, 0.60, 0.55), b * 0.8); ALPHA_SCISSOR_THRESHOLD = 0.5; ALPHA = 1.0 - bord * max(step(sorte, 0.5), step(2.5, sorte)); 
	if (sorte < 0.5) c = mix(c, vec3(0.74, 0.79, 0.86), smoothstep(290.0, 335.0, mp.y + (texture(goudron, mp.xz / 23.0).r - 0.3) * 120.0) * smoothstep(0.25, 0.75, abs(fract(a / 1.9) - 0.5) + a / demi * 0.6) * 0.85 * smoothstep(33.0, 60.0, distance(mp.xz, vec2(130.0, -2478.0))));
	ALBEDO = c * mix(1.0, 0.55, mouille); NORMAL_MAP = texture(goudron_n, mp.xz / 5.0).rgb; NORMAL_MAP_DEPTH = mix(0.8, 0.4, mouille); ROUGHNESS = mix(0.85, 0.24, mouille); SPECULAR = 0.35;
}
