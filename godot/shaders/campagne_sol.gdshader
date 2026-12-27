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
varying vec3 mp;
float H(ivec2 i) { return texelFetch(hauteurs, clamp(i, ivec2(0), ivec2(640, 480)), 0).r; }
void vertex() {
	mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ivec2 i = ivec2(round((mp.xz + vec2(2560.0, 1920.0)) / 8.0)); float h = H(i); VERTEX.y = h; mp.y = h;
	NORMAL = normalize(vec3(H(i - ivec2(1, 0)) - H(i + ivec2(1, 0)), 16.0, H(i - ivec2(0, 1)) - H(i + ivec2(0, 1)))); TANGENT = vec3(1.0, 0.0, 0.0); BINORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec3 c = texture(couleur, (mp.xz + vec2(2560.0, 1920.0)) / vec2(5120.0, 3840.0)).rgb; float d = length(mp - CAMERA_POSITION_WORLD);
	vec3 a = texture(herbe, mp.xz / 2.7).rgb; vec3 g = texture(gravier, mp.xz / 2.2).rgb; float v = smoothstep(-0.02, 0.10, c.g - c.r); vec3 t = mix(g, a, max(v, 0.35)); vec3 t2 = texture(herbe, mp.xz / 31.0).rgb;
	float l = dot(t, vec3(0.33)) / 0.26; float l2 = dot(t2, vec3(0.33)) / 0.26; c *= mix(mix(l, 1.0, smoothstep(30.0, 160.0, d)), l2, 0.35) * 0.95; float gr = dot(c, vec3(0.35, 0.5, 0.15)); c = mix(vec3(gr), c, 0.72) * vec3(0.86, 0.80, 0.80); ALBEDO = c;
	float dur = 0.0;
	for (int i = 0; i < 12; i++) {
		vec2 e = abs(mp.xz - cours[i].xy) - cours[i].zw; if (cours[i].z < 0.1 || max(e.x, e.y) > 3.0) continue;
		vec3 g2 = texture(gravier, mp.xz / 7.3).rgb; float b = dot(g2, vec3(0.33)) * 3.0 + dot(a, vec3(0.33)) * 2.5; float m = smoothstep(1.4, -0.9, max(e.x, e.y) + (b - 1.2) * 2.2);
		float tache = smoothstep(0.42, 0.60, dot(texture(gravier, mp.xz / 47.0).rgb, vec3(0.33)) * 1.3);
		vec3 s = mix(mix(g, g2, 0.45) / 0.42 * cours_t[i].rgb, texture(dalle, mp.xz / 4.0).rgb / 0.5 * cours_t[i].rgb * mix(1.0, dot(g2, vec3(0.33)) / 0.42, 0.35), cours_t[i].a);
		ALBEDO = mix(ALBEDO, s * mix(0.82, 1.06, tache), m); dur = max(dur, m * mix(0.45, 0.95, cours_t[i].a));
	}
	NORMAL_MAP = texture(herbe_n, mp.xz / 2.7).rgb; NORMAL_MAP_DEPTH = 1.1 * (1.0 - dur) * (1.0 - smoothstep(20.0, 90.0, d)); ROUGHNESS = 1.0; SPECULAR = 0.1;
}
