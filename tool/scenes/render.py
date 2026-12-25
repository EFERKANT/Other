"""Ev Kahvesi fotogerçekçi sahneleri (Blender Cycles; pip install bpy).

Birim: 1 = 10 cm. Bütün modeller, dokular ve ışık bu dosyada üretilir; dış
görsel yok (ortam ışığı Blender ile gelen CC0 "interior.exr").

  python render.py YÖNTEM ÇIKTI.png [--fill 0..1] [--pour] [--width 1080]
                   [--spp 96] [--region x0,y0,x1,y1] [--day]
                   [--wide 1.35]
"""
import argparse, bpy, bmesh, math, os, random
from mathutils import Vector
ap = argparse.ArgumentParser()
ap.add_argument("method"); ap.add_argument("out")
ap.add_argument("--fill", type=float, default=.6); ap.add_argument("--pour", action="store_true")
ap.add_argument("--width", type=int, default=1080); ap.add_argument("--spp", type=int, default=96)
ap.add_argument("--region"); ap.add_argument("--wide", type=float, default=1); ap.add_argument("--day", action="store_true")  # aydınlık sabah
A = ap.parse_args()
fill, W, SPP = A.fill, A.width, A.spp
H = W if A.method == "icon" else int(W*2.1)
W = round(W*A.wide)  # yükseklik ve bakış aynı, yanlar geniş
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
random.seed(4)

# --- yardımcılar
def mat(name):
    m = bpy.data.materials.new(name); m.use_nodes = True
    n = m.node_tree.nodes; l = m.node_tree.links
    return m, n, l, n["Principled BSDF"]
def add(o, m, smooth=True):
    sc.collection.objects.link(o); o.data.materials.append(m)
    if smooth:
        for p in o.data.polygons: p.use_smooth = True
    return o
def lathe(name, prof, m, seg=128, close=False, fn=None):
    """prof: (r, z) listesi; fn(r,z,a)->r yarıçap bozması"""
    vs, fs = [], []
    n = len(prof)
    for i in range(seg):
        a = 2*math.pi*i/seg
        for r, z in prof:
            rr = fn(r, z, a) if fn else r
            vs.append((rr*math.cos(a), rr*math.sin(a), z))
    for i in range(seg):
        j = (i+1) % seg
        for k in range(n if close else n-1):
            k2 = (k+1) % n
            fs.append((i*n+k, j*n+k, j*n+k2, i*n+k2))
    me = bpy.data.meshes.new(name); me.from_pydata(vs, [], fs); me.validate()
    o = bpy.data.objects.new(name, me); add(o, m)
    bm = o.modifiers.new("w", "WELD"); bm.merge_threshold = 1e-5
    return o
def smooth_prof(pts, k=8):
    """Catmull-Rom ile yumuşak profil"""
    P = [Vector(p) for p in pts]; P = [2*P[0]-P[1]] + P + [2*P[-1]-P[-2]]
    r = []
    for i in range(1, len(P)-2):
        for s in range(k):
            t = s/k; a, b, c, d = P[i-1:i+3]
            v = .5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)
            r.append((max(v.x, 0), v.y))
    r.append((max(P[-2].x, 0), P[-2].y)); return r
def tube(name, pts, rad, m, taper=None):
    cu = bpy.data.curves.new(name, "CURVE"); cu.dimensions = "3D"
    cu.bevel_depth = rad; cu.bevel_resolution = 8; cu.resolution_u = 24; cu.use_fill_caps = True
    s = cu.splines.new("BEZIER"); s.bezier_points.add(len(pts)-1)
    for i, (bp, p) in enumerate(zip(s.bezier_points, pts)):
        bp.co = p; bp.handle_left_type = bp.handle_right_type = "AUTO"
        if taper: bp.radius = taper[i]
    o = bpy.data.objects.new(name, cu); sc.collection.objects.link(o); cu.materials.append(m); return o

# --- malzemeler
def glass(name, tint=(1, 1, 1, 1), ior=1.5):
    m, n, l, b = mat(name)
    b.inputs["Base Color"].default_value = tint; b.inputs["Roughness"].default_value = 0
    b.inputs["IOR"].default_value = ior; b.inputs["Transmission Weight"].default_value = 1
    # Gölge ışınları camdan geçsin
    mix = n.new("ShaderNodeMixShader"); tr = n.new("ShaderNodeBsdfTransparent"); lp = n.new("ShaderNodeLightPath")
    tr.inputs[0].default_value = (.93, .94, .93, 1)
    l.new(lp.outputs["Is Shadow Ray"], mix.inputs[0]); l.new(b.outputs[0], mix.inputs[1]); l.new(tr.outputs[0], mix.inputs[2])
    l.new(mix.outputs[0], n["Material Output"].inputs["Surface"]); return m
GLASS = glass("glass")
COFFEE, n, l, b = mat("coffee")
b.inputs["Base Color"].default_value = (1, 1, 1, 1); b.inputs["Roughness"].default_value = 0
b.inputs["IOR"].default_value = 1.33; b.inputs["Transmission Weight"].default_value = 1
ab = n.new("ShaderNodeVolumeAbsorption"); ab.inputs["Color"].default_value = (.62, .17, .03, 1); ab.inputs["Density"].default_value = 7.5
l.new(ab.outputs[0], n["Material Output"].inputs["Volume"])

