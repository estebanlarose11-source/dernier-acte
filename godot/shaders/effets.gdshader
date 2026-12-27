shader_type canvas_item;
// Ce qu'on a pris se voit à l'écran : rosé (ecstasy), doux et chaud (joint), net et froid (cocaïne), qui tangue (malaise). Jamais de flou.
uniform sampler2D ecran : hint_screen_texture, filter_linear;
uniform float rose = 0.0; uniform float doux = 0.0; uniform float vif = 0.0; uniform float mal = 0.0; uniform float t = 0.0;
void fragment() {
	vec2 p = SCREEN_UV - 0.5; float d = length(p * vec2(1.0, 0.86)); float bat = 0.5 + 0.5 * sin(t * 2.2);
	vec3 c = texture(ecran, SCREEN_UV + p * mal * 0.02 * sin(t * 3.0)).rgb; float l = dot(c, vec3(0.3, 0.59, 0.11));
	vec3 r = 1.0 - (1.0 - c) * (1.0 - vec3(0.30, 0.03, 0.17) * (0.75 + 0.25 * bat)); r = mix(vec3(dot(r, vec3(0.33))), r, 1.18) * vec3(1.06, 0.90, 1.0); r += vec3(0.24, 0.04, 0.15) * smoothstep(0.30, 0.75, d); c = mix(c, r, rose);
	vec3 h = mix(vec3(l), c, 1.22) * vec3(1.05, 1.03, 0.86) + vec3(0.02, 0.025, 0.0); h *= 1.0 - 0.55 * smoothstep(0.28, 0.80, d); c = mix(c, h, doux);
	vec3 v = (c - 0.5) * 1.16 + 0.51; v = mix(v, v * vec3(0.93, 1.0, 1.09), 0.8); v *= 1.0 - 0.35 * smoothstep(0.42, 0.80, d); c = mix(c, v, vif);
	c = mix(c, vec3(l * 0.5), mal * (0.35 + 0.3 * smoothstep(0.1, 0.6, d) + 0.2 * bat)); COLOR = vec4(c, 1.0);
}
