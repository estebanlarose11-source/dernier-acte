shader_type spatial;
// Une goutte qui éclate au sol : un anneau qui s'ouvre et s'efface.
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
varying float vie;
void vertex() { vie = COLOR.a; }
void fragment() { float l = length(UV - 0.5) * 2.0; float r = mix(0.95, 0.15, vie); ALBEDO = vec3(0.72, 0.78, 0.86); ALPHA = smoothstep(0.16, 0.02, abs(l - r)) * vie * 0.42; }