WATER = glass("water", ior=1.33)
CER, n, l, b = mat("ceramic")
b.inputs["Base Color"].default_value = (.80, .765, .70, 1); b.inputs["Roughness"].default_value = .22
b.inputs["Coat Weight"].default_value = .5; b.inputs["Coat Roughness"].default_value = .05
b.inputs["Subsurface Weight"].default_value = .08; b.inputs["Subsurface Radius"].default_value = (.05, .04, .03)
nz = n.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 5; bp = n.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = .04; bp.inputs["Distance"].default_value = .05
l.new(nz.outputs[0], bp.inputs["Height"]); l.new(bp.outputs[0], b.inputs["Normal"])

PAPER, n, l, b = mat("paper")
b.inputs["Base Color"].default_value = (.83, .74, .60, 1); b.inputs["Roughness"].default_value = .9
nz = n.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 45; nz.inputs["Detail"].default_value = 8
bp = n.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = .25; bp.inputs["Distance"].default_value = .01
l.new(nz.outputs[0], bp.inputs["Height"]); l.new(bp.outputs[0], b.inputs["Normal"])
tl = n.new("ShaderNodeBsdfTranslucent"); tl.inputs[0].default_value = (.85, .66, .42, 1)
mx = n.new("ShaderNodeMixShader"); mx.inputs[0].default_value = .35
l.new(b.outputs[0], mx.inputs[1]); l.new(tl.outputs[0], mx.inputs[2]); l.new(mx.outputs[0], n["Material Output"].inputs["Surface"])

BED, n, l, b = mat("bed")
b.inputs["Roughness"].default_value = .28
nz = n.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 26; nz.inputs["Detail"].default_value = 12
cr = n.new("ShaderNodeValToRGB"); cr.color_ramp.elements[0].color = (.018, .007, .003, 1); cr.color_ramp.elements[1].color = (.20, .095, .035, 1)
cr.color_ramp.elements[0].position = .42; cr.color_ramp.elements[1].position = .72
bp = n.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = .5; bp.inputs["Distance"].default_value = .03
l.new(nz.outputs[0], cr.inputs[0]); l.new(cr.outputs[0], b.inputs["Base Color"]); l.new(nz.outputs[0], bp.inputs["Height"]); l.new(bp.outputs[0], b.inputs["Normal"])

WOOD, n, l, b = mat("wood")
tc = n.new("ShaderNodeTexCoord"); mp = n.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (.35, 5, 5)
big = n.new("ShaderNodeTexNoise"); big.inputs["Scale"].default_value = 1.6; big.inputs["Detail"].default_value = 10; big.inputs["Distortion"].default_value = 1.2
mp2 = n.new("ShaderNodeMapping"); mp2.inputs["Scale"].default_value = (1.2, 60, 60)
fine = n.new("ShaderNodeTexNoise"); fine.inputs["Scale"].default_value = 2.5; fine.inputs["Detail"].default_value = 6
l.new(tc.outputs["Object"], mp.inputs[0]); l.new(mp.outputs[0], big.inputs["Vector"]); l.new(tc.outputs["Object"], mp2.inputs[0]); l.new(mp2.outputs[0], fine.inputs["Vector"])
m1 = n.new("ShaderNodeMath"); m1.operation = "MULTIPLY_ADD"; m1.inputs[1].default_value = .35; l.new(fine.outputs[0], m1.inputs[0]); l.new(big.outputs[0], m1.inputs[2])
cr = n.new("ShaderNodeValToRGB"); e = cr.color_ramp.elements
tones = [(.15, .105, .072, 1), (.27, .20, .143, 1), (.41, .325, .245, 1)] if A.day else [(.028, .013, .007, 1), (.085, .038, .017, 1), (.19, .093, .043, 1)]
e[0].position = .45; e[0].color = tones[0]; e[1].position = .88; e[1].color = tones[2]
x = e.new(.64); x.color = tones[1]
l.new(m1.outputs[0], cr.inputs[0]); l.new(cr.outputs[0], b.inputs["Base Color"])
rr = n.new("ShaderNodeMapRange"); rr.inputs[3].default_value = .28; rr.inputs[4].default_value = .5; l.new(fine.outputs[0], rr.inputs[0]); l.new(rr.outputs[0], b.inputs["Roughness"])
bp = n.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = .18; bp.inputs["Distance"].default_value = .01; l.new(m1.outputs[0], bp.inputs["Height"]); l.new(bp.outputs[0], b.inputs["Normal"])

