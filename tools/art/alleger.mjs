// Allège un modèle sans toucher au reste : node alleger.mjs entrée.glb sortie.glb <triangles voulus pour la plus grosse pièce>
import { NodeIO } from '@gltf-transform/core'; import { ALL_EXTENSIONS } from '@gltf-transform/extensions'; import { MeshoptSimplifier as M } from 'meshoptimizer';
await M.ready; const [, , a, b, n] = process.argv; const io = new NodeIO().registerExtensions(ALL_EXTENSIONS); const d = await io.read(a); let av = 0, ap = 0, err = 0;
for (const m of d.getRoot().listMeshes()) {
  const P = m.listPrimitives().filter(p => p.getIndices()); const T = P.reduce((s, p) => s + p.getIndices().getCount() / 3, 0); av += T; if (T <= +n) { ap += T; continue; }
  for (const p of P) {
    const I = new Uint32Array(p.getIndices().getArray()); const pos = p.getAttribute('POSITION'); const V = new Float32Array(pos.getCount() * 3); const N = p.getAttribute('NORMAL'); const U = p.getAttribute('TEXCOORD_0'); const at = new Float32Array(pos.getCount() * 5); const e = [];
    for (let i = 0; i < pos.getCount(); i++) { pos.getElement(i, e); V.set(e.slice(0, 3), i * 3); if (N) { N.getElement(i, e); at.set(e.slice(0, 3), i * 5); } if (U) { U.getElement(i, e); at.set(e.slice(0, 2), i * 5 + 3); } }
    const [R, er] = M.simplifyWithAttributes(I, V, 3, at, 5, [0.3, 0.3, 0.3, 0.5, 0.5], null, Math.floor(I.length / 3 * n / T) * 3, 0.004, []); err = Math.max(err, er);
    // on ne garde que les points encore utilisés
    const u = new Map(); const J = new Uint32Array(R.length); for (let i = 0; i < R.length; i++) { if (!u.has(R[i])) u.set(R[i], u.size); J[i] = u.get(R[i]); }
    for (const s of p.listSemantics()) { const A = p.getAttribute(s), z = A.getElementSize(), src = A.getArray(), t = new src.constructor(u.size * z); for (const [o, w] of u) for (let k = 0; k < z; k++) t[w * z + k] = src[o * z + k]; const B = d.createAccessor().setType(A.getType()).setNormalized(A.getNormalized()).setArray(t).setBuffer(A.getBuffer()); p.setAttribute(s, B); }
    p.setIndices(d.createAccessor().setType('SCALAR').setArray(u.size < 65535 ? new Uint16Array(J) : J).setBuffer(p.getIndices().getBuffer())); ap += J.length / 3;
  }
}
import { prune } from '@gltf-transform/functions'; await d.transform(prune({ keepAttributes: true, keepExtras: true, keepLeaves: true, keepSolidTextures: true }));
await io.write(b, d); console.log(a.split('/').pop(), av, '->', Math.round(ap), 'écart', err.toFixed(4));
