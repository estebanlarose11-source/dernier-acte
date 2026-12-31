#!/usr/bin/env python3
"""Le fusil de chasse juxtaposé (deux canons qui basculent), la canne à pêche et son bouchon.
Repère du fusil : celui du SPAS-12 dans les mains (joueur.gd), 1 unité = 0,40 m, canon vers +z. pip install bpy, puis : python3 -W ignore tools/art/chasse.py [image.png]"""
import bpy, os, sys, math, numpy as np
from mathutils import Vector, Matrix
D = os.path.dirname(os.path.abspath(__file__)) + '/../../godot/assets/'
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
def matiere(n, c, m, r, im=None):
    a = bpy.data.materials.new(n); a.use_nodes = True; t = a.node_tree; b = t.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Metallic'].default_value = m; b.inputs['Roughness'].default_value = r
    if im is not None: i = t.nodes.new('ShaderNodeTexImage'); i.image = im; t.links.new(i.outputs[0], b.inputs['Base Color'])
    return a
def noyer():      # un bois veiné, sombre et chaud
    n = 512; g = np.random.default_rng(5); y, x = np.mgrid[0:n, 0:n] / n; w = sum(np.sin(2 * np.pi * (x * k * 1 + g.random()) + y * 2 * np.pi * int(g.integers(-1, 2))) / k for k in range(1, 6)) * .35; v = .5 + .5 * np.sin(2 * np.pi * (y * 9 + w * .8)); f = g.random((n, 1)) * .10 + g.random((n, n)) * .05
    a = np.array([.115, .048, .020]); b = np.array([.30, .150, .066]); p = a + (b - a) * np.clip(v ** 1.6 * .8 + f, 0, 1)[..., None]; im = bpy.data.images.new('noyer', n, n); q = np.ones((n, n, 4)); q[..., :3] = p ** (1 / 2.2); im.pixels = q.ravel().astype(np.float32); im.pack(); return im
BOIS = matiere('noyer', (1, 1, 1), 0, .38, noyer()); ACIER = matiere('acier', (.030, .034, .045), .92, .27); GRIS = matiere('grave', (.42, .41, .39), .95, .30); NOIR = matiere('noir', (.012, .012, .013), 0, .8); OR = matiere('laiton', (.75, .50, .16), 1, .3); ROUGE = matiere('rouge', (.75, .03, .02), 0, .35); BLANC = matiere('blanc', (.85, .85, .80), 0, .4); LIEGE = matiere('liege', (.42, .24, .11), 0, .9)
class Forme:
    def __init__(s): s.V, s.F, s.U, s.M = [], [], [], []
    def loft(s, S, m, n=20, bouts=True):      # suite de tranches [z, x, y, demi-largeur, demi-hauteur, carré 0..1]
        b = len(s.V); long = 0
        for i, q in enumerate(S):
            z, x, y, a, h = q[:5]; e = 2 + 6 * (q[5] if len(q) > 5 else 0); long += 0 if i == 0 else abs(z - S[i - 1][0]) + abs(y - S[i - 1][2]) * .5
            for k in range(n + 1): t = 2 * math.pi * k / n; c, si = math.cos(t), math.sin(t); s.V.append((x + a * math.copysign(abs(c) ** (2 / e), c), y + h * math.copysign(abs(si) ** (2 / e), si), z)); s.U.append((long * .30, k / n * .5))
        for i in range(len(S) - 1):
            for k in range(n): o = b + i * (n + 1) + k; s.F.append((o, o + 1, o + n + 2, o + n + 1) if S[-1][0] > S[0][0] else (o, o + n + 1, o + n + 2, o + 1)); s.M.append(m)
        if bouts:
            for i in (0, len(S) - 1): c = [b + i * (n + 1) + k for k in range(n)]; s.F.append(c if (i == 0) == (S[-1][0] < S[0][0]) else c[::-1]); s.M.append(m)
        return s
    def tube(s, P, r, m, n=10):
        P = [Vector(p) for p in P]; b = len(s.V); r = r if isinstance(r, (list, tuple)) else [r] * len(P); u = None
        for i, p in enumerate(P):
            d = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized(); u = d.orthogonal().normalized() if u is None else (u - d * u.dot(d)).normalized(); w = d.cross(u)
            for k in range(n + 1): t = 2 * math.pi * k / n; q = p + (u * math.cos(t) + w * math.sin(t)) * r[i]; s.V.append(tuple(q)); s.U.append((k / n * .3, i * .1))
        for i in range(len(P) - 1):
            for k in range(n): o = b + i * (n + 1) + k; s.F.append((o, o + 1, o + n + 2, o + n + 1)); s.M.append(m)
        for i in (0, len(P) - 1): c = [b + i * (n + 1) + k for k in range(n)]; s.F.append(c[::-1] if i == 0 else c); s.M.append(m)
        return s
    def objet(s, n, k=1.0, c=(0, 0, 0)):      # repère du jeu (x, y haut, z avant) vers celui de Blender
        me = bpy.data.meshes.new(n); me.from_pydata([((x - c[0]) * k, -(z - c[2]) * k, (y - c[1]) * k) for x, y, z in s.V], [], s.F); L = list(dict.fromkeys(s.M)); [me.materials.append(m) for m in L]; u = me.uv_layers.new(name='UVMap')
        for p, m in zip(me.polygons, s.M): p.material_index = L.index(m); p.use_smooth = len(p.vertices) == 4
        for l in me.loops: u.data[l.index].uv = s.U[l.vertex_index]
        import bmesh; bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(n, me); sc.collection.objects.link(o); return o
