shader_type spatial;
// l'écran d'une machine à sous que personne ne joue : ses vrais symboles défilent, s'arrêtent, repartent
uniform sampler2D planche : source_color, filter_linear_mipmap;
uniform sampler2D fond : source_color, filter_linear_mipmap;
uniform float n = 8.0;
uniform vec3 teinte = vec3(1.0);
instance uniform float ph = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.7, 289.3)) + ph * 7.1) * 43758.5); }
void fragment() {
	vec3 c = texture(fond, UV).rgb * 1.5; vec2 g = (UV - vec2(0.07, 0.17)) / vec2(0.86, 0.66);
	vec2 b = abs(UV - vec2(0.5, 0.5)) - vec2(0.445, 0.345); float bo = max(b.x, b.y); if (bo < 0.0 && bo > -0.012) c = teinte * 1.3;
	if (g.x > 0.0 && g.x < 1.0 && g.y > 0.0 && g.y < 1.0) {
		float x = g.x * 5.0; float k = floor(x); float T = TIME * 0.16 + ph; float s = floor(T) * 11.0 + 11.0 * smoothstep(0.0, 0.34 + 0.07 * k, fract(T)); float y = g.y * 3.0 - s; float r = floor(y);
		c *= 0.45; float i = floor(h(vec2(k, r)) * n); vec2 q = (vec2(fract(x), fract(y)) - 0.5) * 1.06 + 0.5; vec2 a = (vec2(mod(i, 5.0), floor(i / 5.0)) + clamp(q, 0.02, 0.98)) / vec2(5.0, 4.0);
		vec2 dx = dFdx(UV) * vec2(1.16, 1.1); vec2 dy = dFdy(UV) * vec2(1.16, 1.1); vec4 t = textureGrad(planche, a, dx, dy); c = mix(c, t.rgb, t.a); }
	ALBEDO = vec3(0.0); ROUGHNESS = 0.25; SPECULAR = 0.3; EMISSION = c * 1.15;
}
