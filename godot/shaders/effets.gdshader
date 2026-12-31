shader_type canvas_item;
// Ce qu'on a pris se voit à l'écran : rosé (ecstasy), doux et chaud (joint), net et froid (cocaïne), qui tangue (malaise), et les visions des champignons : tout respire, ondule et change de couleur, lentement (jamais d'éclairs). Jamais de flou.
uniform sampler2D ecran : hint_screen_texture, filter_linear;
uniform float rose = 0.0; uniform float doux = 0.0; uniform float vif = 0.0; uniform float mal = 0.0; uniform float trip = 0.0; uniform float t = 0.0;
vec3 teinte(vec3 c, float a) { vec3 k = vec3(0.57735); float q = cos(a); return c * q + cross(k, c) * sin(a) + k * dot(k, c) * (1.0 - q); }
void fragment() {
	vec2 p = SCREEN_UV - 0.5; float d = length(p * vec2(1.0, 0.86)); float bat = 0.5 + 0.5 * sin(t * 2.2);
	// les visions : l'image respire, de lentes vagues la traversent, un tourbillon la tire vers les bords ; on relit toujours un point net
	vec2 uv = SCREEN_UV + p * mal * 0.02 * sin(t * 3.0); float bord = smoothstep(0.05, 0.62, d); float an = atan(p.y, p.x);
	if (trip > 0.001) {
		float r = length(p * vec2(1.6, 1.0)); uv -= p * trip * (0.035 * sin(t * 0.9) + 0.030 * sin(r * 16.0 - t * 1.7) * bord);
		uv += trip * vec2(sin(p.y * 15.0 + t * 1.3) + 0.6 * sin(p.y * 31.0 - t * 0.9), cos(p.x * 13.0 - t * 1.1) + 0.6 * sin(p.x * 27.0 + t * 0.7)) * (0.0035 + 0.0075 * bord);
		float s = trip * 0.10 * bord * sin(t * 0.45); vec2 z = uv - 0.5; uv = 0.5 + vec2(z.x * cos(s) - z.y * sin(s), z.x * sin(s) + z.y * cos(s)); uv = clamp(uv, vec2(0.001), vec2(0.999));
	}
	vec3 c = texture(ecran, uv).rgb;
	if (trip > 0.001) {   // les couleurs glissent, plus loin du centre et dans les ombres ; un arc-en-ciel suit les contours
		vec3 e = c - texture(ecran, clamp(uv + p * 0.012 * trip, vec2(0.001), vec2(0.999))).rgb; float br = clamp(length(e) * 2.6, 0.0, 1.0); float lu = dot(c, vec3(0.3, 0.59, 0.11));
		vec3 k = teinte(c, trip * (0.55 * sin(t * 0.5) + 1.5 * bord * sin(t * 0.33 + d * 7.0) + 0.9 * sin(lu * 9.0 + t * 0.8)));
		vec3 arc = 0.5 + 0.5 * cos(vec3(0.0, 2.09, 4.18) + an * 3.0 + d * 14.0 - t * 1.4); k = mix(vec3(dot(k, vec3(0.33))), k, 1.0 + 0.75 * trip); k += arc * br * 0.45 * trip + (arc - 0.5) * 0.10 * trip * bord; c = mix(c, max(k, vec3(0.0)), min(1.0, trip * 1.1));
	} float l = dot(c, vec3(0.3, 0.59, 0.11));
	vec3 r = 1.0 - (1.0 - c) * (1.0 - vec3(0.30, 0.03, 0.17) * (0.75 + 0.25 * bat)); r = mix(vec3(dot(r, vec3(0.33))), r, 1.18) * vec3(1.06, 0.90, 1.0); r += vec3(0.24, 0.04, 0.15) * smoothstep(0.30, 0.75, d); c = mix(c, r, rose);
	vec3 h = mix(vec3(l), c, 1.22) * vec3(1.05, 1.03, 0.86) + vec3(0.02, 0.025, 0.0); h *= 1.0 - 0.55 * smoothstep(0.28, 0.80, d); c = mix(c, h, doux);
	vec3 v = (c - 0.5) * 1.16 + 0.51; v = mix(v, v * vec3(0.93, 1.0, 1.09), 0.8); v *= 1.0 - 0.35 * smoothstep(0.42, 0.80, d); c = mix(c, v, vif);
	c = mix(c, vec3(l * 0.5), mal * (0.35 + 0.3 * smoothstep(0.1, 0.6, d) + 0.2 * bat)); COLOR = vec4(c, 1.0);
}
