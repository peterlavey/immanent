"""Maqueta de volumen del perfil 13. Ejecutar con Blender en segundo plano."""
import math
from math import sin, cos, pi
from pathlib import Path
import sys
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs/modelos"
REF = ROOT / "docs/guion/godhead-13-iris.png"
TEST = "--prueba" in sys.argv
MASS = "--masa" in sys.argv
UNION = "--union" in sys.argv or MASS
LATERAL = "--lateral" in sys.argv or MASS
soft_profiles=[]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.name = 'Godhead · Estudio de giro'
sc.render.engine = 'CYCLES'
sc.cycles.samples = 6 if TEST else 12
sc.cycles.max_bounces = 1
if LATERAL:
    sc.cycles.sample_clamp_indirect = 1.25
if MASS:
    sc.cycles.sample_clamp_direct = 2.0
sc.cycles.use_denoising = False
sc.view_settings.view_transform = 'Standard'
sc.render.resolution_percentage = 100
sc.render.fps = 24
sc.world = bpy.data.worlds.new('Estudio')
sc.world.color = (.24,.23,.25)
bpy.context.preferences.filepaths.save_version = 0
drawing = bpy.data.images.load(str(REF))
drawing.pack()

def material(name, base=None, strength=.35, roughness=.52):
    m = bpy.data.materials.new(name)
    if not m.node_tree:
        m.use_nodes = True
    tree=m.node_tree
    bs=tree.nodes.get('Principled BSDF')
    bs.inputs['Roughness'].default_value=roughness
    bs.inputs['Emission Strength'].default_value=strength
    if base is None:
        tex=tree.nodes.new('ShaderNodeTexImage')
        tex.image=drawing
        tex.location=(-490,40)
        for s in ('Base Color','Emission Color'):
            tree.links.new(tex.outputs[0],bs.inputs[s])
    else:
        for s in ('Base Color','Emission Color'):
            bs.inputs[s].default_value=(*base,1)
    return m

shell=material('Porcelana · ilustración lateral')
inner=material('Pliegues · índigo',strength=.34)
gold=material('Vetas · oro',(.88,.48,.076),.39,.28)
blue=material('Nácar cobalto',(.038,.064,.31),.35)
white=material('Nácar marfil',(.83,.71,.56),.38)
indigo=material('Interior',(.046,.049,.16),.32)
def enamel(m,a,b):
    nt=m.node_tree
    coord=nt.nodes.new('ShaderNodeTexCoord')
    noise=nt.nodes.new('ShaderNodeTexNoise')
    noise.inputs['Scale'].default_value=42
    noise.inputs['Detail'].default_value=5
    nt.links.new(coord.outputs['Object'],noise.inputs[0])
    mix=nt.nodes.new('ShaderNodeMixRGB')
    mix.inputs[1].default_value=(*a,1)
    mix.inputs[2].default_value=(*b,1)
    nt.links.new(noise.outputs[0],mix.inputs[0])
    bs=nt.nodes.get('Principled BSDF')
    for k in ('Base Color','Emission Color'):
        nt.links.new(mix.outputs[0],bs.inputs[k])
enamel(blue,(.012,.02,.13),(.069,.105,.37))
enamel(white,(.60,.45,.38),(1,.89,.74))

def shell_surface(back):
    # Reducir el estiramiento del esmalte en la junta frontal sin tocar el ojo.
    m=back.copy()
    m.name='Perfil · '+back.name
    nt=m.node_tree
    tex=nt.nodes.new('ShaderNodeTexImage')
    tex.image=drawing
    weight=nt.nodes.new('ShaderNodeVertexColor')
    weight.layer_name='Esmalte'
    mix=nt.nodes.new('ShaderNodeMixRGB')
    nt.links.new(weight.outputs[0],mix.inputs[0])
    nt.links.new(tex.outputs[0],mix.inputs[1])
    bs=nt.nodes.get('Principled BSDF')
    nt.links.new(bs.inputs['Base Color'].links[0].from_socket,mix.inputs[2])
    for socket in ('Base Color','Emission Color'):
        nt.links.new(mix.outputs[0],bs.inputs[socket])
    return m

group=bpy.data.collections.new('01 · Dos mitades')
sc.collection.children.link(group)

def pt(x,z,d):
    return Vector(((x-765)/420,-d/420,(510-z)/420))

