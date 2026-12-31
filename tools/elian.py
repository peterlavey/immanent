"""Elian Vey. Generar desde la raíz con python3 tools/elian.py (NumPy y Pillow).

Los planos de luz son parte del dibujo de la malla. El GLB incluye la paleta,
las tramas y la pose de reposo, incluso fuera del puente de Godot.
"""
import json
from io import BytesIO
from math import cos, sin, pi
from pathlib import Path
from struct import pack

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "game/human/elian.glb"
# Columnas de marfil, sombras de la piel, acero, cobre y violeta.
PALETTE = {
    'K': '030306', 'k': '0b0b10', 'n': '17171d', 'u': '232329',
    'd': '303035', 'f': '414147', 'g': '545359', 'm': '706e70',
    's': '979291', 'w': 'bfb7ae', 'i': 'e6dccc', 'W': 'fff4e1',
    '0': '292629', '1': '484344', '2': '605858', '3': '786e69',
    '4': '90837c', '5': 'aa998d', '6': 'c6b3a2', '7': 'd7c5b4',
    '8': 'ede0ce', 'a': 'b0693d', 'b': 'e98e46', 'c': 'ffc671',
    'v': '986aaf', 'V': 'c692e8', 'r': '9db2c4', 'R': 'd2e7ef',
    'H': 'ece9e4', 'I': 'd4ccc4', 'J': 'aba098', 'L': '7e7674',
}
# UV2.x distingue los mechones, los iris y el metal en el puente.
CLOTH, HAIR, EYE, METAL = range(4)
parts = {}
pivots = {}
tiles = {}


def part(name, pivot):
    global polygons
    polygons = parts[name] = []
    pivots[name] = np.array(pivot, float)


def poly(col, *points, kind=CLOTH, weight=None):
    """Coordenadas de taller en mm. X a la derecha de la lámina, Z hacia el lector."""
    p = np.asarray(points, float)
    if weight is None:
        weight = [0.] * len(p)
    polygons.append((p, tiles.setdefault(col, len(tiles)), kind, weight))


def strip(left, right, colors, **options):
    for j in range(len(left)-1):
        poly(colors[j] if not isinstance(colors, str) else colors,
             left[j], left[j+1], right[j+1], right[j], **options)