# ───── la crosse et la bascule
A = Forme(); A.loft([[-1.98, 0, -.20, .050, .165, .3], [-1.94, 0, -.20, .056, .170, .2], [-1.70, 0, -.145, .054, .140], [-1.45, 0, -.080, .050, .108], [-1.25, 0, -.020, .046, .080], [-1.10, 0, .030, .044, .062], [-1.00, 0, .070, .047, .062], [-.92, 0, .100, .056, .074, .3]], BOIS, 24)
A.loft([[-2.02, 0, -.20, .047, .160, .3], [-1.98, 0, -.20, .050, .165, .3]], NOIR, 24).loft([[-1.03, 0, .092, .036, .050, .2], [-.96, 0, .108, .058, .078, .5], [-.80, 0, .112, .066, .086, .5], [-.62, 0, .112, .066, .086, .5], [-.60, 0, .100, .064, .070, .5]], GRIS, 28)
A.loft([[-1.04, 0, .158, .010, .008], [-.98, 0, .182, .016, .010], [-.90, 0, .200, .012, .007]], ACIER, 10); A.tube([(0, .040, -.98), (0, -.045, -.975), (0, -.092, -.93), (0, -.095, -.84), (0, -.050, -.79), (0, .035, -.77)], .0085, ACIER, 8)
for z in (-.90, -.85): A.tube([(0, .035, z), (0, -.01, z + .008), (0, -.045, z - .006)], [.010, .008, .006], OR, 8)
for s in (-1, 1): A.tube([(s * .064, .112, -.64), (s * .071, .112, -.64)], .024, ACIER, 14); A.tube([(s * .064, .105, -.80), (s * .0695, .105, -.80)], .014, OR, 12)
# ───── les canons et la longuesse, autour de la charnière (0, .05, -.62)
B = Forme()
for s in (-1, 1): B.loft([[-.60, s * .037, .168, .037, .037], [-.40, s * .036, .170, .034, .034], [0, s * .033, .173, .029, .029], [1.16, s * .029, .178, .0265, .0265]], ACIER, 18).loft([[1.150, s * .029, .178, .0215, .0215], [1.163, s * .029, .178, .0215, .0215]], NOIR, 14)
B.loft([[-.60, 0, .199, .010, .007, .8], [1.155, 0, .199, .0075, .006, .8]], ACIER, 8).loft([[1.13, 0, .208, .006, .006], [1.142, 0, .212, .0065, .0065], [1.154, 0, .208, .006, .006]], OR, 8)
B.loft([[-.60, 0, .118, .058, .050, .3], [-.45, 0, .115, .060, .050, .1], [-.20, 0, .122, .054, .044], [-.05, 0, .135, .040, .032], [.02, 0, .150, .020, .014]], BOIS, 22).loft([[-.615, 0, .10, .045, .035, .5], [-.595, 0, .10, .050, .045, .5]], GRIS, 16)
C = Forme(); [setattr(C, k, []) for k in 'VFUM']
for X in (A, B): n = len(C.V); C.V += X.V; C.U += X.U; C.M += X.M; C.F += [tuple(i + n for i in f) for f in X.F]
a, b = A.objet('crosse'), B.objet('canons'); w = C.objet('arme_juxta', .40, (0, .08, -.42))
def sortir(L, f): bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in L]; bpy.context.view_layer.objects.active = L[0]; bpy.ops.export_scene.gltf(filepath=D + f, export_format='GLB', use_selection=True, export_image_format='JPEG', export_yup=True); print(f, os.path.getsize(D + f), [len(o.data.polygons) for o in L])
sortir([a, b], 'armes/juxta.glb'); sortir([w], 'decor/juxta.glb')
# ───── la canne : poignée à l'origine, le scion loin devant (+z), 2,6 m ; le bouchon
E = Forme(); E.loft([[-.42, 0, 0, .017, .017], [-.40, 0, 0, .019, .019], [-.10, 0, 0, .015, .015], [.18, 0, 0, .013, .013]], LIEGE, 14).loft([[-.10, 0, 0, .0125, .0125], [-.02, 0, 0, .0125, .0125]], NOIR, 14); E.tube([(0, 0, .18), (0, 0, 1.0), (0, 0, 1.8), (0, 0, 2.6)], [.0085, .0062, .004, .0014], ACIER, 8)
E.tube([(0, -.012, -.06), (0, -.055, -.05), (0, -.075, -.03)], .007, NOIR, 8).loft([[-.07, 0, -.095, .022, .022], [-.055, 0, -.095, .028, .028], [-.045, 0, -.095, .018, .018], [-.005, 0, -.095, .018, .018], [.005, 0, -.095, .027, .027], [.012, 0, -.095, .020, .020]], GRIS, 18).tube([(.02, -.095, -.05), (.065, -.095, -.05), (.070, -.135, -.05)], .0045, GRIS, 8).tube([(.070, -.135, -.05), (.105, -.135, -.05)], .009, NOIR, 10)
for z in (.55, 1.05, 1.5, 1.9, 2.25, 2.58): r = .016 - z * .0045; E.tube([(0, -.006 - r + math.cos(t) * r * -1, z) if False else (math.sin(t) * r, -.006 - r + math.cos(t) * r, z) for t in np.linspace(0, 6.283, 11)], .0012, GRIS, 5)
F = Forme(); F.loft([[-.045, 0, 0, .003, .003], [-.030, 0, 0, .014, .014], [-.010, 0, 0, .021, .021], [.002, 0, 0, .021, .021]], BLANC, 14).loft([[.002, 0, 0, .021, .021], [.014, 0, 0, .017, .017], [.028, 0, 0, .006, .006], [.085, 0, 0, .0035, .0035]], ROUGE, 14)
c, d = E.objet('canne'), F.objet('bouchon'); d.data.transform(Matrix.Rotation(-math.pi / 2, 4, 'X')); sortir([c, d], 'ville/peche.glb')
if len(sys.argv) > 1:
    w.hide_render = True; b.location = (0, 0, 0); W = bpy.data.worlds.new('w'); sc.world = W; W.use_nodes = True; W.node_tree.nodes['Background'].inputs[0].default_value = (.75, .78, .85, 1); s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); s.data.energy = 4; s.rotation_euler = (.6, .7, 0); sc.collection.objects.link(s); c.location = (0, 0, -.55); c.scale = (.9,) * 3; d.location = (0, -1.2, -.35); d.scale = (3,) * 3
    ca = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(ca); sc.camera = ca; ca.data.type = 'ORTHO'; ca.data.ortho_scale = 3.5; ca.location = (-6, .4 + 1.2, 1.2); ca.rotation_euler = (Vector((0, .4, -.15)) - ca.location).to_track_quat('-Z', 'Y').to_euler(); sc.render.engine = 'CYCLES'; sc.cycles.samples = 24; sc.render.resolution_x = 1500; sc.render.resolution_y = 560; sc.view_settings.view_transform = 'Standard'; sc.render.filepath = sys.argv[1]; bpy.ops.render.render(write_still=True)