def smooth(rows,n=5):
    # Interpolación cúbica sobre los cortes del perfil.
    v=[Vector(row) for row in rows]
    for i in range(len(v)-1):
        a,b,c,d=v[max(i-1,0)],v[i],v[i+1],v[min(i+2,len(v)-1)]
        for k in range(n):
            f=k/n
            yield b+.5*f*((c-a)+f*((2*a-5*b+4*c-d)+f*(3*(b-c)+d-a)))
    yield v[-1]

def grid(name,sections,mat,back,flip=False):
    vs=[]; uvs=[]; faces=[]; slots=[]
    tissue = mat==inner

    width=len(sections[0])
    for i,row in enumerate(sections):
        for j,(x,z,depth,u,v) in enumerate(row):
            vs.append(pt(x,z,depth))
            uvs.append((u/1536,1-v/1024))
            if i and j:
                q=i*width+j
                face=(q-width-1,q-1,q,q-width)
                faces.append(face[::-1] if flip else face)

                if tissue:
                    slot=0
                elif (j<=35 and (z>315 or j>6)) or (width-1-j<6 and 628<z<734):
                    slot=0
                else:
                    slot=1
                slots.append(slot)
    me=bpy.data.meshes.new(name)
    me.from_pydata(vs,[],faces)
    if MASS and 'cubierta' in name:
        me.materials.append(shell_surface(back))
        col=me.color_attributes.new(name='Esmalte',type='FLOAT_COLOR',domain='POINT')
        for p in me.vertices:
            i,j=divmod(p.index,width)
            z=sections[i][j][1]
            w=max(0,min(1,(8-j)/4,(640-z)/22))
            if flip:
                w=max(w,min(1,(22-j)/8,(112-z)/42))
            v=.92*w*w*(3-2*w)
            col.data[p.index].color=(v,v,v,1)
    else:
        me.materials.append(mat)
    me.materials.append(back)
    uv=me.uv_layers.new(name='Perfil')
    for loop in me.loops:
        u,v=uvs[loop.vertex_index]
        uv.data[loop.index].uv=(u,v)
    for f,s in zip(me.polygons,slots):
        f.material_index=s;f.use_smooth=True
    me.update()
    ob=bpy.data.objects.new(name,me)
    group.objects.link(ob)
    return ob

def thread(name,pts,radius,mat):
    data=bpy.data.curves.new(name,'CURVE')
    data.dimensions='3D'
    data.bevel_depth=radius/420
    data.bevel_resolution=2
    poly=data.splines.new('POLY')
    poly.points.add(len(pts)-1)
    for j,(p,co) in enumerate(zip(poly.points,pts)):
        p.co=(*co,1)
        p.radius=min(1,(min(j,len(pts)-1-j)+.1)/4)
    ob=bpy.data.objects.new(name,data)
    group.objects.link(ob)
    data.materials.append(mat)