STEEL, n, l, b = mat("steel")
b.inputs["Base Color"].default_value = (.05, .048, .046, 1); b.inputs["Metallic"].default_value = .6; b.inputs["Roughness"].default_value = .34
BEAN, n, l, b = mat("bean")
oi = n.new("ShaderNodeObjectInfo"); cr = n.new("ShaderNodeValToRGB"); cr.color_ramp.elements[0].color = (.035, .013, .005, 1); cr.color_ramp.elements[1].color = (.10, .042, .016, 1)
l.new(oi.outputs["Random"], cr.inputs[0]); l.new(cr.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .33; b.inputs["Coat Weight"].default_value = .25
WALL, n, l, b = mat("wall")
nz = n.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = .8; nz.inputs["Detail"].default_value = 8
cr = n.new("ShaderNodeValToRGB"); cr.color_ramp.elements[0].color, cr.color_ramp.elements[1].color = ((.36, .37, .38, 1), (.46, .465, .47, 1)) if A.day else ((.055, .05, .045, 1), (.12, .105, .09, 1))
l.new(nz.outputs[0], cr.inputs[0]); l.new(cr.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .85

# --- tezgâh ve duvar
def plane(name, loc, sx, sy, rot, m):
    me = bpy.data.meshes.new(name); me.from_pydata([(-sx,-sy,0),(sx,-sy,0),(sx,sy,0),(-sx,sy,0)], [], [(0,1,2,3)])
    o = bpy.data.objects.new(name, me); o.location = loc; o.rotation_euler = rot; return add(o, m, False)
plane("counter", (0, 1, 0), 12, 9, (0, 0, math.radians(4)), WOOD)
plane("wall", (0, 7.5, 4), 12, 6, (math.radians(90), 0, 0), WALL)

def bubbles(n, R, z, lo=.006, hi=.018, edge=True):
    for _ in range(n):
        a = random.random()*6.28; q = (R-random.random()**3*R*.5) if edge else R*random.random()**.5; s = random.uniform(lo, hi)
        q = min(q, R-s)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=s, location=(q*math.cos(a), q*math.sin(a), z+s*.1))
        o = bpy.context.object; o.data.materials.append(GLASS); [setattr(p, "use_smooth", True) for p in o.data.polygons]

def liquid(inner, lvl, m=None, n=26, cx=0, cy=0, at=0):
    """İç profile oturan sıvı; cam-sıvı arayüzü için yüzeye çok az taşar."""
    R = None
    for (r0, z0), (r1, z1) in zip(inner, inner[1:]):
        if z0 <= lvl <= z1 and z1 > z0: R = r0+(r1-r0)*(lvl-z0)/(z1-z0)
    pr = [(0, inner[0][1]-.002)] + [(r+.002 if r > 0 else 0, z) for r, z in inner[1:] if z < lvl]
    pr += [(R+.002, lvl+.012), (R-.012, lvl+.003), (R-.04, lvl), (0, lvl)]
    o = lathe("liquid", pr, m or COFFEE, 160)
    if n: bubbles(n, R-.02, lvl)
    return R

def dens(p, k=14): return [(p[i][0]+(p[i+1][0]-p[i][0])*s/k, p[i][1]+(p[i+1][1]-p[i][1])*s/k) for i in range(len(p)-1) for s in range(k)]+[p[-1]]

def kettle(loc, rz, s=1.25, tilt=0):
    k = lathe("kettle", smooth_prof([(0,.0),(.62,.0),(.70,.04),(.66,.35),(.50,.85),(.44,.95),(.40,.98),(.2,1.03),(.05,1.05),(.06,1.12),(.09,1.18),(.05,1.22),(0,1.22)], 8), STEEL)
    sp = tube("spout", [(-.60,0,.22),(-.92,0,.32),(-1.02,0,.70),(-1.12,0,1.05),(-1.36,0,1.12)], .06, STEEL, [1.5,1.2,.95,.8,.65])
    hd = tube("khandle", [(.42,0,.93),(.80,0,1.02),(1.0,0,.85),(.98,0,.45)], .055, STEEL, [.7,1,1,1])
    for o in (k, sp, hd): o.location = loc; o.rotation_euler = (0, tilt, rz); o.scale = (s,)*3


def pour_or_rest(ztip, bz):
    if A.pour:
        import mathutils
        tip = Vector((.16, .02, ztip)); s = 1.25; tilt = math.radians(-24); rz = math.radians(14)
        R = mathutils.Euler((0, tilt, rz)).to_matrix()
        kettle(tip - R @ Vector((-1.36*s, 0, 1.12*s)), rz, s, tilt)
        tube("stream", [tip+Vector((.02,0,-.03)), tip+Vector((-.05,-.02,-.16)), (tip.x-.10, tip.y-.03, bz+.3), (tip.x-.115, tip.y-.035, bz-.03)], .021, WATER, [1.2,1,.85,.95])
    else:
        kettle((2.05, 3.3, 0), math.radians(24))

def v60():
    # --- sürahi (range server)
    outer = smooth_prof([(0,.02),(.40,.02),(.52,.06),(.575,.2),(.56,.45),(.50,.72),(.435,.93),(.42,1.02),(.45,1.09)], 10)
    T = .022
    inner = [(max(r-T, 0), z+(.03 if z < .1 else 0)) for r, z in outer]
    inner[0] = (0, .055)
    lathe("server", outer + [(.44, 1.105)] + inner[::-1], GLASS, 160)
    hx = lambda x, z: (x*math.cos(-.5), x*math.sin(-.5), z)
    tube("handle", [hx(.46,.95), hx(.72,.98), hx(.86,.78), hx(.80,.48), hx(.60,.34), hx(.55,.33)], .036, GLASS, [1,1,1,1,1,.9])

    if fill > .01: liquid(inner, .075 + .62*fill)
    # --- V60: tabak + koni (spiral kaburgalı)
    Z = 1.10
    lathe("saucer", smooth_prof([(.10,Z+.03),(.36,Z+.005),(.60,Z+.012),(.635,Z+.035),(.60,Z+.055),(.36,Z+.05),(.14,Z+.07)], 8), CER)
    def rib(r, z, a):
        t = (z-Z)/.92
        return r - .018*max(0, math.cos(12*(a+1.1*t)))**6 * min(1, max(0, (.95-t)*8))
    co = [(.13,Z+.04),(.20,Z+.12),(.60,Z+.86),(.625,Z+.90),(.632,Z+.915)]
    ci = [(.60,Z+.92),(.572,Z+.88),(.545,Z+.83),(.15,Z+.10),(.09,Z+.04)]
    lathe("cone_out", dens(co, 6)+[(.62,Z+.925),(.60,Z+.92)], CER, 192)
    lathe("cone_in", dens(ci), CER, 384, fn=rib)
    tube("v60h", [(-.48,-.055,Z+.74),(-.78,-.09,Z+.76),(-.90,-.105,Z+.58),(-.80,-.09,Z+.36),(-.52,-.06,Z+.32),(-.17,-.02,Z+.31)], .052, CER, [1.1,1,1,1,1,1])

    # --- kâğıt filtre: kenarı dalgalı, dripperdan taşar
    def wav(r, z, a):
        t = max(0, (z-Z-.6)/.45); return r + t*(.012*math.sin(3*a+.6)+.006*math.sin(7*a))
    fp = dens([(.05,Z+.02),(.575,Z+.90),(.655,Z+1.05)], 24)
    f = lathe("filter", fp, PAPER, 256, fn=wav)
    for v in f.data.vertices:
        if v.co.z > Z+.95:
            a = math.atan2(v.co.y, v.co.x); v.co.z += (v.co.z-Z-.95)*(.35*math.sin(2*a+1)+.2*math.sin(5*a))
    sd = f.modifiers.new("s", "SOLIDIFY"); sd.thickness = .006
    # katlanmış dikiş
    # --- filtredeki kahve
    bz = Z+(.78 if A.pour else .74); br = .05+(.525)*(bz-Z-.02)/.88
    bedp = [(br-.004, bz+.02),(br*.9, bz-.01),(br*.6, bz-.02),(br*.3, bz+.0),(0, bz+.015)]
    lathe("bed", smooth_prof(bedp, 8), BED, 200)
    bubbles(170, br*.96, bz-.004, .006, .022)
    pour_or_rest(Z+1.45, bz)

# --- ek malzemeler
def metal(name, col, rough, aniso=0):
    m, n, l, b = mat(name); b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Metallic"].default_value = 1; b.inputs["Roughness"].default_value = rough
    nz = n.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 9; nz.inputs["Detail"].default_value = 6
    mr = n.new("ShaderNodeMapRange"); mr.inputs[3].default_value = rough*.75; mr.inputs[4].default_value = rough*1.35
    l.new(nz.outputs[0], mr.inputs[0]); l.new(mr.outputs[0], b.inputs["Roughness"]); return m
def solid(name, col, rough):
    m, n, l, b = mat(name); b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = rough; return m
COPPER = metal("copper", (.72, .31, .16), .2); BRASS = metal("brass", (.62, .40, .15), .25)
CHROME = metal("chrome", (.72, .70, .68), .12); ALU = metal("alu", (.62, .61, .60), .27)
BLACK = solid("black", (.012, .012, .013), .32); OAK = solid("oak", (.30, .135, .05), .42); LEATHER = solid("leather", (.12, .045, .018), .6)
SMOKE = glass("smoke", (.50, .50, .52, 1), 1.45); ICE = glass("ice", (.97, .99, 1, 1), 1.31)

def foam_mat(name, c0, c1, scale):
    m, n, l, b = mat(name); b.inputs["Roughness"].default_value = .38; b.inputs["Subsurface Weight"].default_value = .15; b.inputs["Subsurface Radius"].default_value = (.03, .015, .007)
    nz = n.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = scale; nz.inputs["Detail"].default_value = 10; nz.inputs["Distortion"].default_value = 1.4
    vo = n.new("ShaderNodeTexVoronoi"); vo.inputs["Scale"].default_value = scale*9
    cr = n.new("ShaderNodeValToRGB"); cr.color_ramp.elements[0].color = (*c0, 1); cr.color_ramp.elements[1].color = (*c1, 1); cr.color_ramp.elements[0].position = .35; cr.color_ramp.elements[1].position = .68
    bp = n.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = .25; bp.inputs["Distance"].default_value = .008
    l.new(nz.outputs[0], cr.inputs[0]); l.new(cr.outputs[0], b.inputs["Base Color"]); l.new(vo.outputs[0], bp.inputs["Height"]); l.new(bp.outputs[0], b.inputs["Normal"]); return m
CREMA = foam_mat("crema", (.20, .070, .018), (.50, .235, .075), 5)
TFOAM = foam_mat("tfoam", (.11, .045, .017), (.27, .13, .055), 7)

def group(fn, loc, rz=0, s=1):
    """fn ile üretilen parçaları birlikte taşır."""
    old = set(sc.objects); fn(); e = bpy.data.objects.new("g", None); sc.collection.objects.link(e)
    for o in set(sc.objects)-old-{e}:
        if o.parent is None: o.parent = e
    e.location = loc; e.rotation_euler = (0, 0, rz); e.scale = (s,)*3

def disc(R, z, m, dome=.0):
    lathe("disc", smooth_prof([(R, z+.008), (R*.93, z+dome), (R*.5, z+dome), (0, z+dome)], 6), m)

def shell(prof, t, m, seg=160):
    """Dış profilden et kalınlığı t olan kap; iç profili döndürür."""
    inn = [(max(r-t, 0), z+(t if i < 2 else 0)) for i, (r, z) in enumerate(prof)]
    base = prof[0][1]+t; inn = [(r, max(z, base)) for r, z in inn]
    lathe("shell", prof + [(prof[-1][0]-t*.5, prof[-1][1]+t*.45)] + inn[::-1], m, seg); return inn

def cup(R=.40, h=.62, m=None, top=None, saucer=True):
    m = m or CER
    p = smooth_prof([(0,.03),(R*.5,.03),(R*.62,.05),(R*.88,h*.35),(R,h*.75),(R*1.03,h)], 8)
    shell(p, .03, m); disc(R*.97, h*.86, top or CREMA)
    tube("ch", [(R*.93,0,h*.80),(R*1.42,0,h*.80),(R*1.45,0,h*.42),(R*.86,0,h*.30)], .032, m)
    if saucer: lathe("sc", smooth_prof([(0,.0),(R*.8,.0),(R*1.6,.05),(R*1.75,.085),(R*1.6,.075),(R*.8,.028),(0,.028)], 8), m)

def turkish():
    lift = .10*fill
    p = smooth_prof([(0,0),(.52,0),(.60,.05),(.60,.22),(.47,.58),(.40,.78),(.46,.96),(.53,1.06)], 10)
    def cez():
        shell(p, .022, COPPER)
        lathe("band", smooth_prof([(.405,.75),(.418,.78),(.405,.81)], 6), BRASS)
        z = .80+lift*1.6; R = .385+max(0, z-.78)*.30
        lathe("foam", smooth_prof([(R, z), (R*.9, z+.02+lift*.35), (R*.5, z+.035+lift*.8), (0, z+.04+lift*.9)], 8), TFOAM); bubbles(60, R*.95, z+.01+lift*.2, .008, .024)
        tube("sap", [(.42,0,.90),(.62,0,.98),(1.05,0,1.16),(1.62,0,1.34)], .042, BRASS, [1.5,1,.85,1.25])
    group(cez, (-.12, .1, 0), math.radians(-14), 1.12)
    group(lambda: cup(.27, .46, top=TFOAM), (-.62, -1.05, 0), math.radians(200))
    group(lambda: cup(.27, .46, top=TFOAM), (.62, -.92, 0), math.radians(-25))

def chemex():
    prof = smooth_prof([(0,.02),(.52,.02),(.66,.07),(.70,.24),(.52,.62),(.235,.98),(.225,1.08),(.38,1.38),(.62,1.86)], 10)
    inn = shell(prof, .022, GLASS)
    if fill > .01: liquid(inn, .06+.50*fill)
    lathe("collar", smooth_prof([(.30,.80),(.345,.83),(.27,1.0),(.262,1.08),(.345,1.27),(.31,1.31)], 8), OAK, 160)
    lathe("tie", smooth_prof([(.275,.99),(.295,1.01),(.295,1.06),(.275,1.08)], 6), LEATHER)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=.05, location=(.02,-.33,1.03)); o = bpy.context.object; o.data.materials.append(OAK); [setattr(q, "use_smooth", True) for q in o.data.polygons]
    tube("t1", [(.02,-.30,1.03),(.05,-.36,.88),(.10,-.42,.70)], .012, LEATHER); tube("t2", [(.02,-.30,1.03),(-.02,-.37,.86),(-.05,-.44,.72)], .012, LEATHER)
    fp = dens([(.05,.98),(.235,1.12),(.60,1.84),(.68,2.0)], 16)
    f = lathe("filter", fp, PAPER, 256, fn=lambda r, z, a: r+max(0, z-1.6)*(.03*math.sin(3*a)+.012*math.sin(8*a)))
    for v in f.data.vertices:
        if v.co.z > 1.86: v.co.z += (v.co.z-1.86)*.5*math.sin(2*math.atan2(v.co.y, v.co.x)+1)
    f.modifiers.new("s", "SOLIDIFY").thickness = .007
    bz = 1.70 if A.pour else 1.58; br = .235+(bz-1.12)*.365/.72*1.0
    lathe("bed", smooth_prof([(br-.004,bz+.02),(br*.9,bz-.01),(br*.5,bz-.015),(0,bz+.01)], 8), BED, 200); bubbles(170, br*.96, bz-.004, .006, .022)
    pour_or_rest(2.45, bz)

