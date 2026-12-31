shader_type spatial;
// deux matières qui se mêlent en tournant (manips.gd, Remuer)
uniform vec4 a : source_color; uniform vec4 b : source_color; uniform float mele = 0.0;
varying vec2 p;
float al(vec2 x) { return fract(sin(dot(x, vec2(12.9898, 78.233))) * 43758.5453); }
float br(vec2 x) { vec2 i = floor(x); vec2 f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(al(i), al(i + vec2(1, 0)), f.x), mix(al(i + vec2(0, 1)), al(i + vec2(1, 1)), f.x), f.y); }
void vertex() { p = VERTEX.xz; }
void fragment() {
	float r = length(p) * 14.0; float t = atan(p.y, p.x) + r * (1.0 + mele * 5.0); vec2 q = vec2(cos(t), sin(t)) * r; float n = br(q * 2.2 + 4.0) * 0.6 + br(q * 5.0) * 0.4;
	float f = smoothstep(0.42 - 0.30 * mele, 0.58 + 0.42 * mele, n); vec3 c = mix(a.rgb, b.rgb, mix(f, 0.45, mele * mele)); ALBEDO = c * (0.88 + 0.12 * br(q * 14.0)); ROUGHNESS = 0.55 + 0.3 * n;
}