# Cada corte define altura, límite exterior e interior, semiancho y desplazamiento.
# El eje largo del ojo queda en la superficie oblicua, sin duplicarlo en el reverso.
def volume(name,rows,reverse=False,tissue=False):
    if MASS and tissue:
        soft_profiles.append((rows,-1 if reverse else 1))
        return
    sections=[]
    direction=-1 if reverse else 1
    arc=list(smooth([(0,0),(.021,.101),(.125,.24),(.34,.47),(.58,.7),
                    (.77,.91),(.939,1),(.995,.87),(1,.6),(.99,.27),(.97,0)],5))
    if tissue:
        arc=[(.5-.5*cos(pi*i/42),sin(pi*i/42)) for i in range(43)]
    # Para el encaje se conserva la cara ocular y se retira el esmalte del
    # lado ciego. El labio interior da espesor a la placa sin tapar las fibras.
    if UNION and not tissue:
        arc = arc[:36]+[Vector((.984,.76)),Vector((.90,.5)),Vector((.66,.25)),Vector((.42,.14)),Vector((.20,.065)),Vector((.066,.03)),Vector((0,0))]
    cross=arc if UNION and not tissue else arc+arc[-2::-1]
    for z,a,b,r,off in smooth(rows,5):
        row=[]
        w=max(.1,(b-a)*direction)
        for j,(t,h) in enumerate(cross):
            sign=1 if j<len(arc) else -1
            x=a+direction*w*t
            depth=off+sign*r*h
            if tissue:
                depth+=sign*h*(r*.06)*(sin(x*.035+z*.047)+.7*cos(x*.043-z*.022))
            # La punta inferior de la mejilla se afila sin plegar el lado ciego.
            if not reverse and not tissue and 536<z<645:
                t0=max(0,1-abs(z-608)/45)*max(0,1-(t if sign>0 else 0))
                x-=direction*t0*max(0,w-197)*t
            # El reverso de cada membrana carece de ojo propio.
            u=x
            if tissue:
                edge=max(0,min(1,(t-.68)/.23))
                u=x-min(w*.06,7)*edge*direction
                if z<230 or z>695:
                    u=x
                if reverse and z<300:
                    u += max(0,min(1,(300-z)/60))*15*t
            else:
                u+=direction*(1-t)*min(2,w*.08)
                if reverse and 70<z<402:
                    u-=max(0,min(1,(402-z)/60))*15*(1-t)**3
            v=z
            if tissue:
                # La zona interna se envuelve con la misma trama de fibras.
                if j>42:
                    d=(j-42)/15
                    f=min(1,d)
                    u0=(929 if reverse else 575)+direction*(j-39)*(-4)
                    u=u*(1-f)+u0*f
                    v=z*(1-f)+(460+(z-466)*.4)*f
            if UNION:
                if tissue:
                    depth = depth*.87 if depth>0 else depth*.09
                elif 'cresta' in name:
                    depth=r*h+max(0,(z-50)*.25)
                else:
                    depth=r*h
                    if LATERAL and 'cubierta' in name and j<=30:
                        # Curvar la placa sin mover los puntos del perfil (x,z).
                        # La boca, el cierre y los extremos de la cresta se mantienen.
                        y_ratio=max(0,min(1,(z-170)/188,(667-z)/92))
                        w_eye=y_ratio*y_ratio*(3-2*y_ratio)
                        arc_h=math.sqrt(max(0,1-(1-t/.939)**2))
                        depth=r*(h+w_eye*.94*(arc_h-h))
            if MASS and 'cubierta' in name and j<=30:
                # Plano ocular anclado al dibujo. El giro se obtiene solo de la
                # profundidad de la placa, sin desplazar los iris en UV.
                k=max(0,min(1,(z-122)/215,(665-z)/91))
                k=k*k*(3-2*k)
                peak=.505 if reverse else .59
                dh=(1-(1-t/peak)**2.2)**.39 if t<peak else 1-.074*((t-peak)/(.939-peak))**2
                depth=(1-k)*depth+k*r*dh
                if z>=402:
                    u=x+direction*max(0,1-t/.08)*min(2,w*.08)
            row.append((x,z,depth,u,v))
        sections.append(row)
    grid(name,sections,inner if tissue else shell, indigo if tissue else (blue if reverse else white),reverse)
    if not tissue:
        if UNION:
            thread(name+' · borde',[pt(*rr[35][:3]) for rr in sections],2.2,gold)
            if 'cubierta' in name:
                thread(name+' · junta',[pt(*rr[0][:3]) for rr in sections],1.6,gold)
            return
        thread(name+' · filete',[pt(*rr[-31][:3]) for rr in sections],2.2,gold)
        if 'cubierta' in name:
            thread(name+' · centro',[pt(*rr[0][:3]) for rr in sections if rr[0][1]<624],2.2,gold)
            thread(name+' · barbilla',[pt(*rr[0][:3]) for rr in sections if rr[0][1]>745],2.2,gold)
            thread(name+' · borde',[pt(*rr[35][:3]) for rr in sections],2.8,gold)
            thread(name+' · frente',[pt(*rr[6][:3]) for rr in sections if rr[0][1]<310],2.2,gold)
            # Sobre el lado ciego las uniones siguen la curvatura de la placa.
            for points in [
               [(0,77),(3,128),(6,290),(14,362),(23,390),(28,442),(30,498)],
               [(3,128),(14,164),(16,223),(16,315)],
               [(16,223),(23,198),(30,128)],
               [(0,793),(5,773),(8,705),(10,566)],
               [(8,705),(17,728),(26,737)],
               [(17,728),(20,662),(27,583)],
               [(14,362),(16,315),(24,257),(32,242)],
               [(0,571),(10,566),(19,543),(23,497),(28,442)],
               [(0,418),(5,433),(10,471),(10,566)],
               [(23,390),(28,359),(35,278)],
               [(19,543),(27,583),(32,623)]]:
                pts=[]
                for k,z0 in smooth(points,12):
                    idx=next(ii for ii,rr in enumerate(sections) if rr[0][1]>=z0)
                    r1,r2=sections[idx-1:idx+1]
                    s=(z0-r1[0][1])/(r2[0][1]-r1[0][1])
                    def along(r):
                        return pt(*r[-int(k)-1][:3]).lerp(pt(*r[-int(k)-2][:3]),k-int(k))
                    pts.append(along(r1).lerp(along(r2),s))
                thread(name+' · trazo',pts,2.8,gold)