def espresso():
    lathe("tray", smooth_prof([(0,0),(1.0,0),(1.05,.03),(1.05,.075),(1.0,.09),(0,.09)], 8), CHROME)
    prof = smooth_prof([(0,.11),(.24,.11),(.30,.14),(.36,.40),(.385,.66),(.385,.80)], 10)
    inn = shell(prof, .03, GLASS)
    if fill > .01:
        lv = .16+.42*fill; R = liquid(inn, lv, n=0)
        t = .03+.05*fill; lathe("crema", [(R+.003,lv-.012),(R+.004+t*.08,lv+t),(R-.02,lv+t-.004),(0,lv+t-.004)], CREMA); bubbles(40, R*.96, lv+t-.004, .004, .012)
    tube("hh", [(.36,0,.66),(.58,0,.66),(.60,0,.36),(.33,0,.28)], .034, GLASS)
    # portafiltre
    zp = 1.55
    lathe("pf", smooth_prof([(0,zp-.10),(.10,zp-.10),(.30,zp),(.46,zp+.06),(.47,zp+.34),(.50,zp+.36),(.50,zp+.42),(.44,zp+.42),(.43,zp+.2),(0,zp+.2)], 8), CHROME)
    lathe("gh", smooth_prof([(.52,zp+.40),(.66,zp+.42),(.70,zp+.60),(.70,zp+2),(.70,zp+4)], 8), CHROME)
    tube("neck", [(.42,-.10,zp+.2),(.70,-.17,zp+.2),(.86,-.21,zp+.19)], .062, CHROME)
    tube("grip", [(.84,-.205,zp+.19),(1.1,-.27,zp+.18),(1.75,-.43,zp+.14)], .10, OAK, [.8,1.1,1.15])
    for s in (-1, 1): tube("sp", [(0,0,zp-.05),(s*.09,0,zp-.16),(s*.12,0,zp-.27)], .045, CHROME, [1.3,1,.85])
    if A.pour:
        top = .16+.42*fill+.05
        for s in (-1, 1): tube("st", [(s*.12,0,zp-.27),(s*.118,0,zp-.6),(s*.10,0,top)], .02, CREMA, [1.2,.75,.6])

