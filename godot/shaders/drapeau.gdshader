shader_type spatial;
render_mode cull_disabled;
uniform vec4 coul : source_color;
uniform sampler2D logo : filter_linear_mipmap;
void vertex() { float k = UV.x; VERTEX.z += sin(k * 7.0 - TIME * 4.2) * 0.13 * k + sin(k * 3.0 - TIME * 2.3 + UV.y) * 0.08 * k; NORMAL = normalize(vec3(-cos(k * 7.0 - TIME * 4.2) * 0.5 * k, 0.0, 1.0)); }
void fragment() { vec2 u = (UV - 0.5) * vec2(1.55, 1.0) / 0.78 + 0.5; if (!FRONT_FACING) u.x = 1.0 - u.x; float a = 0.0; if (u.x > 0.0 && u.x < 1.0 && u.y > 0.0 && u.y < 1.0) a = texture(logo, u).a; ALBEDO = mix(coul.rgb, vec3(0.92, 0.86, 0.70), a); ROUGHNESS = 0.92; BACKLIGHT = ALBEDO * 0.25; }