volume('Marfil · cresta',[
 (32,450,451,1,-58),(50,383,398,10,-62),(75,325,355,18,-67),
 (112,274,326,27,-75),(141,250,331,34,-77),(188,220,277,35,-55),(237,221,245,11,-32),(257,241,243,1,-22)])
volume('Marfil · cubierta',[
 (64,661,729,3,10),(78,585,657,31,16),(107,466,612,65,14),
 (144,319,570,111,10),(185,241,542,144,6),(232,188,541,175,3),
 (277,156,533,200,0),(310,131,484,215,0),(363,106,433,229,0),
 (422,89,402,245,0),(478,82,386,248,0),(536,82,396,237,0),
 (574,82,427,219,0),(602,81,449,197,0),(611,80,377,191,0),
 (621,80,286,177,0),(645,80,252,151,0),(664,91,242,145,0),
 (704,104,225,119,0),(716,110,223,115,0),(750,126,227,104,0),
 (800,158,240,81,0),(840,198,260,65,0),(880,252,299,45,0),
 (912,320,348,21,0),(931,383,385,1,0)])
volume('Cobalto · cubierta',[
 (38,963,923,4,0),(46,1018,884,44,0),(60,1074,847,74,0),
 (61,1100,924,90,0),(74,1148,997,115,0),(111,1223,1048,138,0),
 (155,1292,1062,163,0),(205,1348,1056,183,0),(248,1376,1103,195,0),
 (315,1404,1106,214,0),(367,1419,1116,228,0),(417,1429,1103,239,0),
 (455,1432,1083,245,0),(490,1432,1056,248,0),(513,1430,1094,241,0),
 (566,1428,1115,227,0),(614,1428,1109,210,0),(648,1427,1099,188,0),
 (666,1415,1095,173,0),(701,1401,1078,151,0),(727,1390,1062,136,0),
 (745,1380,1043,115,0),(748,1375,1154,107,0),(756,1361,1208,86,0),
 (785,1341,1240,76,0),(838,1293,1254,53,0),(880,1256,1233,25,0),
 (912,1205,1202,1,0)],True)
volume('Cobalto · punta interna',[
 (716,1139,1100,43,27),(736,1179,1058,49,34),(754,1099,1016,47,39),
 (778,1046,998,41,44),(823,985,959,32,48),(880,909,899,17,54),
 (924,846,844,1,54)],True)
volume('Marfil · tejido',[
 (102,629,635,2,0),(149,538,607,42,0),(192,444,619,92,0),
 (230,391,685,131,0),(269,359,710,153,0),(320,330,729,167,0),
 (361,302,715,179,0),(394,289,685,182,0),(420,288,639,190,0),
 (489,284,677,187,0),(544,279,657,173,0),(580,271,658,147,0),
 (609,255,636,142,0),(654,236,585,115,0),(681,221,502,87,0),
 (709,217,471,71,0),(713,215,411,66,0),(740,216,332,49,0),
 (800,238,294,39,0),(854,266,301,30,0),(899,318,331,7,0)],tissue=True)
volume('Cobalto · tejido',[
 (167,1068,1060,2,0),(215,1142,1021,55,0),(239,1157,891,81,0),
 (266,1162,837,122,0),(307,1171,814,145,0),(348,1186,785,166,0),
 (415,1191,757,181,0),(455,1196,759,190,0),(497,1194,804,187,0),
 (545,1194,835,176,0),(579,1194,812,166,0),(634,1180,782,140,0),
 (677,1149,783,110,0),(706,1139,805,87,0),(706,1120,872,83,0),
 (725,1104,902,64,0),(761,1043,927,50,0),(808,990,931,29,0),
 (872,922,912,7,0)],True,tissue=True)

def lamp(name,pos,energy,size,col):
    data=bpy.data.lights.new(name,'AREA')
    data.energy=energy
    data.color=col
    data.shape='DISK'
    data.size=size
    ob=bpy.data.objects.new(name,data)
    sc.collection.objects.link(ob)
    ob.location=pos
    ob.rotation_euler=(-ob.location).to_track_quat('-Z','Y').to_euler()