def frenchPress():
    prof = smooth_prof([(0,.10),(.50,.10),(.55,.14),(.55,.5),(.55,1.55),(.57,1.62)], 10)
    inn = shell(prof, .022, GLASS)
    if fill > .01:
        lv = .16+1.05*fill; R = liquid(inn, lv, n=0); lathe("crust", smooth_prof([(R,lv),(R,lv+.05),(R*.8,lv+.055),(0,lv+.06)], 6), TFOAM); bubbles(50, R*.95, lv+.05)
    lathe("base", smooth_prof([(.60,0),(.62,.02),(.60,.10),(.565,.12)], 6), CHROME)
    for z in (.20, 1.40): lathe("ring", smooth_prof([(.558,z),(.578,z+.01),(.578,z+.07),(.558,z+.08)], 6), CHROME)
    for i in range(4):
        a = math.pi/4+i*math.pi/2; tube("rod", [(.58*math.cos(a),.58*math.sin(a),0),(.58*math.cos(a),.58*math.sin(a),.8),(.58*math.cos(a),.58*math.sin(a),1.45)], .022, CHROME)
    lathe("lid", smooth_prof([(.60,1.60),(.61,1.66),(.52,1.76),(.2,1.80),(.03,1.80)], 8), CHROME)
    tube("shaft", [(0,0,1.2),(0,0,1.8),(0,0,2.18)], .02, CHROME); lathe("knob", smooth_prof([(0,2.12),(.05,2.13),(.11,2.22),(.07,2.31),(0,2.33)], 8), BLACK)
    tube("fh", [(.57,-.12,1.43),(.92,-.19,1.42),(.98,-.20,1.05),(.93,-.19,.42),(.57,-.12,.28)], .062, BLACK)
    kettle((2.1, 3.3, 0), math.radians(24))