def atlas():
    from PIL import Image
    # Cada baldosa se usa en el interior de una cara. Los trazos siguen la
    # superficie al girar. La segunda mitad de la clave selecciona una trama.
    tile = 256
    side = 1 << (len(tiles)-1).bit_length()
    cols = min(side, 8)
    rows = side//cols
    image = np.zeros((rows*tile, cols*tile, 3), np.uint8)
    y, x = np.mgrid[:tile, :tile]
    for key, index in tiles.items():
        rgb = np.array(list(bytes.fromhex(PALETTE[key[0]])), float)
        grain = ((x+y)%13==0)*.024 + ((x-y)%17==0)*.019
        factor = 1. - grain
        if key.endswith('/'):
            factor *= np.where((x+y)%17 < 7, .08, 1.)
        if key.endswith('#'):
            factor *= np.where((x//5+y//5)%2, .36, 1.)
        if key.endswith('+'):
            factor *= np.where((x+y)%8 < 2, .68, 1.)
        xi, yi = index%cols*tile, index//cols*tile
        image[yi:yi+tile, xi:xi+tile] = np.round(factor[..., None]*rgb)
    buf = BytesIO()
    Image.fromarray(image).save(buf, format="PNG")
    return np.array([cols, rows]), buf.getvalue()


def planes(name, size):
    """Compartir los planos y las coordenadas de la trama con el taller de Blender."""
    for p, tile, kind, weights in parts[name]:
        n = np.cross(p[1]-p[0], p[-1]-p[0])
        if np.linalg.norm(n) < 1e-7:
            continue
        n /= np.linalg.norm(n)
        xy = np.delete(p, abs(n).argmax(), axis=1)
        uv = xy - (xy.max(0)+xy.min(0))*.5
        uv *= np.array([1., -1.]) / max(122., np.ptp(xy, axis=0).max()*1.1)
        uv = (uv + .5 + [tile%size[0], tile//size[0]]) / size
        yield (p-pivots[name])*.001, n, uv, kind, weights


def export():
    # La pose de reposo está montada sin depender del controlador de Godot.
    size, texture = atlas()
    gltf = dict(asset={'version':'2.0', 'generator':'Inmanent / Elian Vey'},
                scene=0, scenes=[dict(nodes=list(range(len(parts))))],
                extensionsUsed=['KHR_materials_unlit'], meshes=[], nodes=[],
                accessors=[], bufferViews=[], materials=[dict(
                    name='Marfil y acero', doubleSided=True,
                    extensions={'KHR_materials_unlit':{}},
                    pbrMetallicRoughness=dict(baseColorTexture={'index':0}, metallicFactor=0.))],
                samplers=[dict(magFilter=9728, minFilter=9986)],
                textures=[dict(sampler=0, source=0)])
    buf = bytearray()
    def view(data):
        buf.extend(b'\0'*(-len(buf)%4))
        gltf['bufferViews'].append(dict(buffer=0, byteOffset=len(buf), byteLength=len(data)))
        buf.extend(data)
        return len(gltf['bufferViews'])-1

    def write(a, kind):
        gltf['accessors'].append(dict(bufferView=view(a.tobytes()), type=kind,
            componentType=5125 if kind=='SCALAR' else 5126, count=len(a),
            min=a.min(0).tolist(), max=a.max(0).tolist()))
        return len(gltf['accessors'])-1

    gltf['images'] = [dict(bufferView=view(texture), mimeType='image/png', name='Tramas')]
    # En el puente, Elian mira hacia -Z.
    axes = np.array([-1., 1., -1.])
    for name in parts:
        verts, indices = [], []
        for p, n, uv, kind, weights in planes(name, size):
            data = np.column_stack((p*axes,
                np.broadcast_to(n*axes, p.shape), uv, np.full(len(p), kind), weights))
            start = len(verts)
            verts.extend(data)
            for j in range(1, len(p)-1):
                indices.append((start, start+j, start+j+1))
        v = np.array(verts, '<f4')
        attrs = {k:write(d, 'VEC'+str(d.shape[1])) for k,d in zip(
            ['POSITION','NORMAL','TEXCOORD_0','TEXCOORD_1'], np.split(v, [3,6,8],1))}
        idx = write(np.array(indices, '<u4').reshape(-1,1), 'SCALAR')
        gltf['nodes'].append(dict(mesh=len(gltf['meshes']), name=name,
                                  translation=(pivots[name]*axes*.001).tolist()))
        gltf['meshes'].append(dict(name=name, primitives=[dict(attributes=attrs,indices=idx,material=0)]))
    gltf['buffers'] = [dict(byteLength=len(buf))]
    header = json.dumps(gltf, separators=(',', ':')).encode()
    header += b' '*(-len(header)%4)
    OUT.write_bytes(pack('<4sIII4s', b'glTF', 2, 28+len(header)+len(buf), len(header), b'JSON')
                    +header+pack('<I4s', len(buf), b'BIN\0')+buf)
    print(OUT, sum(len(p) for p in parts.values()), 'planos', len(tiles), 'muestras')


# La cabeza se construye en la escala de la lámina 02. Las tres coordenadas
# son la abscisa respecto al centro, la fila del frontal y el avance del perfil.
EYES = np.array((0.,1682.,24.))


def head_point(p):
    return EYES + np.array([p[0], 320.-p[1], p[2]])*.4


def facet(col, *points, kind=CLOTH):
    poly(col, *map(head_point, points), kind=kind)


def face():
    for side in (-1, 1):
        def draw(colors, *pts, kind=CLOTH):
            col = colors if isinstance(colors, str) else colors[int(side>0)]
            facet(col, *((side*x,y,z) for x,y,z in pts), kind=kind)

        # Frente, sienes y borde de las órbitas. Cada arista se comparte
        # explícitamente con el plano vecino de la nariz o el pómulo.
        a,b,c,d = (0,112,135),(114,115,133),(177,146,91),(197,232,42)
        e,f,g,h = (0,257,226),(18,257,225),(122,258,206),(170,269,169)
        j,k,l = (188,296,132),(190,323,111),(184,337,123)
        draw(('6','5'), a,b,f,e)
        draw(('6','4'), b,g,f)
        draw(('5','3'), b,c,h,g)
        draw(('4','2'), c,d,j,h)
        draw(('3','1'), d,k,j)
        # Huecos profundos, ceja horizontal, párpados y ranura de luz violeta.
        p,q,r = (18,282,221),(21,320,195),(35,328,193)
        t,u,v = (99,352,191),(166,330,146),(98,338,192)
        lid = [(36,310,189),(66,289,190),(104,277,187),(144,285,165),(173,311,149)]
        bottom = [(36,310,189),(66,307,203),(104,306,206),(144,310,164),(173,319,144)]
        draw('K', f,g,lid[2],lid[1],lid[0],p)
        draw('K', g,h,lid[3],lid[2])
        draw(('k','K'), h,j,lid[4],lid[3])
        draw(('1','k'), j,k,bottom[-1],lid[-1])
        draw('K', p,lid[0],r,q)
        for m, tone in enumerate([('1','k'), ('3','1'), ('2','0'), ('1','k')]):
            if m == 0:
                draw(tone, lid[0],lid[1],bottom[1])
            else:
                draw(tone, lid[m],lid[m+1],bottom[m+1],bottom[m])
        rim = [r,(65,334,191),v,(142,334,156),u]
        for m in range(4):
            draw('K', bottom[m],bottom[m+1],rim[m+1],rim[m])
        draw('K', bottom[-1],k,u)
        draw(('1','k'), r,rim[1],v,t)
        draw(('2','0'), v,rim[3],u,t)
        draw(('2','0'), u,k,l,t)
        draw('v', (83,318,204),(102,318,204),(102,322,203),(83,322,203),kind=EYE)
        draw('v', (102,318,204),(126,318,182),(126,322,180),(102,322,203),kind=EYE)

        # Pómulo, plano lateral de la cara y mandíbula casi vertical.
        m,n,o = (100,418,202),(144,449,158),(190,389,84)
        jaw,angle,chin = (188,557,54),(141,596,145),(97,626,224)
        mouth, cheek = (79,515,222),(98,532,210)
        bridge, wing, lip = (17,408,330),(47,409,242),(17,441,270)
        draw(('5','k'), q,r,t,m,wing)
        draw(('6','2'), t,l,n,m)
        draw(('5','K'), l,o,n)
        draw(('4','K'), n,o,jaw,angle)
        draw(('5','K'), m,n,cheek)
        draw(('5','1/'), n,angle,cheek)
        draw(('6','0'), wing,m,cheek,mouth,lip)
        if side<0:
            copper(q,r,t,m,wing)
            copper(t,l,n,m)
            copper(l,o,n)
            copper(m,n,cheek)
            copper(wing,m,cheek,mouth,lip)
        draw(('4','2'), cheek,angle,chin)
        draw(('3','1'), angle,jaw,(169,558,35))
        draw(('3','1'), d,(206,295,-22),o,k)
        draw(('4','2'), k,o,l)
        draw(('3','1'), o,(206,295,-22),(194,469,-65),jaw)
        # Caballete recto y proyectado, punta roma, alas y fosas nasales.
        draw(('6','4'), e,f,p,(0,282,222))
        draw(('7','6'), (0,282,222),p,(17,388,330), (0,388,331))
        draw(('6','5'), (0,388,331),(17,388,330),bridge,(0,408,330))
        draw(('4','2'), p,q,wing,(26,384,308),(17,388,330))
        draw(('5','0'), (26,384,308),wing,(45,428,243),bridge)
        draw(('6','2'), (17,388,330),(26,384,308),bridge)
        draw(('2','K'), (0,408,330),bridge,lip,(0,451,269))
        draw('K',bridge,(45,428,243),(40,441,239),lip)
        draw(('4','k'),lip,(40,441,239),wing)
        draw(('3','0'),wing,(45,428,243),(40,441,239))
        # Boca cerrada y mentón biselado.
        mid, tip, corner = (0,475,276),(25,473,274),(34,505,261)
        low, fold = (0,527,274),(0,553,259)
        draw(('3','0'), (0,451,269),lip,tip,mid)
        draw(('6','K'), lip,mouth,tip)
        draw('K',mid,tip,mouth,corner,(0,505,262))
        draw(('7','3'), (0,505,262),corner,(41,527,258),low)
        draw(('6','2'), corner,mouth,(75,531,221),(41,527,258))
        draw('K', low,(41,527,258),(55,553,245),fold)
        draw(('4','K'), (41,527,258),(75,531,221),(55,553,245))
        draw(('4','K'), mouth,cheek,chin,(55,553,245),(75,531,221))
        draw(('6','3'), fold,(55,553,245),(67,612,258),(0,612,278))
        draw(('5','2'), (55,553,245),chin,(67,612,258))
        draw(('5','2'), (0,612,278),(67,612,258),chin,(0,628,265))
        draw('K', (0,628,265),chin,angle,(0,580,82))
        draw('K', (0,580,82),angle,(135,567,-25),(0,554,-98))
        draw('K', angle,(169,558,35),(194,469,-65),(135,567,-25))
        draw('K',jaw,(194,469,-65),(169,558,35))
        # Cráneo bajo el cabello y detrás de las orejas.
        back = (168,284,-123)
        draw(('2','1'),d,back,(206,295,-22))
        draw(('3','2'),(206,295,-22),back,(194,469,-65))
        draw(('2','1'),back,(0,312,-196),(0,492,-146),(194,469,-65))
        draw('K',(194,469,-65),(0,492,-146),(0,554,-98),(135,567,-25))
        draw('K',a,b,c,d,back,(0,312,-196))
        ear(side)


def copper(*contour):
    # Recortar cada tira dentro de los triángulos de la mejilla derecha.
    # Así el cobre sigue el pómulo incluso en las vistas desde la nuca.
    def clip(loop, axis, limit, sign):
        clipped = []
        for i, p in enumerate(loop):
            prev = loop[i-1]
            inside = sign*(p[axis]-limit)>=0.
            if (prev[axis]-limit)*(p[axis]-limit)<0.:
                t = (limit-prev[axis])/(p[axis]-prev[axis])
                clipped.append(prev+t*(p-prev))
            if inside:
                clipped.append(p)
        return clipped

    for i in range(1,len(contour)-1):
        tri = np.array([contour[0],contour[i],contour[i+1]],float)
        for y in [381,399,417]:
            for a,b,col in [(0,1,'a'),(1,2.5,'c'),(2.5,5,'b'),(5,7,'a'),(7,11,'K')]:
                loop = clip(clip(tri,0,96,1),0,159,-1)
                loop = clip(clip(loop,1,y+a,1),1,y+b,-1)
                if len(loop)>=3:
                    facet(col,*[(-x,h,z+1.2) for x,h,z in loop],kind=METAL)


def ear(side):
    # Hélix en relieve, concha en sombra y trago adelantado.
    def p(z, y, depth=0):
        return (side*(211-z*.38+depth), y, z)
    outline = [(8,359),(-9,318),(-44,298),(-89,302),(-118,325),
               (-123,366),(-112,399),(-87,432),(-36,461),(-3,462),(16,441),(15,400)]
    rings = []
    for scale,h in [(1,-60),(1,0),(.76,8),(.59,-3),(.42,-2)]:
        rings.append([p(-53+(z+53)*scale,379+(y-379)*scale,h) for z,y in outline])
    for i in range(len(outline)):
        for j, pair in enumerate([('K','k'),('5','3'),('K','K'),('3','2')]):
            tone = pair[int(side>0)] if j!=3 or 3<=i<=7 else 'K'
            facet(tone,rings[j][i-1],rings[j][i],rings[j+1][i],rings[j+1][i-1])
        facet('K',rings[-1][i-1],rings[-1][i],p(-45,380,-11))
        facet('1',rings[0][i-1],rings[0][i],p(-53,379,-70))
    facet('4',p(16,357),p(-7,363,7),p(-17,382,10),p(5,403,8),p(18,394))


def unit(v):
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-8)


def lock(control, width, outward, tone=0):
    """Mechón macizo, curvado de raíz a punta, con cresta clara y envés negro."""
    t = np.linspace(0.,1.,13)[:,None]
    a,b,c,d = np.array(control, float)
    path = a*(1-t)**3 + 3*b*(1-t)**2*t + 3*c*t*t*(1-t) + d*t**3
    tangent = unit(np.gradient(path,axis=0))
    axis = unit(np.cross(tangent, outward))
    normal = np.cross(axis,tangent)
    radius = width*(.012+(.30+.70*np.sin(t*2.84+.30)**.68)*(1-t**2.45))
    # La arista de tinta perfila las escamas incluso a contraluz.
    section = [(-1.,0),(-.82,.30),(-.58,.52),(-.21,.64),(.16,.61),(.67,.45),
               (.83,.24),(1.,0),(.51,-.62),(-.42,-.62),(-1.,0)]
    tones = ['KLJIHIJLKK','K1LJIJL1KK','K01LJL10KK','Kk01L10kKK']
    rails = [path + radius*(u*axis+v*normal) for u,v in section]
    for j in range(len(section)-1):
        for i in range(len(t)-1):
            row = min(3,tone+int(i==0 and tone<2))
            pts = (rails[j][i],rails[j][i+1],rails[j+1][i+1],rails[j+1][i])
            w = t[i,0]**3
            end = t[i+1,0]**3
            poly(tones[row][j],*map(head_point,pts), kind=HAIR,weight=[w,end,end,w])


def hair():
    # Casquete continuo, con entradas y una línea de implantación más baja en la nuca.
    def scalp(t,angle):
        f = cos(angle)
        v = t*(1.53-.48*f+.96*max(0,-f)**1.4)
        return (220*sin(angle)*sin(v),278-243*cos(v),-19+249*f*sin(v))
    for i in range(32):
        a,b = i*pi/16,(i+1)*pi/16
        for j in range(1,10):
            v,w = j/10,(j+1)/10
            facet('k' if j%2 else 'n',scalp(v,a),scalp(w,a),scalp(w,b),scalp(v,b))
        facet('k',scalp(.1,a),scalp(.1,b),scalp(0,a))

    # Ondas desde la coronilla. El perfil de cada lado y la línea en V de
    # la nuca se modelan por separado para evitar una esfera de púas radiales.
    for s in [-1,1]:
        def sweep(points, width, normal, tone=0):
            lock([(s*x,y,z) for x,y,z in points],width,(s*normal[0],*normal[1:]),tone)
        for i in range(5):
            x = i*40
            sweep([(x*.68,120+i*11,125-i*19),(x,6,75-i*19),
                   (x+43,65,-120),(x+53,48+i*33,-210-i*7)],
                  43-i*2,(.17*i,-1,-.15),i//4)
        for i in range(4):
            sweep([(125+i*11,110+29*i,20),(199+i*10,90+57*i,-69),
                   (230-i*2,128+55*i,-203),(151+i*21,191+55*i,-268+i*12)],
                  42-i*2,(.9,-.33,-.6),1)
        # Laterales sobre las orejas, con puntas barridas hacia atrás.
        for i in range(5):
            sweep([(106+23*i,108+23*i,141-8*i),
                   (197+15*i,18+54*i,82),(207+5*i,188+52*i,-136),
                   (252+13*sin(i),109+58*i,-227+7*i)],
                  44-3*i,(1,-.85+.22*i,.12),i//2)
        sweep([(119,117,163),(181,107,161),(205,161,84),(196,267,95)],
              24,(1,-.1,1),1)
        sweep([(174,205,100),(225,262,91),(205,314,66),(209,376,31)],
              29,(1,0,.65),2)
        sweep([(184,208,80),(202,247,56),(253,292,42),(258,322,-31)],
              20,(1,0,.4),1)
        sweep([(196,203,83),(224,232,65),(233,274,62),(229,324,26)],
              20,(1,0,.9),1)
        # Nuca. La V central se hace progresivamente más corta hacia las orejas.
        for i in range(5):
            x = 42*i
            sweep([(x+9,263,-212+13*i),(x+101,357,-260+13*i),
                   (x+5,484-i*8,-231+i*12),(x+12,549-i*16,-185+i*9)],
                  44-i*2,(.2*i,.15,-1),2)
        for i in range(4):
            sweep([(22+34*i,140+33*i,-196+i*8),
                   (148+33*i,195+32*i,-313+i*22),(63+44*i,352,-304+i*24),
                   (5+59*i,472-i*12,-219+i*21)],
                  51-i*4,(.28*i,0,-1),1+i//3)
        for i in range(4):
            sweep([(9,69+23*i,-108-30*i),(104+22*i,36+47*i,-236),
                   (192+23*i,146+46*i,-237+i*12),(216+10*i,214+45*i,-203+i*12)],
                  39-i,(.7,-.35,-1),i//2)
        for i in range(3):
            sweep([(49,79+i*46,-162-i*27),(121+47*i,81+i*51,-262+i*7),
                   (56+65*i,238+i*12,-304+i*25),(8+66*i,331+21*i,-261+i*6)],
                  45,(.14*i,-.3,-1),i//2)
        for i in range(3):
            sweep([(136,160+i*42,-102),(229,174+i*43,-149),
                   (235,242+i*49,-137),(233,297+i*71,-153)],
                  38,(1,-.1,-.4),1+i//2)

    # Remolino asimétrico y tres mechones que se recortan sobre la frente.
    lock([(-39,135,143),(-74,44,126),(-131,118,116),(-242,107,74)],30,(-.21,-1,.35))
    lock([(52,106,133),(13,35,149),(-49,111,57),(-157,45,17)],23,(0,-1,.35))
    lock([(38,96,-133),(-3,12,-235),(-77,78,-302),(-8,254,-273)],49,(0,-.46,-1))
    lock([(-11,219,-214),(-44,313,-310),(4,365,-204),(1,540,-169)],36,(0,0,-1),2)
    lock([(66,92,155),(8,29,134),(-25,92,-44),(-123,14,-161)],39,(0,-1,0))
    lock([(57,105,151),(24,13,66),(81,80,-87),(24,22,-183)],29,(0,-1,0))
    lock([(86,118,151),(46,59,161),(-88,74,193),(-156,113,71)],52,(0,-1,.7))
    lock([(88,144,157),(59,25,181),(24,90,232),(-94,124,169)],40,(0,-.7,.8),1)
    lock([(104,131,100),(156,78,115),(158,166,162),(184,222,98)],39,(.6,-.1,1),2)
    lock([(-48,143,147),(-206,86,179),(-159,197,65),(-265,229,-60)],30,(-.6,-.35,1),1)
    lock([(80,110,179),(103,78,202),(197,149,212),(169,233,129)],27,(1,-.3,1),1)
    lock([(50,114,157),(-73,25,232),(-184,126,207),(-148,228,167)],34,(-.25,-.2,1))
    lock([(82,123,158),(43,18,231),(-91,102,256),(-39,234,203)],36,(-.50,-.5,1))
    lock([(92,123,163),(135,62,216),(43,161,232),(25,222,204)],21,(.35,-.52,1))
    lock([(95,124,144),(185,76,182),(181,184,149),(238,201,61)],24,(.6,-.5,1))
    lock([(42,134,-201),(-37,181,-309),(35,219,-280),(-3,383,-249)],54,(0,0,-1),1)


# En el traje se trabaja en las unidades de la lámina 05, a partir de la suela.
def suit_point(p):
    return np.array([p[0],1049-p[1],p[2]])*1.78


def panel(col, *pts, kind=CLOTH):
    poly(col,*map(suit_point,pts),kind=kind)


def stud(x,y,z,r,side=1):
    for rad,depth,col in [(r,0,'K'),(.51*r,.35,'g'),(.24*r,.45,'w')]:
        panel(col,*[(x+rad*cos(a*pi/4),y+rad*sin(a*pi/4),z+side*depth)
                    for a in range(8)],kind=METAL)


def clasp(y,z,side,half=11):
    for w,h,col,d in [(half+3,half+2,'K',0),(half,half,'m',.7),
                      (half-1,half-1,'s',1.),(half-2,half-2,'m',1.3)]:
        panel(col,(-w,y-h,z+side*d),(w,y-h,z+side*d),(w,y+h,z+side*d),(-w,y+h,z+side*d),kind=METAL)
    panel('i',(-half,y-half,z+side*1.6),(half,y-half,z+side*1.6),
          (half,y-half+1.5,z+side*1.6),(-half,y-half+1.5,z+side*1.6),kind=METAL)
    stud(0,y,z+side*2,half*.41,side)


def shade(code, a):
    """Ribete de marfil a la izquierda y reflejo frío al costado contrario."""
    x = sin(a)
    if callable(code):
        return code(a)
    if code == 'pliegue':
        return 'u' if x<-.986 else 'n' if x>.991 else 'K'
    if code in ('paño','trama','sombra'):
        if x<-.972: return 'm' if code!='sombra' else 'g'
        if x<-.90: return 'm' if code!='sombra' else 'g'
        if code=='trama' and -.9<x<-.32: return 'g/'
        if x>.983: return 'g'
        if x>.87: return 'u'
        if x>.40 or code=='sombra': return 'd'
        return 'f'
    if code=='aluminio':
        return 'W' if x<-.75 else 'i' if x<-.35 else 'w' if x<.58 else 's' if x<.94 else 'R'
    if code=='acero':
        return 'w' if x<-.91 else 'm/' if x<-.57 else 'g' if x<.55 else 'f'
    return code


def ring(x,y,rx,rz,offset=0,bend=0,tilt=0,shift=0,turn=0,power=1,n=32):
    # El arco desplaza los bordes de los pliegues sin redondear su sombreado.
    def sp(t):
        return np.sign(t)*abs(t)**power
    row=[]
    for i in range(n+1):
        a=2*pi*i/n
        u,v=sp(sin(a)),sp(cos(a))
        yy=y+bend*(1-abs(v)**2.1)+tilt*u+shift*v
        row.append((x+rx*u*cos(turn)+rz*v*sin(turn),yy,offset+rz*v*cos(turn)-rx*u*sin(turn)))
    return np.array(row)


def connect(rows, colors, kind=CLOTH):
    for top,bottom,code in zip(rows, rows[1:],colors):
        n = len(top)-1
        for i in range(n):
            tone = shade(code,2*pi*(i+.5)/n)
            panel(tone,top[i],top[i+1],bottom[i+1],bottom[i],kind=kind)


def loft(x,rows,colors,kind=CLOTH,**options):
    connect([ring(x,*r,**options) for r in rows],colors,kind)


def band(x,y,rx,rz,h,finish,offset=0,turn=0,bolts=0):
    loft(x,[(y,rx-3,rz-3,offset),(y+1.4,rx,rz,offset),(y+h-2,rx,rz,offset),
            (y+h,rx-1,rz-1,offset),(y+h+2,rx-5,rz-5,offset)],
            ['i',finish,'d','K'],METAL,turn=turn)
    # Los remaches siguen la pared cilíndrica.
    for j in range(bolts):
        a=j*2*pi/bolts
        v,w = sin(a),cos(a)
        verts=[]
        for i in range(8):
            s,t=cos(i*pi/4)*1.47,sin(i*pi/4)*1.66
            verts.append((x+(rx+.55)*v+s*w,y+h*.45+t,offset+(rz+.55)*w-s*v))
        panel('K',*verts,kind=METAL)


def uniform():
    # Cuello. El arco de tinta bajo el mentón enlaza la mandíbula y el aro.
    def neck(a):
        x,z = sin(a),cos(a)
        if z>.20 and x>-.74: return '1/' if abs(x)>.41 else 'K'
        if z>0: return '4' if x<0 else '1'
        return '3' if x<-.58 else '2' if x<.36 else '4'
    loft(0,[(111,29,22,4),(135,34,31,6),(157,38,39,6),(202,40,41,1)], [neck,neck,neck],n=16)
    loft(0,[(182,75,70),(187,79,74),(199,80,75),(204,86,80),(218,87,81),
            (224,86,80),(228,93,83),(243,103,92),(258,108,94)],
         ['n','K','n','K','pliegue','k','paño','K'])
    band(0,183,81,77,11,'aluminio',bolts=26)
    band(0,205,87,81,14,'acero',bolts=22)
    # Labio interior y broche de la escafandra.
    loft(0,[(203,41,41),(202,75,71),(184,78,75),(183,80,76)],['K','u','i'],METAL)
    for s in (-1,1):
        clasp(211,s*82,s,10)
    loft(0,[(225,68,66),(232,88,81,0,22),(250,91,88,0,40),
            (263,91,89,0,39),(294,91,91,1,56),(328,88,86,0,69),
            (368,85,80,0,71),(406,84,73,0,59),(421,83,72,0,34),
            (455,76,67,0,10),(483,78,65)],
         ['K','paño','pliegue','paño','pliegue','trama','pliegue','sombra','K','K'],power=.88)
    # La costura central sigue el relieve de los paneles en pecho y espalda.
    for s in (-1,1):
        track=[(252,91),(265,91),(294,94),(328,89),(368,83),(406,76),(421,75),
               (455,70),(477,67),(498,75),(547,82),(590,76),(618,65)]
        for x,xx,d,col in [(-5,5,0,'K'),(-2,3,1,'f'),(-2,-1,1.3,'m')]:
            strip([suit_point((x,y,s*(z+d))) for y,z in track],
                  [suit_point((xx,y,s*(z+d))) for y,z in track],col)
    # Pelvis y comienzo de los pliegues en diagonal del pantalón.
    loft(0,[(464,80,66),(482,86,70),(529,91,74),(560,95,71),
            (578,92,65),(607,78,55),(625,30,27),(629,1,1)],
         ['K','sombra','d','sombra','n','K','K'],power=.88)
    band(0,458,82,72,23,'acero')
    loft(0,[(478,82,72),(489,84,73)],['K'])
    for s in (-1,1):
        clasp(469,s*73,s,10)


def sleeve(s):
    # Doble hombrera. Los pliegues continúan a través del codo al balancear el brazo.
    rows=[]
    for x,y,rx,rz,bend,tilt in [
        (95,229,1,1,0,0),(95,232,18,27,3,0),(98,242,37,56,10,-4),
        (100,257,54,83,37,-18),(103,280,55,82,34,-16),
        (107,278,52,73,31,-9),(114,300,56,79,44,-13),
        (115,311,56,71,59,-10),(117,332,52,58,42,-6),
        (119,367,42,50,19,13),(124,404,42,49,12,-10),(125,424,37,45,4,0)]:
        rows.append(ring(s*x,y,rx,rz,0,bend,tilt*s))
    def cap(a):
        x = sin(a)
        if x*s>.22 and s<0:
            if x<-.91: return 'g'
            return 'w' if x<-.53 else 'm'
        return 'u' if x*s<-.77 else 'f'
    connect(rows,['i',cap,cap,'pliegue','K','trama','pliegue','K','trama','pliegue','sombra'])


def forearm(s):
    rows=[]
    for x,y,rx,rz,bend,slant in [
        (123,386,27,36,12,-8),(126,399,40,46,20,0),(128,412,45,51,25,2),
        (127,436,46,53,30,1),(128,452,42,49,30,-7),(129,478,42,48,29,-6),
        (132,495,36,42,18,-7),(134,522,31,36,20,0),(135,549,29,33,8,0),
        (135,566,26,30,0,0)]:
        rows.append(ring(s*x,y,rx,rz,0,bend,slant*s))
    connect(rows,['K','paño','pliegue','sombra','trama','pliegue','trama','pliegue','K'])
    band(135*s,533,32,37,20,'aluminio',bolts=16)
    glove(s)


def glove(s):
    # El pulgar queda por delante de la palma. Cada falange tiene su propio canto.
    x = s*136
    loft(x,[(552,26,30),(563,26,33),(569,22,30),(580,25,37),
            (599,25,39),(604,27,39),(611,25,39),(627,21,36),(633,17,33)],
         ['K','g','K','m#','K','g','m#','K'],power=.76,n=16)
    for j in range(4):
        z=26-j*17
        end=666-[5,0,4,11][j]
        row=[]
        for u,r in [(0,8),(.19,8.4),(.27,8.6),(.33,8.4),(.64,8),(.72,8.3),(.78,8),(1,6),(1.05,.5)]:
            xx=s*(144-j*.5-21*u*u)
            row.append(ring(xx,620+u*(end-620),r*1.31,r*.95,z+u*5,n=10))
        connect(row,['m#','K','g','m#','K','g','s#','K'])
    rows=[ring(x*s,y,r,r*.88,z,n=12) for x,y,r,z in [
        (129,574,11,24),(121,587,14,36),(116,598,12,40),(115,603,11,42),
        (110,619,10,43),(110,623,10,43),(111,634,8,41),(113,638,2,41)]]
    connect(rows,['m#','g#','K','m#','K','s#','n'])


def thigh(s):
    rows=[]
    # Las diagonales cruzan el muslo hasta entrar bajo el refuerzo de rodilla.
    for x,y,rx,rz,offset,bend,slant in [
        (43,480,34,54,0,14,0),(43,504,45,68,0,15,-7),
        (45,525,47,84,0,13,23),(47,566,49,84,0,22,46),(48,599,50,80,0,19,39),
        (50,618,50,72,0,15,31),(52,661,48,69,0,16,43),(54,691,52,67,1,18,31),
        (54,721,49,60,1,19,22),(55,739,46,55,0,12,7),(56,785,41,52,0,0,0)]:
        tilt = s*slant if s<0 else -.53*slant
        rows.append(ring(s*x,y,rx,rz,offset,bend,tilt,shift=-slant*.25))
    connect(rows,['K','sombra','trama','pliegue','sombra','paño','pliegue','sombra','K','d'])


def boot(s):
    rows=[]
    for x,y,rx,rz,z,bend,tilt in [
        (56,706,36,48,0,17,5),(56,723,47,58,4,35,5),(56,745,49,61,6,32,0),
        (56,754,47,59,4,30,0),(56,784,44,59,6,19,1),(57,811,40,53,4,-9,-1),
        (58,837,44,54,-3,-28,1),(59,873,48,54,-4,-35,3),
        (60,879,47,52,-4,12,-16),(61,903,49,51,-4,10,-22),
        (62,923,41,46,-3,11,-7),(63,944,33,42,-3,0,0),(63,962,32,40,-3,0,0)]:
        rows.append(ring(x*s,y,rx,rz,z,bend,s*tilt))
    connect(rows,['K','paño','pliegue','trama','K','d','pliegue','sombra','pliegue','trama','K','d'])
    x=s*65
    turn=s*(.13 if s<0 else .38)
    band(x,944,36,45,23,'acero',offset=-2,turn=turn)
    rows=[ring(x+s*z*sin(abs(turn)),y,rx,rz,z,turn=turn,power=.69)
          for y,rx,rz,z in [(966,34,40,0),(978,36,43,0),(993,39,54,10),
                             (998,40,60,15),(1008,42,73,27),(1015,44,77,29),
                             (1030,44,78,29),(1035,45,79,29)]]
    connect(rows,['K','trama','pliegue','paño','acero','sombra','K'])
    # Suela dentada y puntera cuadrada.
    tx=x+s*29*sin(abs(turn))
    loft(tx,[(1031,46,80,29),(1034,47,81,29),(1043,47,81,29),
             (1044,46,81,29),(1044,1,1,29)],['m','sombra','d','K'],power=.4,turn=turn)
    for i in range(6):
        for j in range(4):
            z=(i-2.5)*26
            u=(j-1.5)*23
            xx=tx+u*cos(turn)+z*sin(turn)
            zz=29+z*cos(turn)-u*sin(turn)
            loft(xx,[(1041,10,11,zz),(1049,10,11,zz),(1049,.1,.1,zz)],['d','K'],
                 turn=turn,power=.22,n=8)


def build():
    parts.clear()
    tiles.clear()
    part("Head", EYES)
    face()
    hair()
    part("Chest",(0,1080,0))
    uniform()
    for s,suffix in [(-1,'R'),(1,'L')]:
        part('Arm'+suffix,(s*200,1430,0))
        sleeve(s)
        part('Forearm'+suffix,(s*224,1116,0))
        forearm(s)
        part('Thigh'+suffix,(s*85,875,0))
        thigh(s)
        part('Boot'+suffix,(s*100,430,0))
        boot(s)


if __name__ == "__main__":
    build()
    export()
