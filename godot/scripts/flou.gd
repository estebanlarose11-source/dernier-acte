class_name Flou extends CompositorEffect
## Flou de mouvement : chaque point de l'image est étalé dans le sens où il s'est déplacé depuis l'image d'avant (caméra, voitures, gens).
## Se sert des déplacements que FSR 2 calcule déjà : presque rien à payer en plus. La longueur ne dépend pas du nombre d'images par seconde.
const CODE := "#version 450
layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
layout(set = 0, binding = 0) uniform sampler2D image;
layout(set = 0, binding = 1) uniform sampler2D dep;
layout(set = 0, binding = 2) uniform sampler2D prof;
layout(rgba16f, set = 0, binding = 3) uniform writeonly image2D sortie;
layout(push_constant, std430) uniform P { mat4 avant; vec2 t; float force; float maxi; int n; int copie; float r0; float r1; } p;
float bruit(vec2 q) { return fract(52.9829189 * fract(dot(q, vec2(0.06711056, 0.00583715)))); }
// le déplacement d'un point : celui de l'objet s'il bouge ; sinon (-1, -1), et on le retrouve avec la profondeur et la caméra d'avant
vec2 depl(vec2 uv) {
	vec2 v = textureLod(dep, uv, 0.0).xy; if (v.x > -0.99 || v.y > -0.99) return v;
	vec4 q = p.avant * vec4(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0, 1.0 - 2.0 * textureLod(prof, uv, 0.0).r, 1.0); if (q.w <= 0.0001) return vec2(0.0);
	return uv - vec2(q.x / q.w * 0.5 + 0.5, 0.5 - q.y / q.w * 0.5);
}
void main() {
	ivec2 i = ivec2(gl_GlobalInvocationID.xy); if (i.x >= int(p.t.x) || i.y >= int(p.t.y)) return;
	vec2 uv = (vec2(i) + 0.5) / p.t; vec4 c = texelFetch(image, i, 0);
	if (p.copie == 1) { imageStore(sortie, i, c); return; }
	// le plus grand déplacement alentour : le bord d'un objet qui file bave aussi sur ce qui est derrière
	vec2 v = depl(uv); float m = dot(v, v); float z = textureLod(prof, uv, 0.0).r;
	for (int k = 0; k < 4; k++) { vec2 o = vec2(k < 2 ? -1.0 : 1.0, (k & 1) == 0 ? -1.0 : 1.0) * 10.0 / p.t; vec2 w = depl(uv + o); float zz = textureLod(prof, uv + o, 0.0).r; float d = dot(w, w); if (d > m * 1.2 && zz >= z) { v = w; m = d; } }
	v *= p.force; float l = length(v * p.t); if (l < 1.0) { imageStore(sortie, i, c); return; }
	v *= min(1.0, p.maxi / l); float b = bruit(vec2(i)) - 0.5; vec3 s = c.rgb; float q = 1.0;
	for (int k = 0; k < p.n; k++) {
		vec2 u = uv + v * ((float(k) + 0.5 + b) / float(p.n) - 0.5); if (u.x < 0.0 || u.y < 0.0 || u.x > 1.0 || u.y > 1.0) continue;
		// ce qui est net et devant (l'arme, sa propre voiture) ne se mélange pas au décor qui défile
		vec2 w = depl(u) * p.force; float a = clamp(length(w * p.t) / max(1.0, min(l, p.maxi)), 0.0, 1.0); a = max(a, textureLod(prof, u, 0.0).r < z ? 0.6 : 0.0);
		s += min(textureLod(image, u, 0.0).rgb, vec3(24.0)) * a; q += a;
	}
	imageStore(sortie, i, vec4(s / q, c.a));
}"
var rd: RenderingDevice
var sh: RID
var pipe: RID
var ech: RID
var _t := 0
var _avant := Projection()        # la caméra de l'image d'avant
var _der := Vector3.INF
static var dt_fixe := 0.0        # captures : la durée d'une image, imposée
func _init() -> void:
	effect_callback_type = EFFECT_CALLBACK_TYPE_POST_TRANSPARENT; needs_motion_vectors = true; access_resolved_color = false; RenderingServer.call_on_render_thread(_preparer)
