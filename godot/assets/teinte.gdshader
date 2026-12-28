shader_type spatial;
render_mode cull_disabled;
// Recolore un personnage : haut, bas, peau et cheveux, d'après son image de zones (tools/art/masques_couleurs.py). Force 0 = couleur d'origine.
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D nor : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D zones : filter_linear_mipmap;
uniform vec4 haut = vec4(0.0); uniform vec4 bas = vec4(0.0); uniform vec4 peau = vec4(0.0); uniform vec4 cheveux = vec4(0.0);   // couleur (linéaire), force
uniform vec3 m_haut = vec3(0.2); uniform vec3 m_bas = vec3(0.2); uniform vec3 m_peau = vec3(0.4); uniform vec3 m_cheveux = vec3(0.1);
uniform float coupe = 0.0;
uniform float paille = 0.0;   // tenue de scène : des paillettes sur les vêtements
float lum(vec3 c) { return dot(c, vec3(0.3, 0.59, 0.11)); }
vec3 tissu(vec3 c, vec4 q, vec3 m, float z) { float s = clamp(pow(lum(c) / max(lum(m), 0.004), 0.8), 0.0, 2.2); return mix(c, q.rgb * s, z * q.a); }
void fragment() {
	vec4 t = texture(tex, UV); vec4 z = texture(zones, UV); vec3 c = t.rgb;
	c = tissu(c, haut, m_haut, smoothstep(0.3, 0.7, z.r)); c = tissu(c, bas, m_bas, smoothstep(0.3, 0.7, z.g)); c = tissu(c, cheveux, m_cheveux, smoothstep(0.3, 0.7, 1.0 - z.a));
	c = mix(c, peau.rgb * clamp(c / max(m_peau, vec3(0.01)), 0.0, 1.9), smoothstep(0.3, 0.7, z.b) * peau.a);
	ROUGHNESS = 0.78;
	if (paille > 0.0) { float v = smoothstep(0.3, 0.7, max(z.r, z.g)) * paille; vec2 e = UV * 380.0; vec2 i = floor(e); float h = fract(sin(dot(i, vec2(41.3, 289.1))) * 43758.5); float r = smoothstep(0.5, 0.3, length(fract(e) - 0.5)); float s = pow(max(0.0, sin(h * 44.0 + TIME * 2.2 + VIEW.x * 26.0 + VIEW.y * 19.0)), 14.0);
		vec3 k = haut.rgb; c = mix(c, c * (0.55 + 0.75 * r), v); METALLIC = 0.55 * v; ROUGHNESS = mix(0.78, 0.30, v); EMISSION = (k * 0.9 + 0.25) * s * r * v * 1.6; }
	ALBEDO = clamp(c, 0.0, 1.0); NORMAL_MAP = texture(nor, UV).rgb;
	if (coupe > 0.0) { ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = coupe; }
}