lamp('Luz',(-3,-4,5),115,4,(1,.93,.85))
lamp('Relleno',(4,-3,1),65,3,(.85,.91,1))
lamp('Borde',(1,4,2.5),110,3,(.75,.83,1))
if not sc.world.node_tree:
    sc.world.use_nodes=True
tree=sc.world.node_tree
bg=tree.nodes.get('Background')
bg.inputs[0].default_value=(.33,.31,.32,1)
mix=tree.nodes.new("ShaderNodeMixShader")
paper=tree.nodes.new("ShaderNodeBackground")
paper.inputs[0].default_value=(.77,.71,.68,1)
tree.links.new(tree.nodes.new("ShaderNodeLightPath").outputs[0],mix.inputs[0])
tree.links.new(bg.outputs[0],mix.inputs[1])
tree.links.new(paper.outputs[0],mix.inputs[2])
tree.links.new(mix.outputs[0],tree.nodes.get("World Output").inputs[0])
cam=bpy.data.cameras.new('Ortográfica')
sc.camera=bpy.data.objects.new('Vista',cam)
sc.collection.objects.link(sc.camera)
cam.type='ORTHO'
cam.clip_end=80
cam.ortho_scale=4.05
sc.render.resolution_x=720
sc.render.resolution_y=480
def orbit(ang):
    angle=math.radians(ang)
    target=Vector((0,0,.035))
    sc.camera.location=target+Vector((-7*sin(angle),-7*cos(angle),.01))
    sc.camera.rotation_euler=(target-sc.camera.location).to_track_quat('-Z','Y').to_euler()

if UNION:
    sys.path.insert(0,str(Path(__file__).resolve().parent))
    sys.dont_write_bytecode=True
    from godhead_contact import setup
    setup(sc,group,material,smooth,cam,orbit,OUT,TEST,LATERAL,soft_profiles,inner)
elif TEST:
    for ang in (0,45,90,-90,-45,70):
        orbit(ang)
        sc.render.filepath='/private/tmp/oru-%s.png'%ang
        bpy.ops.render.render(write_still=True)
else:
    # Solo se desplaza la cámara. La figura conserva el mismo perfil en todo el arco.
    OUT.mkdir(exist_ok=True)
    sc.render.resolution_x=1080
    sc.render.resolution_y=720
    cam.ortho_scale=3.88
    sc.frame_end=145
    for frame in range(1,sc.frame_end+1):
        sc.frame_set(frame)
        orbit(90*cos(pi*(frame-1)/(sc.frame_end-1)))
        for prop in ('location','rotation_euler'):
            sc.camera.keyframe_insert(data_path=prop)
    for frame,name in ((1,'Marfil'),(73,'Perfil de referencia'),(145,'Cobalto')):
        sc.timeline_markers.new(name,frame=frame)
    sc.frame_set(73)
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.overlay.show_overlays=False
            space.region_3d.view_perspective='CAMERA'
            space.shading.type='MATERIAL'
    sc.render.image_settings.media_type='VIDEO'
    sc.render.image_settings.file_format='FFMPEG'
    sc.render.ffmpeg.format='MPEG4'
    sc.render.ffmpeg.codec='H264'
    sc.render.ffmpeg.constant_rate_factor='HIGH'
    sc.render.filepath='//Godhead-13-giro.mp4'
    sc.render.use_file_extension=False
    bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'Godhead-13.blend'),compress=True)
    if '--video' in sys.argv:
        bpy.ops.render.render(animation=True)
    # Vista comparativa de tres instancias enlazadas. Se genera fuera del archivo guardado.
    sc.frame_set(73)
    sc.camera.animation_data_clear()
    orbit(0)
    for i in [-1,1]:
        ob=bpy.data.objects.new('Extremo',None)
        ob.instance_type='COLLECTION'
        ob.instance_collection=group
        sc.collection.objects.link(ob)
        ob.rotation_euler.z=-i*pi*.5
        ob.location.x=i*2.59
    cam.ortho_scale=6.98
    sc.cycles.samples=28
    sc.render.resolution_x=1960
    sc.render.resolution_y=724
    sc.render.image_settings.media_type='IMAGE'
    sc.render.image_settings.file_format='PNG'
    sc.render.filepath=str(OUT/'Godhead-13-vistas.png')
    bpy.ops.render.render(write_still=True)
