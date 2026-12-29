shader_type spatial;
render_mode cull_front;
// L'intérieur d'une voiture, vu quand une porte est ouverte : l'envers de la carrosserie habillé de garnitures.
#include "porte_auto.gdshaderinc"
uniform vec3 taille = vec3(1.8, 1.4, 4.2);
varying vec3 lp;
float h1(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
void vertex() { lp = VERTEX; VERTEX -= NORMAL * 0.012; }
void fragment() {
	if (jeter(lp)) discard;
	NORMAL = -NORMAL; float y = lp.y / taille.y; bool porte = ouvre < 0.0; vec3 c = vec3(0.045, 0.046, 0.05); float r = 0.75;
	if (COLOR.a > 0.3 && COLOR.a < 0.5) { c = vec3(0.10, 0.12, 0.13); r = 0.08; }
	else if (y > 0.80) { c = vec3(0.42, 0.41, 0.38); r = 0.95; }
	else { float g = h1(floor(lp.zy * 260.0)); c *= 0.85 + 0.3 * g; float b = po_b.x; if (lp.y < b - 0.07 && lp.y > b - 0.30) { c = vec3(0.13, 0.125, 0.12) * (0.9 + 0.2 * g); r = 0.9; } if (abs(lp.y - (b - 0.31)) < 0.022) { c = vec3(0.02); NORMAL = normalize(NORMAL + vec3(0.0, 0.6, 0.0)); } if (lp.y < 0.32) c = vec3(0.03); }
	ALBEDO = c; ROUGHNESS = r; SPECULAR = 0.4;
}
