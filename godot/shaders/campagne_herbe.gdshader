shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
// Touffes d'herbe et de blé : elles suivent la caméra et prennent la couleur du sol
uniform sampler2D hauteurs : filter_linear, repeat_disable;
uniform sampler2D couleur : source_color, filter_linear, repeat_disable;
uniform float cote = 56.0;
uniform vec4 cours[12];
varying vec3 c;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; vec2 cam = CAMERA_POSITION_WORLD.xz; vec2 q = mod(o.xz - cam + cote * 0.5, cote) - cote * 0.5; vec2 p = cam + q; vec2 u = (p + vec2(3584.0, 3200.0));
	float h = textureLod(hauteurs, (u / 8.0 + 0.5) / vec2(769.0, 737.0), 0.0).r; c = textureLod(couleur, u / vec2(6144.0, 5888.0), 0.0).rgb;
	float ok = step(0.4, h) * smoothstep(1.0, 0.72, length(q) / (cote * 0.5)) * smoothstep(0.0, 0.05, max(c.g * 1.04 - c.r, c.r - 0.30)) * step(c.b, 0.30) * max(step(1138.0, abs(p.x)), max(step(p.y, -604.0), step(728.0, p.y)));
	for (int i = 0; i < 12; i++) { vec2 e = abs(p - cours[i].xy) - cours[i].zw; if (cours[i].z > 0.1 && max(e.x, e.y) < 0.3) ok = 0.0; }
	float g1 = textureLod(hauteurs, ((u + vec2(6.0, 0.0)) / 8.0 + 0.5) / vec2(769.0, 737.0), 0.0).r - h; float g2 = textureLod(hauteurs, ((u + vec2(0.0, 6.0)) / 8.0 + 0.5) / vec2(769.0, 737.0), 0.0).r - h; ok *= mix(1.0, smoothstep(0.62, 0.42, length(vec2(g1, g2)) / 6.0) * smoothstep(275.0, 245.0, h), smoothstep(26.0, 50.0, h));
	float ble = smoothstep(0.02, 0.10, c.r - c.g); vec3 v = mat3(MODEL_MATRIX) * VERTEX; v.y *= mix(0.55, 1.3, ble); v.xz += vec2(sin(TIME * 1.6 + p.x * 0.4), cos(TIME * 1.3 + p.y * 0.5)) * 0.09 * UV.y;
	VERTEX = v * ok + vec3(p.x, h - 0.03, p.y); NORMAL = normalize(vec3(0.0, 1.0, 0.0)); c *= mix(0.55, 1.35, UV.y);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(VERTEX, 1.0)).xyz;
}
void fragment() { ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.05; BACKLIGHT = c * 0.4; NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); }
