shader_type spatial;
// Carrosseries : la couleur est dans les sommets (alpha : 1 peinture, 0,8 mat, 0,6 chrome, 0,4 vitre, 0,2 phare, 0 feu arrière) ou dans une image qu'on repeint.
#include "ville.gdshaderinc"
uniform sampler2D image : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool imagee = false;
uniform bool tout = false;            // la peinture est aussi dans les parties mates (Duster)
uniform bool decoupe = false;         // passages de roue découpés dans l'image
uniform vec3 base = vec3(0.5);          // couleur de peinture d'origine
instance uniform vec4 peinture = vec4(1.0, 1.0, 1.0, 0.0);   // a = 1 : repeinte
instance uniform vec2 feux = vec2(0.0);                       // phares, freins
instance uniform float sale = 0.0;
varying vec3 mp; varying vec3 mn;
void vertex() { mp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	float k = COLOR.a; vec3 c = pow(COLOR.rgb, vec3(2.2)); if (imagee) { vec4 t = texture(image, UV); if (decoupe && t.a < 0.5) discard; c *= t.rgb; } float ro = 0.6; float me = 0.0; float pe = 0.0;
	if (k > 0.9 || (tout && k > 0.7)) {
		pe = 1.0; if (imagee) { vec3 b = pow(base, vec3(2.2)); float lb = max(0.02, max(b.r, max(b.g, b.b))); float lc = max(0.004, max(c.r, max(c.g, c.b))); vec3 e = c / lc - b / lb; float sb = 1.0 - min(b.r, min(b.g, b.b)) / lb; pe = smoothstep(0.55, 0.25, length(e)) * (sb > 0.25 ? 1.0 : smoothstep(0.35, 0.6, lc / lb) * smoothstep(3.5, 2.5, lc / lb)); c = mix(c, peinture.rgb * clamp(lc / lb, 0.0, 1.5), pe * peinture.a); } else c = mix(c, peinture.rgb, peinture.a);
		ro = mix(0.45, 0.22, pe); me = 0.25 * pe; CLEARCOAT = pe * 0.9; CLEARCOAT_ROUGHNESS = 0.06;
	} else if (k > 0.7) ro = 0.7; else if (k > 0.5) { ro = 0.22; me = 0.95; c = max(c, vec3(0.35)); } else if (k > 0.3) { c = vec3(0.015, 0.02, 0.022); ro = 0.05; } 
	else if (k > 0.1) { c = max(c, vec3(0.6)); ro = 0.1; EMISSION += vec3(1.0, 0.93, 0.78) * feux.x * 5.0; } else { c = vec3(0.35, 0.01, 0.01); ro = 0.15; EMISSION += vec3(1.0, 0.05, 0.02) * (feux.x * 1.2 + feux.y * 5.0); }
	c = mix(c, vec3(0.16, 0.13, 0.10), sale * smoothstep(1.3, 0.1, mp.y) * 0.6); ALBEDO = c; ROUGHNESS = mix(ro, 0.9, sale * 0.5); METALLIC = me; SPECULAR = 0.55; EMISSION += c * reverberes(mp, normalize(mn));
}
