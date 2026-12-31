shader_type spatial;
render_mode cull_disabled;
// Une matière en grains posée sur une surface : sa hauteur est dans une image, refaite quand on la touche (poudre.gd).
uniform sampler2D haut : filter_linear, repeat_disable;
uniform vec4 teinte : source_color = vec4(0.95, 0.95, 0.93, 1.0); uniform vec4 creux : source_color = vec4(0.80, 0.80, 0.79, 1.0);
uniform vec2 taille = vec2(0.30, 0.19); uniform float echelle = 1.0; uniform float seuil = 0.00035; uniform float grain = 1.0;
varying float h;
float al(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float bruit(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(al(i), al(i + vec2(1, 0)), f.x), mix(al(i + vec2(0, 1)), al(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	h = textureLod(haut, UV, 0.0).r; vec2 e = 1.0 / vec2(textureSize(haut, 0));
	float dx = textureLod(haut, UV + vec2(e.x, 0), 0.0).r - textureLod(haut, UV - vec2(e.x, 0), 0.0).r; float dz = textureLod(haut, UV + vec2(0, e.y), 0.0).r - textureLod(haut, UV - vec2(0, e.y), 0.0).r;
	VERTEX.y += h * echelle; NORMAL = normalize(vec3(-dx * echelle / (2.0 * e.x * taille.x), 1.0, -dz * echelle / (2.0 * e.y * taille.y)));
}
void fragment() {
	vec2 g = UV * taille * 2600.0; float b = bruit(g) * 0.6 + bruit(g * 0.37) * 0.4; if (h < seuil * (0.3 + 1.4 * b)) discard;
	ALBEDO = mix(creux.rgb, teinte.rgb, clamp(0.35 + b * 0.9, 0.0, 1.0)); ROUGHNESS = 0.96; SPECULAR = 0.25;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4((bruit(g + 3.7) - 0.5) * 0.7 * grain, 0.0, (bruit(g + 9.1) - 0.5) * 0.7 * grain, 0.0)).xyz);
}
