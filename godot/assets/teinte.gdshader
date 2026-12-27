shader_type spatial;
render_mode cull_disabled;
// Recolore un personnage : haut, bas, peau et cheveux, d'après son image de zones (tools/art/masques_couleurs.py). Force 0 = couleur d'origine.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D nor : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D zones : filter_linear_mipmap;
uniform vec4 haut = vec4(0.0); uniform vec4 bas = vec4(0.0); uniform vec4 peau = vec4(0.0); uniform vec4 cheveux = vec4(0.0);   // couleur (linéaire), force
uniform vec3 m_haut = vec3(0.2); uniform vec3 m_bas = vec3(0.2); uniform vec3 m_peau = vec3(0.4); uniform vec3 m_cheveux = vec3(0.1);
uniform float coupe = 0.0;
float lum(vec3 c) { return dot(c, vec3(0.3, 0.59, 0.11)); }
vec3 tissu(vec3 c, vec4 q, vec3 m, float z) { float s = clamp(pow(lum(c) / max(lum(m), 0.004), 0.8), 0.0, 2.2); return mix(c, q.rgb * s, z * q.a); }
void fragment() {
	vec4 t = texture(tex, UV); vec4 z = texture(zones, UV); vec3 c = t.rgb;
	c = tissu(c, haut, m_haut, smoothstep(0.3, 0.7, z.r)); c = tissu(c, bas, m_bas, smoothstep(0.3, 0.7, z.g)); c = tissu(c, cheveux, m_cheveux, smoothstep(0.3, 0.7, 1.0 - z.a));
	c = mix(c, peau.rgb * clamp(c / max(m_peau, vec3(0.01)), 0.0, 1.9), smoothstep(0.3, 0.7, z.b) * peau.a);
	ALBEDO = clamp(c, 0.0, 1.0); ROUGHNESS = 0.78; NORMAL_MAP = texture(nor, UV).rgb;
	if (coupe > 0.0) { ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = coupe; }
}