def aeropress():
    group(lambda: cup(.50, .85, saucer=False, top=CREMA), (0, 0, 0), math.radians(-25))
    lathe("flange", smooth_prof([(.40,.86),(.66,.87),(.68,.90),(.66,.93),(.40,.94)], 6), BLACK, 6*32, fn=lambda r, z, a: r*(1-.05*abs(math.sin(3*a))) if r > .5 else r)
    lathe("cap", smooth_prof([(0,.78),(.36,.78),(.40,.82),(.40,.98),(.37,1.0)], 6), BLACK, 180, fn=lambda r, z, a: r+(.008*math.sin(30*a) if r > .38 else 0))
    inn = shell(smooth_prof([(0,.98),(.33,.98),(.35,1.0),(.35,1.4),(.35,1.98),(.42,2.0),(.42,2.04)], 8), .025, SMOKE)
    if fill > .01: liquid(inn, 1.03+.62*fill, n=20)
    pz = 1.10+.62*fill+.05
    lathe("seal", smooth_prof([(0,pz-.02),(.28,pz),(.327,pz+.04),(.327,pz+.12),(.28,pz+.15),(0,pz+.15)], 6), BLACK)
    shell(smooth_prof([(0,pz+.15),(.27,pz+.15),(.285,pz+.18),(.285,pz+.9),(.285,2.52),(.40,2.55),(.40,2.59)], 8), .025, SMOKE)
    kettle((2.05, 3.3, 0), math.radians(24))

def box(sx, sy, sz, loc, m, bev=.05):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc); o = bpy.context.object; o.scale = (sx, sy, sz); bpy.ops.object.transform_apply(location=False, rotation=False)
    o.data.materials.append(m); b = o.modifiers.new("b", "BEVEL"); b.width = bev; b.segments = 5
    for q in o.data.polygons: q.use_smooth = True
    o.modifiers.new("n", "WEIGHTED_NORMAL"); return o

def dripMachine():
    box(1.75, 1.9, .16, (0,.25,.08), BLACK); box(1.75, .55, 2.35, (0,.95,1.17), BLACK, .08); box(1.75, 1.75, .62, (0,.30,2.1), BLACK, .10)
    lathe("plate", smooth_prof([(0,.16),(.62,.16),(.64,.18),(.60,.19),(0,.19)], 6), CHROME)
    lathe("bask", smooth_prof([(.12,1.42),(.30,1.45),(.52,1.62),(.56,1.80)], 6), CHROME)
    box(1.2, .02, .06, (0,-.585,2.1), CHROME, .008)
    def car():
        inn = shell(smooth_prof([(0,.02),(.46,.02),(.56,.07),(.585,.25),(.56,.55),(.42,.88),(.40,.96)], 10), .022, GLASS)
        if fill > .01: liquid(inn, .06+.58*fill)
        lathe("clid", smooth_prof([(.41,.92),(.43,.95),(.42,1.02),(.2,1.06),(0,1.06)], 6), BLACK)
        tube("chd", [(.42,0,.95),(.78,0,.97),(.88,0,.72),(.82,0,.36),(.60,0,.28)], .058, BLACK)
    group(car, (0,-.15,.19), math.radians(-30))