func _preparer() -> void:
	rd = RenderingServer.get_rendering_device(); if rd == null: return
	var s := RDShaderSource.new(); s.language = RenderingDevice.SHADER_LANGUAGE_GLSL; s.source_compute = CODE; var b := rd.shader_compile_spirv_from_source(s)
	if b.compile_error_compute != "": push_error(b.compile_error_compute); return
	sh = rd.shader_create_from_spirv(b); pipe = rd.compute_pipeline_create(sh); var e := RDSamplerState.new(); e.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR; e.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR; ech = rd.sampler_create(e)
func _notification(q: int) -> void: if q == NOTIFICATION_PREDELETE and sh.is_valid(): RenderingServer.free_rid(sh); RenderingServer.free_rid(ech)
func _render_callback(_e: int, d: RenderData) -> void:
	var f: float = Reglages.v.flou_mvt * 0.5; var t := Time.get_ticks_usec(); var dt := clampf((t - _t) / 1000000.0, 0.004, 0.1); _t = t; if dt_fixe > 0: dt = dt_fixe
	var S := d.get_render_scene_data(); var ct := S.get_cam_transform(); var vp := S.get_cam_projection() * Projection(ct.affine_inverse()); var M := _avant * vp.inverse(); _avant = vp; var saut := _der.distance_to(ct.origin) > 6.0; _der = ct.origin; if saut: return   # changement de plan : rien à étaler
	if not pipe.is_valid() or f < 0.03 or Reglages.allege >= 3: return
	var B: RenderSceneBuffersRD = d.get_render_scene_buffers(); if B == null: return
	var z := B.get_internal_size(); if z.x < 8: return
	if not B.has_texture("flou", "tampon"): B.create_texture("flou", "tampon", RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT, RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_STORAGE_BIT, RenderingDevice.TEXTURE_SAMPLES_1, z, 1, 1, true, false)
	var im := B.get_color_layer(0); var ta := B.get_texture_slice("flou", "tampon", 0, 0, 1, 1); var ve := B.get_velocity_layer(0); var pr := B.get_depth_layer(0); if not ve.is_valid(): return
	var k := PackedFloat32Array([M.x.x, M.x.y, M.x.z, M.x.w, M.y.x, M.y.y, M.y.z, M.y.w, M.z.x, M.z.y, M.z.z, M.z.w, M.w.x, M.w.y, M.w.z, M.w.w, z.x, z.y, f * 0.0166 / dt, z.x * 0.035 * (0.6 + f)]).to_byte_array(); var n := 6 if Reglages.v.q == 0 else (9 if Reglages.v.q == 1 else 13)
	for i in 2:
		var U := [_u(0, im if i == 0 else ta), _u(1, ve), _u(2, pr), _sortie(3, ta if i == 0 else im)]; var pc := k.duplicate(); pc.append_array(PackedInt32Array([n, i, 0, 0]).to_byte_array())
		var L := rd.compute_list_begin(); rd.compute_list_bind_compute_pipeline(L, pipe); rd.compute_list_bind_uniform_set(L, UniformSetCacheRD.get_cache(sh, 0, U), 0); rd.compute_list_set_push_constant(L, pc, pc.size()); rd.compute_list_dispatch(L, (z.x + 7) / 8, (z.y + 7) / 8, 1); rd.compute_list_end()
func _u(b: int, t: RID) -> RDUniform: var u := RDUniform.new(); u.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE; u.binding = b; u.add_id(ech); u.add_id(t); return u
func _sortie(b: int, t: RID) -> RDUniform: var u := RDUniform.new(); u.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE; u.binding = b; u.add_id(t); return u
