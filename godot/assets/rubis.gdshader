shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tissu : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 teinte : source_color;
uniform int coupe;
void fragment() {
	vec3 c = texture(tissu, UV).rgb;
	float valeur = max(max(c.r,c.g),c.b);
	float masque = 1.0;
	if (coupe == 0) {
		// Violet du bikini, sur l'atlas partagé avec le visage.
		masque = smoothstep(0.018,0.07,c.b - max(c.r,c.g));
	} else if (coupe == 1) {
		masque = smoothstep(0.02,0.08,c.b - c.g) * smoothstep(0.01,0.05,c.r - c.g);
	} else if (coupe == 2) {
		masque = 1.0 - smoothstep(0.04,0.13,c.r);
	}
	float gain = coupe == 0 ? 1.25 : (coupe == 1 ? 4.5 : 8.0);
	ALBEDO = mix(c, teinte * clamp(valeur * gain + 0.13,0.0,1.0), masque);
	ROUGHNESS = mix(0.68,0.38,masque);
}