def mokaPot():
    def pot():
        def oct(prof, m):
            o = lathe("oct", prof, m, 8)
            for q in o.data.polygons: q.use_smooth = False
            b = o.modifiers.new("b", "BEVEL"); b.width = .018; b.segments = 3; b.limit_method = "ANGLE"; b.angle_limit = math.radians(25)
        oct([(0,0),(.60,0),(.62,.04),(.50,.72),(0,.72)], ALU); lathe("ringm", smooth_prof([(.46,.70),(.50,.72),(.50,.80),(.46,.82)], 6), ALU)
        oct([(0,.80),(.44,.80),(.62,1.62),(.60,1.64),(0,1.64)], ALU); oct([(0,1.645),(.625,1.645),(.60,1.72),(.12,1.86),(0,1.87)], ALU)
        lathe("kn", smooth_prof([(0,1.84),(.05,1.86),(.09,1.95),(.11,2.05),(.06,2.09),(0,2.09)], 8), BLACK)
        tube("mh", [(.52,0,1.50),(.90,0,1.58),(1.02,0,1.42),(.92,0,.86)], .075, BLACK, [.8,1,1.05,.8])
        tube("spm", [(-.50,0,1.36),(-.62,0,1.52),(-.74,0,1.62)], .09, ALU, [1.5,1,.55])
    group(pot, (.08,.15,0), math.radians(-20), 1.05)
    group(lambda: cup(.28, .46), (-.68, -1.0, 0), math.radians(200)); group(lambda: cup(.28, .46), (.70, -1.05, 0), math.radians(-30))

def ice(R, z, n):
    for i in range(n):
        a = 2.4*i; q = R*.52*(i % 3 > 0); o = box(.26, .26, .26, (q*math.cos(a), q*math.sin(a), z-.06+.05*random.random()), ICE, .04)
        o.rotation_euler = (random.random(), random.random(), random.random()*3)

def coldBrew():
    prof = smooth_prof([(0,.02),(.55,.02),(.64,.07),(.66,.3),(.66,1.25),(.60,1.42),(.46,1.55),(.45,1.72)], 10)
    inn = shell(prof, .03, GLASS)
    if fill > .01: liquid(inn, .08+1.10*fill, n=14)
    lathe("lidj", smooth_prof([(.48,1.62),(.50,1.64),(.50,1.80),(.47,1.83),(0,1.83)], 6), CHROME, 180)
    def tum():
        i2 = shell(smooth_prof([(0,.02),(.30,.02),(.335,.06),(.36,.5),(.385,.92)], 10), .024, GLASS); R = liquid(i2, .66, n=10); ice(R, .68, 4)
    group(tum, (.72,-1.0,0)); group(tum, (-.70,-.85,0), 1.2)

def icon():
    """Uygulama simgesi: tepeden, ince kremalı tek fincan."""
    m = foam_mat("icrema", (.045, .012, .004), (.42, .165, .04), 2.6)
    group(lambda: cup(.66, .62, top=m), (0, 0, 0), math.radians(-38), 1.0)
    bubbles(34, .60, .62*.86, .008, .026)

# --- sahne
globals()[A.method]()

# --- çekirdekler
def bean_mesh():
    import bmesh
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=40, v_segments=24, radius=1)
    for v in bm.verts:
        x, y, z = v.co
        y2 = y*.72; z2 = z*.52 if z > 0 else z*.30
        if z > 0: pass
        else: z2 += .20*math.exp(-((y2-.05*math.sin(3*x))/.085)**2)*max(0,1-x*x)**.5
        v.co = (x, y2, z2)
    me = bpy.data.meshes.new("bean"); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    me.materials.append(BEAN); return me
BM = bean_mesh()
spots = []
for i in range(400):
    if len(spots) > 30 or A.method in ("icon", "turkish", "mokaPot", "coldBrew"): break
    x = random.gauss(-.85, .33); y = random.gauss(-.95, .22)
    if math.hypot(x, y) < .85 or any(math.hypot(x-a, y-b) < .115 for a, b in spots): continue
    spots.append((x, y))
for x, y in spots:
    o = bpy.data.objects.new("b", BM); s = random.uniform(.052, .064); o.scale = (s, s, s)
    up = random.random() < .5
    o.location = (x, y, s*(.30 if not up else .50))
    o.rotation_euler = (math.pi if up else random.uniform(-.2,.2), random.uniform(-.15,.15), random.random()*6.28)
    if up: o.location.z = s*.52
    if A.day: o.visible_glossy = False   # camda leke gibi yansımasınlar
    sc.collection.objects.link(o)

# --- ışık
def area(loc, tgt, sx, sy, e, col):
    L = bpy.data.lights.new("a", "AREA"); L.shape = "RECTANGLE"; L.size = sx; L.size_y = sy; L.energy = e; L.color = col
    o = bpy.data.objects.new("a", L); o.location = loc; o.rotation_euler = (Vector(tgt)-Vector(loc)).to_track_quat("-Z", "Y").to_euler(); sc.collection.objects.link(o); return o
