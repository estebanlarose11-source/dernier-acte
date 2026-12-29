// la découpe des portières (portes.gd) : ouvre > 0 : portes ouvertes (1 gauche, 2 droite), la caisse ne les dessine plus ; ouvre < 0 : on ne dessine que cette porte
uniform vec4 po_a = vec4(0.0);   // avant, arrière, bas, haut
uniform vec4 po_b = vec4(0.0);   // bas des vitres, recul avant, recul arrière, largeur
instance uniform float ouvre = 0.0;
bool en_porte(vec3 p) { float e = max(0.0, p.y - po_b.x); float ar = 0.0; vec2 c = vec2(p.z - po_a.y - 0.10, p.y - po_a.z - 0.10); if (c.x < 0.0 && c.y < 0.0 && dot(c, c) > 0.01) return false; return p.z < po_a.x - e * po_b.y && p.z > po_a.y - e * po_b.z && p.y > po_a.z && p.y < po_a.w && abs(p.x) > po_b.w; }
bool jeter(vec3 p) { if (ouvre == 0.0) return false; int k = p.x > 0.0 ? 1 : 2; bool d = en_porte(p); if (ouvre > 0.0) return d && (int(ouvre + 0.5) & k) != 0; return !(d && int(0.5 - ouvre) == k); }
