shader_type spatial;
#include "ville.gdshaderinc"
varying vec3 mp;
float hc(vec2 p) { uvec2 q = uvec2(ivec2(floor(p + 0.5))) * uvec2(1597334673u, 3812015801u); return float((q.x ^ q.y) * 1597334673u) / 4294967295.0; }   // en entiers : avec sin(), deux cases voisines ne tombaient pas d'accord sur une vraie carte graphique, et on voyait des carrés
float b(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); vec4 h = vec4(hc(i), hc(i + vec2(1, 0)), hc(i + vec2(0, 1)), hc(i + vec2(1, 1))); return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y); }
float vague(vec2 p) { return b(p * 0.55 + vec2(TIME * 0.35, TIME * 0.1)) * 0.5 + b(p * 1.3 - vec2(TIME * 0.25, -TIME * 0.2)) * 0.3 + b(p * 3.1 + TIME * 0.5) * 0.2; }
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = mp.xz; float d = length(mp - CAMERA_POSITION_WORLD); float k = 0.32 * clamp(60.0 / d, 0.12, 1.0); float h = vague(p); vec3 n = normalize(vec3((h - vague(p + vec2(0.25, 0.0))) * k * 4.0, 1.0, (h - vague(p + vec2(0.0, 0.25))) * k * 4.0));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); ALBEDO = vec3(0.035, 0.065, 0.06); ROUGHNESS = 0.06; SPECULAR = 0.75; METALLIC = 0.0;
	vec2 q = mod(p + vec2(588.0, 0.0), 84.0); float x = abs(q.x - 42.0) - 22.0; EMISSION = SODIUM * nuit * 0.35 * exp(-x * x * 0.22) * smoothstep(0.52, 0.75, h) * smoothstep(0.0, 1.0, abs(p.y - 93.0) / 22.0);
}
