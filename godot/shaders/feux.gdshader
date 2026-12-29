shader_type spatial;
// Les trois lampes des feux de circulation : chacune sait quand elle s'allume (décalage du carrefour, axe, couleur).
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float temps = 0.0;
varying vec3 c;
void vertex() {
	float k = mod(temps + INSTANCE_CUSTOM.x * 18.0, 18.0); if (INSTANCE_CUSTOM.y > 0.5) k = mod(k - 9.0 + 18.0, 18.0);
	float qui = k < 8.0 ? 2.0 : k < 9.2 ? 1.0 : 0.0; float moi = floor(INSTANCE_CUSTOM.z * 2.0 + 0.5);
	vec3 t = moi < 0.5 ? vec3(1.0, 0.05, 0.02) : moi < 1.5 ? vec3(1.0, 0.45, 0.02) : vec3(0.05, 1.0, 0.35); c = abs(qui - moi) < 0.5 ? t * 2.6 : t * 0.035;
}
void fragment() { float l = length(UV - 0.5) * 2.0; ALBEDO = c * mix(1.0, 0.55, l * l); }