def window_sun(aim, d, e, col):
    """Pencereden giren güneş: çıta ve yaprak gölgeleriyle."""
    d = Vector(d).normalized(); q = d.to_track_quat("-Z", "Y"); L = bpy.data.lights.new("sun", "SUN"); L.energy = e; L.angle = math.radians(1.6); L.color = col
    o = bpy.data.objects.new("sun", L); o.rotation_euler = q.to_euler(); sc.collection.objects.link(o)
    def quad(x0, y0, x1, y1):
        me = bpy.data.meshes.new("g"); me.from_pydata([(x0,y0,0),(x1,y0,0),(x1,y1,0),(x0,y1,0)], [], [(0,1,2,3)]); return blocker(me)
    def blocker(me):
        g = bpy.data.objects.new("g", me); g.location = Vector(aim)-d*9; g.rotation_euler = q.to_euler(); add(g, STEEL, False)
        g.visible_camera = g.visible_glossy = g.visible_diffuse = g.visible_transmission = False; return g
    w, h, wall_ = 3.3, 3.1, .55                       # pencere eni, boyu, aradaki duvar
    for k in range(-3, 4):
        quad(k*(w+wall_)+w/2, -12, k*(w+wall_)+w/2+wall_, 12)
        for f in (-1/6, 1/6): quad(k*(w+wall_)+f*w-.045, -12, k*(w+wall_)+f*w+.045, 12)
    for k in range(-6, 7): quad(-14, k*h/2+.6-.045, 14, k*h/2+.6+.045)
    rnd = random.Random(7)
    for _ in range(46):                                # dal
        t = rnd.random(); cx, cy = -2.6+3.4*t+rnd.uniform(-.25, .25), 2.9-1.5*t+rnd.uniform(-.55, .55); a = rnd.uniform(-2.2, -.4); L_, W_ = rnd.uniform(.22, .42), rnd.uniform(.07, .12)
        pts = [(cx+math.cos(a)*L_*u-math.sin(a)*W_*v, cy+math.sin(a)*L_*u+math.cos(a)*W_*v, 0) for u, v in [(math.cos(i/12*6.283), math.sin(i/12*6.283)) for i in range(12)]]
        me = bpy.data.meshes.new("leaf"); me.from_pydata(pts, [], [tuple(range(12))]); blocker(me)
if A.day:
    window_sun((0, 0, 1), (.86, .50, -.50), 9.5, (1, .91, .80))
    area((-4.6, 1.0, 3.8), (0, 0, .9), 3, 3.4, 90, (.92, .96, 1))    # göğün yumuşak ışığı
    area((3.8, -2.6, 3.4), (0, 0, 1), 3.5, 3.5, 22, (1, .98, .95))
else:
    area((-4.2, 2.6, 3.6), (0, 0, .9), 2.2, 3.2, 520, (1, .80, .58))     # alçak güneşli pencere
    area((3.6, -2.2, 3.2), (0, 0, 1), 3, 3, 60, (.62, .78, 1))            # serin dolgu
    area((1.6, 3.6, 2.6), (0, 0, 1.2), .8, 2.4, 110, (1, .72, .45))       # kenar ışığı
    # arkada bulanık sıcak ampuller
    for x, z, s in [(-1.9,3.7,.09),(-.7,4.3,.07),(2.2,4.0,.08),(3.0,3.1,.06)]:
        m, n, l, b = mat("bulb"); em = n.new("ShaderNodeEmission"); em.inputs[0].default_value = (1,.52,.2,1); em.inputs[1].default_value = 45
        l.new(em.outputs[0], n["Material Output"].inputs["Surface"])
        bpy.ops.mesh.primitive_uv_sphere_add(radius=s, location=(x, 5.2, z)); bpy.context.object.data.materials.append(m)
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; n = w.node_tree.nodes; l = w.node_tree.links
env = n.new("ShaderNodeTexEnvironment"); env.image = bpy.data.images.load(os.path.join(bpy.utils.resource_path("LOCAL"), "datafiles/studiolights/world/interior.exr"))
l.new(env.outputs[0], n["Background"].inputs[0]); n["Background"].inputs[1].default_value = .30 if A.day else .22

# --- kamera
cam = bpy.data.cameras.new("c"); co_ = bpy.data.objects.new("c", cam); sc.collection.objects.link(co_); sc.camera = co_
co_.location = (.4, -8.4, 4.3); tgt = Vector((0, 0, .62))
co_.rotation_euler = (tgt-co_.location).to_track_quat("-Z", "Y").to_euler()
cam.lens = 61; cam.sensor_fit = "VERTICAL"; cam.sensor_height = 36
cam.dof.use_dof = True; cam.dof.focus_distance = (Vector((0,-.4,1.2))-co_.location).length; cam.dof.aperture_fstop = .42

if A.method == "icon":
    co_.location = (0, -1.5, 7.2); co_.rotation_euler = (Vector((.06, .02, .3))-co_.location).to_track_quat("-Z", "Y").to_euler()
    cam.lens = 98; cam.dof.use_dof = False

r = sc.render; r.engine = "CYCLES"; c = sc.cycles
c.samples = SPP; c.use_denoising = True; c.denoiser = "OPENIMAGEDENOISE"; c.use_adaptive_sampling = True; c.adaptive_threshold = .02
c.max_bounces = 16; c.transmission_bounces = 14; c.transparent_max_bounces = 16; c.caustics_reflective = False; c.caustics_refractive = True; c.sample_clamp_indirect = 6; c.blur_glossy = .5
r.resolution_x = W; r.resolution_y = H; r.film_transparent = False
sc.view_settings.view_transform = "AgX"; sc.view_settings.look = "AgX - Medium High Contrast"; sc.view_settings.exposure = .1 if A.method == "icon" else .12 if A.day else .25
r.image_settings.file_format = "PNG"; r.filepath = A.out
if A.region:
    x0, y0, x1, y1 = map(float, A.region.split(","))
    r.use_border = r.use_crop_to_border = True
    r.border_min_x, r.border_max_x, r.border_min_y, r.border_max_y = x0, x1, 1-y1, 1-y0
bpy.ops.render.render(write_still=True)
