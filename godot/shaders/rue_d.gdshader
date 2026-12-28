shader_type spatial;
render_mode unshaded, cull_disabled;
#include "rue.gdshaderinc"
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); code = UV2; ident = 0.0; if (UV2.x > 7.5) VERTEX += vec3(sin(TIME * 0.9 + mp.x * 0.7), 0.0, cos(TIME * 0.7 + mp.z * 0.6)) * 0.035 * smoothstep(2.5, 7.0, mp.y); }
void fragment() {
	if (code.x > 7.5) { vec4 f = texture(feuille, UV); if (f.a < 0.45) discard; if (fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) > smoothstep(2.0, 6.5, distance(mp, CAMERA_POSITION_WORLD))) discard; vec3 c = f.rgb * clamp(COLOR.g / 0.15, 0.35, 1.4) * 0.72; vec3 n = normalize(mn); ALBEDO = c * (lumiere(n, COLOR.a) + soleil * 0.25 * pow(max(0.0, dot(normalize(mp - CAMERA_POSITION_WORLD), normalize(vers_soleil))), 3.0) * COLOR.a * smoothstep(3.0, 8.0, mp.y)); }
	else if (code.y > 1.5) ALBEDO = texture(affiches, vec2(UV.x / 3.0, 1.0 - UV.y)).rgb * (lumiere(normalize(mn), 1.0) + 0.25);
	else { vec4 e = texture(enseignes, UV); if (e.a < 0.5) discard; ALBEDO = e.rgb * (code.y > 0.5 ? vec3(1.5) : lumiere(normalize(mn), 1.0) * 0.8 + 0.12); }
}
