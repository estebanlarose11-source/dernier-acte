#!/usr/bin/env python3
"""Les animaux (chasse et fermes), les poissons et la canne à pêche. Chaque bête est sculptée en boules fondues ensemble, puis allégée ; la couleur suit la boule la plus proche.
UV.x : morceau (0 corps, 1 à 4 pattes, 5 tête et cou, 6 et 7 ailes, 8 queue) : la marche et le vol sont faits par shaders/bete.gdshader.
Il faut Blender en module (pip install bpy). Usage : python3 -W ignore tools/art/betes.py [image.png] -> godot/assets/ville/betes.glb"""
import bpy, sys, os, math, numpy as np, bmesh
from mathutils import Vector, kdtree
R = os.path.dirname(os.path.abspath(__file__)) + '/../../godot/assets/ville/betes.glb'
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
def c(h): return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
class Bete:
    def __init__(s, n, pas, tri): s.n, s.pas, s.tri = n, pas, tri; s.b = []; s.fins = []
    def t(s, L, coul, part=0, n=6, plat=(1, 1, 1)):      # une suite de boules [x, avant, haut, rayon] ; plat : écrasement
        co = c(coul); L = [np.array(q, float) for q in L]
        for a, b in (zip(L, L[1:]) if len(L) > 1 else [(L[0], L[0])]):
            m = max(1, min(40, int(np.linalg.norm((b - a)[:3]) / max(.35 * min(a[3], b[3]), .003)))) if len(L) > 1 else 1
            for k in range(m + (b is L[-1])): q = a + (b - a) * k / m; s.b.append((*q, co, part, plat))
        return s
    def sym(s, L, coul, parts=(0, 0), **k): s.t(L, coul, parts[0], **k); return s.t([[-q[0], *q[1:]] for q in L], coul, parts[1], **k)
    def fin(s, L, coul, part=0): s.fins.append((L, c(coul), part)); return s      # un bois, une corne : trop mince pour être fondu
    def finsym(s, L, coul, part=0): return s.fin(L, coul, part).fin([[-q[0], *q[1:]] for q in L], coul, part)
    def lame(s, L, coul, part=0): s.fins.append((L, c(coul), part, 1)); return s      # une feuille plate : aile, nageoire, oreille
    def faire(s):
        bm = bmesh.new()
        for x, f, h, r, *_, pl in s.b:
            v = bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1)['verts']
            for q in v: q.co = Vector((q.co.x * r * pl[0] + x, q.co.y * r * pl[1] - f, q.co.z * r * pl[2] + h))
        me = bpy.data.meshes.new(s.n); bm.to_mesh(me); bm.free(); o = bpy.data.objects.new(s.n, me); sc.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True)
        for ty, k in (('REMESH', dict(mode='VOXEL', voxel_size=s.pas)), ('SMOOTH', dict(factor=.5, iterations=5))):
            m = o.modifiers.new('m', ty); [setattr(m, a, b) for a, b in k.items()]; bpy.ops.object.modifier_apply(modifier='m')
        m = o.modifiers.new('m', 'DECIMATE'); m.ratio = min(1, s.tri / (len(o.data.polygons) * 2)); bpy.ops.object.modifier_apply(modifier='m')
        me = o.data; bm = bmesh.new(); bm.from_mesh(me); nb = len(bm.verts); add = []
        for L, co, part, *la in s.fins:
            if la:
                v = [bm.verts.new((q[0], -q[1], q[2])) for q in L]; bm.faces.new(v); bm.faces.new([bm.verts.new((q[0], -q[1], q[2] - .0015)) for q in L][::-1]); add += [(co, part)] * (len(L) * 2); continue
            an = None
            for i, q in enumerate(L):
                p = Vector((q[0], -q[1], q[2])); a = L[max(0, i - 1)]; b = L[min(len(L) - 1, i + 1)]; d = Vector((b[0] - a[0], -(b[1] - a[1]), b[2] - a[2])).normalized(); u = d.orthogonal().normalized(); w = d.cross(u); an2 = [bm.verts.new(p + (u * math.cos(t) + w * math.sin(t)) * q[3]) for t in (0, 1.257, 2.513, 3.770, 5.027)]; add += [(co, part)] * 5
                if an: [bm.faces.new((an[k], an[(k + 1) % 5], an2[(k + 1) % 5], an2[k])) for k in range(5)]
                an = an2
        bmesh.ops.triangulate(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
        kd = kdtree.KDTree(len(s.b)); [kd.insert((q[0], -q[1], q[2]), i) for i, q in enumerate(s.b)]; kd.balance()
        col = np.zeros((len(me.vertices), 4)); pa = np.zeros(len(me.vertices)); col[:, 3] = 1
        for i, v in enumerate(me.vertices):
            if i >= nb: col[i, :3], pa[i] = add[i - nb]; continue
            N = sorted(((v.co - Vector((s.b[j][0], -s.b[j][1], s.b[j][2]))).length - s.b[j][3], j) for _, j, _ in kd.find_n(v.co, 16)); w = np.array([math.exp(-(d - N[0][0]) / (s.pas * .7)) for d, _ in N[:6]]); col[i, :3] = (np.array([s.b[j][4] for _, j in N[:6]]) * w[:, None]).sum(0) / w.sum(); pa[i] = s.b[N[0][1]][5]
        a = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', col.ravel()); u = me.uv_layers.new(name='UVMap'); li = np.zeros(len(me.loops), int); me.loops.foreach_get('vertex_index', li); uv = np.zeros((len(li), 2)); uv[:, 0] = pa[li]; u.data.foreach_set('uv', uv.ravel())
        for p in me.polygons: p.use_smooth = True
        me.materials.append(mat); o.select_set(False); print(s.n, len(me.polygons)); return o
mat = bpy.data.materials.new('bete'); mat.use_nodes = True; nt = mat.node_tree; vc = nt.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Col'; bs = nt.nodes['Principled BSDF']; bs.inputs['Roughness'].default_value = .85; nt.links.new(vc.outputs[0], bs.inputs['Base Color'])
O = []
# ───── cerf et biche
def cervide(n, e, robe, ventre, bois):
    b = Bete(n, .0135, 3400); no = '1c1512'
    b.t([[0, -.62, 1.10, .155], [0, -.45, 1.12, .205], [0, -.15, 1.10, .215], [0, .15, 1.09, .225], [0, .40, 1.12, .205], [0, .55, 1.17, .15]], robe, plat=(.82, 1, 1.08)).t([[0, -.40, .99, .15], [0, 0, .955, .175], [0, .32, .97, .165]], ventre, plat=(.8, 1, 1))
    b.t([[0, .52, 1.20, .15], [0, .68, 1.38, .115], [0, .80, 1.56, .088], [0, .86, 1.68, .078]], robe, 5).t([[0, .62, 1.20, .10], [0, .76, 1.40, .075]], ventre, 5)
    b.t([[0, .85, 1.71, .088], [0, .94, 1.71, .078], [0, 1.05, 1.67, .054], [0, 1.15, 1.635, .042]], robe, 5).t([[0, 1.18, 1.632, .036]], no, 5).t([[0, 1.05, 1.635, .042], [0, 1.13, 1.61, .032]], ventre, 5).sym([[.066, .95, 1.735, .019]], no, (5, 5))
    b.sym([[.07, .83, 1.76, .026], [.14, .80, 1.82, .036], [.20, .77, 1.86, .018]], robe, (5, 5), plat=(1, .5, 1))
    b.sym([[.115, .42, 1.06, .105], [.12, .44, .84, .068], [.115, .42, .66, .044], [.112, .43, .60, .043], [.11, .43, .34, .026], [.11, .43, .12, .027], [.11, .45, .05, .031]], robe, (1, 2)).sym([[.11, .46, .025, .034]], no, (1, 2))
    b.sym([[.12, -.52, 1.06, .150], [.125, -.48, .86, .100], [.12, -.60, .66, .050], [.115, -.66, .56, .038], [.11, -.62, .32, .027], [.11, -.61, .12, .028], [.11, -.59, .05, .032]], robe, (3, 4)).sym([[.11, -.58, .025, .035]], no, (3, 4))
    b.t([[0, -.76, 1.17, .045], [0, -.80, 1.07, .036]], 'e8dcc4', 8).t([[0, -.745, 1.08, .075]], 'dccdb0')
    if bois:
        g = 'a88f6a'; b.finsym([[.045, .85, 1.79, .020], [.13, .80, 1.93, .019], [.24, .73, 2.10, .017], [.30, .70, 2.28, .014], [.27, .72, 2.46, .010], [.22, .76, 2.56, .003]], g, 5)
        for L in ([[.06, .85, 1.83, .014], [.10, .97, 1.89, .011], [.13, 1.05, 2.00, .003]], [[.17, .77, 2.00, .013], [.22, .90, 2.06, .010], [.25, .97, 2.16, .003]], [[.30, .70, 2.26, .012], [.36, .81, 2.33, .009], [.38, .86, 2.43, .003]], [[.285, .71, 2.38, .010], [.35, .66, 2.49, .007], [.37, .65, 2.57, .003]]): b.finsym(L, g, 5)
    return b
O.append(cervide('cerf', 1, '7a4f2e', 'a98a62', True).faire()); bi = cervide('biche', 1, '94653c', 'cfb48c', False).faire(); bi.data.transform(__import__('mathutils').Matrix.Scale(.82, 4)); O.append(bi)
# ───── sanglier
b = Bete('sanglier', .0125, 3000); r, s_, no = '3a3029', '55463a', '14100e'
b.t([[0, -.50, .60, .17], [0, -.30, .63, .235], [0, 0, .65, .265], [0, .25, .68, .27], [0, .42, .66, .22]], r, plat=(.78, 1, 1.08)).t([[0, -.3, .46, .17], [0, .2, .46, .19]], s_, plat=(.8, 1, 1)).t([[0, -.35, .84, .05], [0, 0, .92, .055], [0, .28, .94, .06], [0, .45, .87, .05]], '241c17', plat=(.5, 1, 1.3))
b.t([[0, .48, .66, .195], [0, .62, .62, .165], [0, .76, .55, .115], [0, .90, .47, .075], [0, 1.00, .42, .058]], r, 5).t([[0, 1.035, .41, .055]], '6b4d44', 5, plat=(1, .5, 1)).sym([[.10, .74, .645, .018]], no, (5, 5)).sym([[.10, .58, .80, .035], [.13, .56, .88, .045], [.145, .56, .94, .022]], r, (5, 5), plat=(1, .5, 1)).finsym([[.052, .93, .42, .013], [.082, .96, .44, .011], [.088, .97, .50, .003]], 'e6dcc6', 5)
b.sym([[.13, .30, .55, .115], [.13, .31, .36, .062], [.125, .31, .22, .040], [.125, .32, .09, .034], [.125, .33, .035, .037]], r, (1, 2)).sym([[.13, -.38, .55, .150], [.135, -.36, .40, .085], [.13, -.44, .25, .044], [.125, -.43, .10, .034], [.125, -.42, .035, .037]], r, (3, 4)).fin([[0, -.66, .64, .016], [0, -.71, .55, .012], [0, -.72, .44, .014], [0, -.72, .40, .004]], no, 8); O.append(b.faire())
# ───── lièvre
b = Bete('lievre', .0062, 1700); r, v = '8a6a48', 'd8ccb4'
b.t([[0, -.17, .17, .085], [0, -.05, .175, .080], [0, .08, .165, .066], [0, .15, .175, .050]], r).t([[0, -.1, .125, .06], [0, .08, .125, .045]], v).t([[0, .16, .20, .045], [0, .22, .245, .044], [0, .265, .24, .036], [0, .30, .23, .024]], r, 5).sym([[.036, .245, .258, .0105]], '120c08', (5, 5)).sym([[.018, .20, .28, .012], [.030, .165, .34, .0165], [.036, .14, .40, .012]], r, (5, 5), plat=(1, .55, 1)).sym([[.037, .135, .412, .009]], '1a120c', (5, 5))
b.sym([[.035, .11, .13, .026], [.036, .13, .06, .014], [.036, .15, .012, .013]], r, (1, 2)).sym([[.055, -.15, .13, .058], [.060, -.11, .07, .030], [.058, -.20, .035, .018], [.056, -.08, .012, .016]], r, (3, 4)).t([[0, -.265, .20, .024]], 'efe8da', 8); O.append(b.faire())
# ───── canard colvert, ailes ouvertes
b = Bete('canard', .0062, 1500); g = '8d8678'
b.t([[0, -.20, .17, .030], [0, -.12, .155, .070], [0, 0, .150, .088], [0, .10, .165, .070]], g, plat=(1, 1, .86)).t([[0, .12, .17, .062], [0, .15, .20, .042]], '5a3420').t([[0, .16, .225, .034], [0, .175, .255, .033]], 'e9e6dc', 5).t([[0, .18, .275, .034], [0, .185, .305, .040], [0, .205, .312, .036]], '17452c', 5).t([[0, .24, .300, .020], [0, .275, .293, .017], [0, .30, .290, .013]], 'c8a02c', 5, plat=(1, 1, .5)).sym([[.030, .205, .322, .007]], '0a0806', (5, 5)).t([[0, -.24, .185, .022], [0, -.29, .20, .012]], '1b1b1d', 8, plat=(1.4, 1, .5)).finsym([[.03, .0, .09, .008], [.03, .0, .02, .007], [.03, .035, .008, .010]], 'd8702a')
for s, p in ((1, 6), (-1, 7)):
    for a, z, h, co in ((.05, .30, .0, '8d8678'), (.0, .30, -.002, '26406e')): b.lame([[s * .06, .07 - a * .2, .19 + h], [s * .24, .10, .20 + h], [s * .44, .02, .20 + h], [s * .30, -.07 - a, .195 + h], [s * .06, -.09 - a, .185 + h]][::s], co, p)
O.append(b.faire())
# ───── vache, noire et blanche ou rousse
def vache(n, A, B_):
    b = Bete(n, .0185, 3600); no = '2a2320'; ro = 'c49a86'
    b.t([[0, -.80, 1.08, .24], [0, -.55, 1.10, .32], [0, -.15, 1.06, .36], [0, .25, 1.06, .35], [0, .55, 1.10, .30], [0, .72, 1.14, .22]], A, plat=(.86, 1, 1.0)).t([[0, -.40, .86, .25], [0, .1, .82, .29], [0, .45, .88, .24]], B_, plat=(.9, 1, 1))
    b.sym([[.24, -.30, 1.14, .20], [.25, -.12, 1.02, .18]], B_).t([[0, .30, 1.36, .12]], B_)
    b.t([[0, .70, 1.16, .22], [0, .90, 1.24, .165], [0, 1.05, 1.32, .135]], A, 5).t([[0, 1.06, 1.36, .135], [0, 1.20, 1.31, .115], [0, 1.36, 1.20, .090], [0, 1.44, 1.14, .078]], A, 5).t([[0, 1.21, 1.395, .055], [0, 1.36, 1.27, .05]], 'efe9de', 5).t([[0, 1.47, 1.12, .076]], ro, 5).sym([[.103, 1.17, 1.37, .023]], '0c0908', (5, 5)).sym([[.12, 1.03, 1.42, .04], [.22, 1.00, 1.42, .055], [.29, .99, 1.40, .025]], A, (5, 5), plat=(1, .5, 1)).finsym([[.07, 1.07, 1.47, .028], [.16, 1.07, 1.54, .024], [.20, 1.12, 1.62, .015], [.19, 1.15, 1.67, .004]], 'd9cfb6', 5)
    b.sym([[.19, .52, .95, .165], [.19, .53, .70, .092], [.185, .53, .50, .066], [.18, .53, .28, .046], [.18, .53, .12, .050]], B_, (1, 2)).sym([[.18, .55, .045, .062]], no, (1, 2)).sym([[.20, -.68, .98, .21], [.21, -.66, .74, .125], [.20, -.76, .54, .070], [.19, -.76, .28, .048], [.19, -.75, .12, .052]], B_, (3, 4)).sym([[.19, -.73, .045, .064]], no, (3, 4)).t([[0, -.42, .66, .14]], ro).sym([[.06, -.36, .53, .022], [.06, -.48, .53, .022]], ro).fin([[0, -1.03, 1.22, .030], [0, -1.08, 1.0, .022], [0, -1.08, .62, .020], [0, -1.08, .50, .045], [0, -1.08, .38, .010]], A, 8); return b
O.append(vache('vache', '1f1c1b', 'e9e4da').faire()); O.append(vache('vache2', '8a4a26', '9a5a33').faire())
# ───── mouton
b = Bete('mouton', .0145, 2600); la, no = 'd9cfba', '2b2420'; g = np.random.default_rng(3)
b.t([[0, -.36, .62, .20], [0, -.15, .64, .255], [0, .12, .64, .255], [0, .32, .64, .20]], la, plat=(.95, 1, 1))
for i in range(120): a, t = g.uniform(0, 6.28), g.uniform(-.42, .36); q = .235 if abs(t) < .28 else .175; b.t([[math.cos(a) * q * .95, t, .64 + math.sin(a) * q, g.uniform(.045, .07)]], la if g.random() < .7 else 'c9bda4')
b.t([[0, .36, .74, .15], [0, .47, .82, .125]], la, 5).t([[0, .52, .86, .085], [0, .62, .82, .065], [0, .70, .77, .048]], no, 5).t([[0, .47, .94, .075]], la, 5).sym([[.075, .50, .88, .024], [.15, .48, .85, .030]], no, (5, 5), plat=(1, .5, .8)).sym([[.056, .59, .855, .011]], 'c8a85a', (5, 5)).sym([[.10, .24, .46, .055], [.10, .25, .26, .030], [.10, .25, .04, .030]], no, (1, 2)).sym([[.11, -.28, .46, .065], [.11, -.32, .26, .031], [.11, -.30, .04, .030]], no, (3, 4)).t([[0, -.56, .62, .05], [0, -.59, .50, .04]], la, 8); O.append(b.faire())
# ───── poule
b = Bete('poule', .0062, 1300); p = '9a5228'
b.t([[0, -.10, .22, .075], [0, 0, .20, .095], [0, .07, .22, .075]], p).t([[0, .08, .26, .058], [0, .10, .32, .036]], 'b5733a', 5).t([[0, .105, .365, .032]], p, 5).t([[0, .11, .405, .010], [0, .09, .412, .010], [0, .07, .405, .009]], 'c01818', 5, plat=(.5, 1, 1.4)).t([[0, .125, .335, .012]], 'c01818', 5).t([[0, .137, .365, .011], [0, .165, .358, .004]], 'd8a040', 5).sym([[.026, .115, .373, .006]], '0a0806', (5, 5)).t([[0, -.14, .28, .045], [0, -.19, .34, .035], [0, -.21, .38, .018]], '5a2c14', 8, plat=(.5, 1, 1)).sym([[.085, .02, .215, .05], [.085, -.07, .215, .04]], '7a3d1c', plat=(.35, 1, 1)).finsym([[.04, 0, .13, .010], [.04, 0, .02, .008], [.04, .05, .007, .006]], 'd8a040', 1); O.append(b.faire())
# ───── les poissons, 1 m de long : on les met à l'échelle de la prise
def poisson(n, L, dos, ventre, nag, bandes=None, plat=.55, moust=False):
    b = Bete(n, .0085, 1100); b.t([[0, f, h, r_] for f, h, r_ in L], dos, plat=(plat, 1, 1)).t([[0, f, h - r_ * .42, r_ * .72] for f, h, r_ in L[1:-1]], ventre, plat=(plat * 1.15, 1, 1)); f0 = L[-1][0]
    if bandes:
        for f in np.linspace(L[1][0], L[-3][0], 6): r_ = np.interp(-f, [-q[0] for q in L], [q[2] for q in L]); b.t([[0, f, r_ * .35, r_ * .80]], bandes, plat=(plat * 1.12, .16, 1))
    b.lame([[0, f0 + .06, .025], [0, f0 - .13, .13], [0, f0 - .08, 0], [0, f0 - .13, -.13], [0, f0 + .06, -.025]], nag, 8); m = max(q[2] for q in L); b.lame([[0, .08, m * .85], [0, .0, m * 1.75], [0, -.12, m * 1.35], [0, -.16, m * .8]], nag); b.lame([[0, -.12, -m * .75], [0, -.20, -m * 1.5], [0, -.25, -m * .6]], nag)
    r1 = L[1][2]; b.sym([[r1 * plat * .92, L[1][0] - .005, r1 * .25, .013]], 'd8c050').sym([[r1 * plat * 1.05, L[1][0] - .003, r1 * .25, .008]], '0a0806')
    if moust: b.finsym([[.03, L[0][0], 0, .005], [.12, L[0][0] + .05, -.02, .004], [.18, L[0][0] - .02, -.06, .002]], dos)
    return b
O.append(poisson('p_gardon', [(.42, 0, .035), (.33, 0, .075), (.18, 0, .125), (0, 0, .145), (-.18, 0, .10), (-.32, 0, .05), (-.42, 0, .035)], '6f7f7a', 'dfe2da', 'b8472c').faire())
O.append(poisson('p_perche', [(.42, 0, .035), (.32, 0, .085), (.16, 0, .135), (0, 0, .140), (-.18, 0, .09), (-.32, 0, .045), (-.42, 0, .032)], '6f7a3a', 'd6cf9c', 'c8501e', '2c3218').faire())
O.append(poisson('p_brochet', [(.50, -.005, .022), (.40, 0, .040), (.28, 0, .062), (0, 0, .078), (-.22, 0, .070), (-.34, 0, .040), (-.43, 0, .028)], '58683a', 'cfcf9e', '8a5a2a').faire())
O.append(poisson('p_carpe', [(.42, -.01, .045), (.33, 0, .10), (.17, .01, .165), (0, .01, .175), (-.18, 0, .12), (-.32, 0, .06), (-.42, 0, .042)], '8a6a30', 'd9b870', '6a4a22', plat=.62).faire())
O.append(poisson('p_silure', [(.48, 0, .065), (.38, 0, .095), (.22, 0, .095), (0, 0, .080), (-.22, 0, .055), (-.36, 0, .035), (-.46, 0, .022)], '3a3d38', 'a8a690', '2c2e2a', plat=1.05, moust=True).faire())
O.append(poisson('p_truite', [(.44, 0, .032), (.35, 0, .062), (.18, 0, .092), (0, 0, .100), (-.20, 0, .072), (-.34, 0, .042), (-.43, 0, .034)], '7a6a3c', 'e0c890', '9a5a30', plat=.6).faire())
bpy.ops.object.select_all(action='SELECT'); bpy.ops.export_scene.gltf(filepath=R, export_format='GLB', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_yup=True, export_materials='NONE') ; print(os.path.getsize(R))
if len(sys.argv) > 1:
    x = 0
    for i, o in enumerate(O):
        if o.name.startswith('p_'): o.location = ((i - 9) * .75 - .5, -2.6, .3); o.rotation_euler = (0, 0, 1.57)
        else: o.location = ([0, 2.0, 3.9, 5.4, 6.4, 8.2, 10.6, 12.6, 14.0][i] - 6.5, 0, 0); o.rotation_euler = (0, 0, 1.0)
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.6, .7, .85, 1); s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); s.data.energy = 3; s.rotation_euler = (.8, .2, .6); sc.collection.objects.link(s); bpy.ops.mesh.primitive_plane_add(size=60)
    ca = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(ca); sc.camera = ca; ca.data.type = 'ORTHO'; ca.data.ortho_scale = 17; ca.location = (.4, -12, 5); ca.rotation_euler = (1.25, 0, 0); sc.render.engine = 'CYCLES'; sc.cycles.samples = 12; sc.render.resolution_x = 1900; sc.render.resolution_y = 760; sc.view_settings.view_transform = 'Standard'; sc.render.filepath = sys.argv[1]; bpy.ops.render.render(write_still=True)
