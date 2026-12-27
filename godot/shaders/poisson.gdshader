shader_type spatial;
// Les poissons d'un aquarium : chacun suit son ovale, la queue bat. INSTANCE_CUSTOM : phase, allure, hauteur, largeur du tour ; COLOR : sa couleur.
render_mode cull_disabled;
uniform vec3 cuve = vec3(1.8, 0.55, 0.22);
varying vec4 co; varying vec3 v;
void vertex() {
	co = COLOR; v = VERTEX; float t = TIME * (0.18 + 0.30 * INSTANCE_CUSTOM.y) + INSTANCE_CUSTOM.x * 6.2831; float r = 0.45 + 0.5 * INSTANCE_CUSTOM.w;
	vec3 o = vec3(sin(t) * cuve.x * r, (INSTANCE_CUSTOM.z - 0.5) * 2.0 * cuve.y + 0.05 * sin(t * 3.0), cos(t) * cuve.z * r + (INSTANCE_CUSTOM.w - 0.5) * cuve.z * 0.4);
	vec3 d = normalize(vec3(cos(t) * cuve.x, 0.0, -sin(t) * cuve.z)); vec3 p = VERTEX; float queue = clamp(0.35 - p.x * 8.0, 0.0, 2.0); p.z += sin(TIME * (9.0 + 6.0 * INSTANCE_CUSTOM.y) + p.x * 30.0) * 0.010 * queue;
	mat3 m = mat3(d, vec3(0.0, 1.0, 0.0), cross(d, vec3(0.0, 1.0, 0.0))); VERTEX = o / length(MODEL_MATRIX[0].xyz) + m * p; NORMAL = m * NORMAL;
}
void fragment() { float raie = step(0.5, fract(v.x * 22.0 + co.a * 0.5)) * step(0.5, co.a); ALBEDO = mix(co.rgb, vec3(0.95), raie * 0.85); EMISSION = ALBEDO * 0.22; ROUGHNESS = 0.35; SPECULAR = 0.7; }
