shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Une fenêtre vue de l'intérieur : une photo du dehors posée loin derrière la vitre. Quand on bouge, le paysage glisse comme pour de vrai.
uniform sampler2D jour_t : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D nuit_t : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float nuit_ = 0.0;
uniform float loin = 9.0;                       // distance de la photo derrière la vitre
uniform vec2 taille = vec2(26.0, 14.6);         // sa taille
uniform float bas = 0.0;                        // hauteur du milieu de la photo par rapport à la vitre
varying vec3 pl; varying vec3 cl;
void vertex() { pl = VERTEX; cl = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
void fragment() {
	vec3 r = pl - cl; vec2 h = pl.xy + r.xy / max(abs(r.z), 0.05) * loin; h.y -= bas;
	vec2 u = h / taille; u.x = abs(mod(u.x + 0.5, 2.0) - 1.0); u.x = 1.0 - u.x; u.y = clamp(0.5 - u.y, 0.004, 0.996);
	vec3 c = mix(texture(jour_t, u).rgb * 1.35, texture(nuit_t, u).rgb * 1.3, nuit_);
	float f = pow(1.0 - abs(normalize(r).z), 4.0); ALBEDO = mix(c, vec3(0.42, 0.44, 0.46) * mix(1.0, 0.35, nuit_), f * 0.35);   // un léger reflet de la pièce, de biais
}
