shader_type spatial;
render_mode cull_disabled;
// Sapins : branches de près, trois plans croisés de loin ; la neige se pose au-dessus de 270 m
uniform sampler2D image : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float loin = 0.0;
varying float neige; varying vec3 nw;
void vertex() {
	vec3 p = MODEL_MATRIX[3].xyz; neige = smoothstep(238.0, 290.0, p.y + VERTEX.y * 0.6); nw = normalize(mat3(MODEL_MATRIX) * NORMAL);
	if (loin < 0.5) VERTEX.xz += vec2(sin(TIME * 1.1 + p.x + VERTEX.y * 0.7), cos(TIME * 0.9 + p.z + VERTEX.y * 0.6)) * 0.012 * VERTEX.y * length(VERTEX.xz) * 0.4;
}
void fragment() {
	vec4 t = texture(image, UV); vec2 g = fwidth(UV) * 1024.0; float mip = max(g.x, g.y); ALPHA = t.a * (1.0 + clamp(mip - 1.0, 0.0, 6.0) * 0.22); ALPHA_SCISSOR_THRESHOLD = 0.42;
	vec3 c = t.rgb * COLOR.rgb * vec3(0.74, 0.80, 0.70); float ta = texture(image, UV * 3.1 + 0.3).g; c = mix(c, vec3(0.60, 0.66, 0.74) * (0.45 + 0.55 * COLOR.r), neige * smoothstep(0.55, 0.95, max(nw.y, 0.0) * 0.75 + COLOR.r * 0.35 + (ta - 0.3) * 0.8) * 0.75);
	ALBEDO = c; ROUGHNESS = 0.95; SPECULAR = 0.12; BACKLIGHT = c * 0.35; NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
}
