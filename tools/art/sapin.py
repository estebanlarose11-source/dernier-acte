#!/usr/bin/env python3
"""Sapins et rochers de la montagne → godot/assets/ville/montagne.glb, tex/sapin.webp (branches + sapin entier vu de loin), tex/m_roche.webp, tex/roc0/1.webp.
Images et rochers d'origine : Poly Haven (CC0) fir_tree_01, rock_07, rock_09, aerial_rocks_02, rangés dans le dossier donné. python3 -I -W ignore tools/art/sapin.py <dossier>"""
import sys, os, json, numpy as np
from PIL import Image
from scipy.ndimage import uniform_filter
S = os.path.abspath(sys.argv[1]); R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot', 'assets', 'ville'); TX = os.path.join(R, 'tex')
im = lambda f: Image.open(os.path.join(S, f))
d = im('fir_tree_01_twig_diff_1k.jpg').convert('RGB'); a = im('fir_tree_01_twig_alpha_1k.jpg').convert('L'); a = a if a.size == d.size else a.resize(d.size)
print('alpha', np.asarray(a).max(), np.asarray(a).mean()); at = d.copy(); at.putalpha(a); k = d.size[0] / 400
tw = [at.crop([int(v * k) for v in b]) for b in ((112, 145, 262, 312), (250, 170, 388, 335), (252, 0, 395, 155), (75, 5, 172, 122))]
tw = [t.crop(t.getchannel('A').point(lambda v: 255 if v > 90 else 0).getbbox()) for t in tw]
g = np.random.default_rng(4)
def branche(w=512, h=1024):   # une branche entière : la pointe en haut, le pied en bas
    B = Image.new('RGBA', (w, h), (58, 74, 34, 0)); L = []
    for i in range(26):
        y = h * (0.97 - 0.80 * (i / 26) ** 0.95); s = (0.30 + 0.62 * np.sin(np.pi * min(1, 0.22 + i / 26 * 0.80))) * 0.62 * h * 0.44; L.append((y, s, (-1 if i % 2 else 1) * g.uniform(48, 66), g.integers(0, 4)))
    L.append((h * 0.22, h * 0.21, 0, 0)); L.append((h * 0.40, h * 0.24, 6, 1)); L.append((h * 0.60, h * 0.24, -5, 2)); L.append((h * 0.80, h * 0.22, 4, 0))
    ax = Image.new('RGBA', (w, h), (0, 0, 0, 0)); q = np.asarray(ax).copy(); ys = np.arange(int(h * .12), h)
    for y in ys: e = int(1 + 7 * (y / h) ** 1.5); q[y, w // 2 - e:w // 2 + e] = (74, 58, 42, 255)
    B.alpha_composite(Image.fromarray(q))
    for y, s, r, t in L:
        T = tw[t]; f = s / T.size[1]; T = T.resize((max(2, int(T.size[0] * f)), max(2, int(s))), Image.LANCZOS); c = Image.new('RGBA', (int(s * 2.4),) * 2, (0, 0, 0, 0)); c.alpha_composite(T, (c.size[0] // 2 - T.size[0] // 2, c.size[1] // 2 - T.size[1])); c = c.rotate(-r, Image.BICUBIC)
        X = Image.new('RGBA', (w, h), (0, 0, 0, 0)); X.paste(c, (w // 2 - c.size[0] // 2, int(y) - c.size[1] // 2)); B = Image.alpha_composite(B, X)
    return B
def etaler(I):   # la couleur déborde sous la transparence : pas de liseré clair au loin
    x = np.asarray(I).astype(float); al = x[..., 3:] / 255; c = x[..., :3] * al; w = al.copy()
    for r in (2, 6, 18, 60):
        cb = uniform_filter(c, (r * 2 + 1, r * 2 + 1, 1)); wb = uniform_filter(w, (r * 2 + 1, r * 2 + 1, 1))
        m = w < .02; c = np.where(m, cb, c); w = np.where(m, wb, w)
    o = np.where(w > .001, c / np.maximum(w, .001), np.array([48, 60, 30])); return Image.fromarray(np.dstack([o.clip(0, 255), x[..., 3]]).astype('u1'))
BR = branche(); x = np.asarray(BR).astype(float); x[..., :3] *= np.array([.80, .92, .72]); BR = Image.fromarray(x.clip(0, 255).astype('u1'))
# ── les arbres : [points, uv, normales, couleurs]
def sapin(gr, H, ray, etages, par):
    g = np.random.default_rng(gr); V = []; U = []; N = []; C = []; T = []
    def quad(p, uv, n, c):
        i = len(V); V.extend(p); U.extend(uv); N.extend(n); C.extend(c); T.extend([(i, i + 1, i + 2), (i, i + 2, i + 3)])
    for j in range(7):   # le tronc : un bout de l'axe de la branche, très étiré
        a, b = 2 * np.pi * j / 7, 2 * np.pi * (j + 1) / 7; f = lambda q, y, r: (r * np.cos(q), y, r * np.sin(q)); ro = .0135 * H
        quad([f(b, -.6, ro), f(a, -.6, ro), f(a, H * .9, ro * .15), f(b, H * .9, ro * .15)], [(.2505, .985), (.2495, .985), (.2495, .975), (.2505, .975)], [(np.cos(q), 0, np.sin(q)) for q in (b, a, a, b)], [(.55,) * 3] * 2 + [(.4,) * 3] * 2)
    for e in range(etages):
        t = e / (etages - 1); y = H * (.09 + .86 * t ** .92); L = ray * (1 - t) ** .82 * (1.0 if t > .08 else .82) + .28; n_ = max(3, int(round(par * (1 - .45 * t))))
        for k in range(n_):
            q = 2 * np.pi * (k / n_) + e * 2.4 + g.uniform(-.25, .25); l = L * g.uniform(.82, 1.12); pente = (-.62 + .95 * t) + g.uniform(-.08, .08); o = np.array((np.cos(q), 0, np.sin(q))); c = np.array((-o[2], 0, o[0])); la = l * .36 + .10; ti = g.uniform(-.9, .9)
            p0 = np.array((0, y, 0)); p1 = p0 + o * l * .55 + np.array((0, pente * l * .55, 0)); p2 = p0 + o * l + np.array((0, pente * l * .8 + .05 * l, 0)); w = lambda s: c * la * s + np.array((0, ti * la * s, 0)); om = .42 + .45 * t
            nn = lambda p, z: (lambda v: tuple(v / np.linalg.norm(v)))(np.array((p[0], .75 * ray * (1 if z else .8), p[2])) + 1e-3); v1 = .54
            for A, B_, ua, ub, ca, cb in ((p0, p1, 1.0, 1 - v1, om * .45, om * .9), (p1, p2, 1 - v1, 0.0, om * .9, om * 1.35)): quad([A - w(1), A + w(1), B_ + w(1), B_ - w(1)], [(0, ua), (.5, ua), (.5, ub), (0, ub)], [nn(A - w(1), 0), nn(A + w(1), 0), nn(B_ + w(1), 1), nn(B_ - w(1), 1)], [(ca,) * 3] * 2 + [(cb,) * 3] * 2)
            u = np.array((0, l * .34 + .10, 0)); pv = p0 + o * l * .96 + np.array((0, pente * l * .84, 0)); f = lambda p, z: nn(p, z); quad([p0 - u, p0 + u * .7, pv + u * .7, pv - u], [(0, 1), (.5, 1), (.5, .12), (0, .12)], [f(p0 - u, 0), f(p0 + u, 1), f(pv + u, 1), f(pv - u, 0)], [(om * .4,) * 3, (om * .7,) * 3, (om * 1.3,) * 3, (om * .9,) * 3])
    for q in (.3, 1.87): o = np.array((np.cos(q), 0, np.sin(q))) * .5; b = np.array((0, H * .90, 0)); h = np.array((0, H * .13, 0)); quad([b - o, b + o, b + o + h, b - o + h], [(0, .45), (.5, .45), (.5, 0), (0, 0)], [(0, 1, 0)] * 4, [(.95,) * 3] * 4)
    return V, U, N, C, T
MO = dict(sapin0=sapin(1, 13.0, 2.7, 24, 8), sapin1=sapin(7, 9.5, 2.3, 18, 7))
import bpy
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
def objet(n, M):
    V, U, N, C, T = M; m = bpy.data.meshes.new(n); m.from_pydata([(v[0], -v[2], v[1]) for v in V], [], T); u = m.uv_layers.new(name='UVMap'); c = m.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for l in m.loops: u.data[l.index].uv = (U[l.vertex_index][0], 1 - U[l.vertex_index][1])
    for i, k in enumerate(C): c.data[i].color = (*k, 1)
    m.normals_split_custom_set_from_vertices([(q[0], -q[2], q[1]) for q in N]); o = bpy.data.objects.new(n, m); sc.collection.objects.link(o); return o
O = {n: objet(n, M) for n, M in MO.items()}
at = Image.new('RGBA', (1024, 1024), (48, 60, 30, 0)); at.paste(etaler(BR), (0, 0)); tmp = os.path.join(S, 'atlas.png'); at.save(tmp)
mt = bpy.data.materials.new('sapin'); mt.use_nodes = True; nt = mt.node_tree; nt.nodes.clear(); ou = nt.nodes.new('ShaderNodeOutputMaterial'); ti = nt.nodes.new('ShaderNodeTexImage'); ti.image = bpy.data.images.load(tmp); vc = nt.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Col'; mu = nt.nodes.new('ShaderNodeMixRGB'); mu.blend_type = 'MULTIPLY'; mu.inputs[0].default_value = 1
em = nt.nodes.new('ShaderNodeEmission'); tr = nt.nodes.new('ShaderNodeBsdfTransparent'); mi = nt.nodes.new('ShaderNodeMixShader'); li = nt.links.new; li(ti.outputs[0], mu.inputs[1]); li(vc.outputs[0], mu.inputs[2]); li(mu.outputs[0], em.inputs[0]); li(ti.outputs[1], mi.inputs[0]); li(tr.outputs[0], mi.inputs[1]); li(em.outputs[0], mi.inputs[2]); li(mi.outputs[0], ou.inputs[0])
sc.render.engine = 'CYCLES'; sc.cycles.samples = 24; sc.cycles.transparent_max_bounces = 64; sc.render.film_transparent = True; sc.view_settings.view_transform = 'Standard'; sc.render.resolution_x = 512; sc.render.resolution_y = 1024; ca = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(ca); sc.camera = ca; ca.data.type = 'ORTHO'; ca.data.ortho_scale = 14.0; ca.location = (0, -40, 6.7); ca.rotation_euler = (np.pi / 2, 0, 0)
O['sapin0'].data.materials.append(mt); O['sapin1'].hide_render = True; sc.render.filepath = os.path.join(S, 'loin.png'); bpy.ops.render.render(write_still=True)
at.paste(etaler(Image.open(os.path.join(S, 'loin.png')).convert('RGBA')), (512, 0)); at.save(os.path.join(TX, 'sapin.webp'), quality=92, exact=True); O['sapin0'].data.materials.clear()
# le sapin vu de loin : trois plans croisés
V = []; U = []; N = []; C = []; T = []
for q in (0, np.pi / 3, 2 * np.pi / 3):
    o = np.array((np.cos(q), 0, np.sin(q))) * 3.5; i = len(V); V += [tuple(p) for p in (-o + (0, -.3, 0), o + (0, -.3, 0), o + (0, 13.7, 0), -o + (0, 13.7, 0))]; U += [(.5, 1), (1, 1), (1, 0), (.5, 0)]; N += [tuple(v / np.linalg.norm(v)) for v in (-o + (0, 1.5, 0), o + (0, 1.5, 0), o * .4 + (0, 3, 0), -o * .4 + (0, 3, 0))]; C += [(1, 1, 1)] * 4; T += [(i, i + 1, i + 2), (i, i + 2, i + 3)]
O['sapin_l'] = objet('sapin_l', (V, U, N, C, T))
# ── les rochers : séparés, allégés, posés à plat
n = 0
for k, f in enumerate(('rock_07', 'rock_09')):
    G = json.load(open(os.path.join(S, f + '_1k.gltf'))); G['images'] = []; G['textures'] = []; G['materials'] = [{} for _ in G['materials']]; G['samplers'] = []; json.dump(G, open(os.path.join(S, f + '_x.gltf'), 'w')); av = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(S, f + '_x.gltf'))
    for o in [o for o in bpy.data.objects if o not in av and o.type == 'MESH']:
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.separate(type='LOOSE'); bpy.ops.object.mode_set(mode='OBJECT')
    P = sorted([o for o in bpy.data.objects if o not in av and o.type == 'MESH'], key=lambda o: -len(o.data.polygons))[:2]
    for o in P:
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM'); bpy.ops.object.transform_apply(); md = o.modifiers.new('d', 'DECIMATE'); md.ratio = min(1, 700 / len(o.data.polygons)); bpy.ops.object.modifier_apply(modifier='d')
        v = np.array([p.co for p in o.data.vertices]); lo, hi = v.min(0), v.max(0); s = 2.0 / (hi - lo).max(); c = (lo + hi) / 2
        for p in o.data.vertices: p.co = [(p.co[0] - c[0]) * s, (p.co[1] - c[1]) * s, (p.co[2] - lo[2]) * s - .25]
        o.name = o.data.name = 'roc%d' % n; O[o.name] = o; o.data.materials.clear(); print(o.name, f, len(o.data.polygons)); n += 1
    q = im(f + '_diff_1k.jpg').convert('RGB'); x = np.asarray(q).astype(float); gr = x.mean(-1, keepdims=True); m = gr.mean(); x = (gr + (x - gr) * .30) * (118 / m); Image.fromarray(x.clip(0, 255).astype('u1')).save(os.path.join(TX, 'roc%d.webp' % k), quality=90); im(f + '_nor_gl_1k.jpg').save(os.path.join(TX, 'roc%d_n.webp' % k), quality=92)
bpy.ops.object.select_all(action='DESELECT'); [O[q].select_set(True) for q in O]; bpy.ops.export_scene.gltf(filepath=os.path.join(R, 'montagne.glb'), export_format='GLB', use_selection=True, export_materials='NONE', export_vertex_color='ACTIVE', export_all_vertex_colors=True)
q = im('aerial_rocks_02_diff_1k.jpg').convert('RGB'); x = np.asarray(q).astype(float); gr = x.mean(-1, keepdims=True); x = gr + (x - gr) * .55; Image.fromarray(x.clip(0, 255).astype('u1')).save(os.path.join(TX, 'm_roche.webp'), quality=90); im('aerial_rocks_02_nor_gl_1k.jpg').save(os.path.join(TX, 'm_roche_n.webp'), quality=92)
print({n: len(M[4]) for n, M in MO.items()})
