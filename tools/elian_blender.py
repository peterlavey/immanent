"""blender -b --factory-startup --python tools/elian_blender.py
Genera un .blend autónomo desde el mismo despiece de tools/elian.py y su GLB.
"""
import json
import sys
from math import cos, sin, pi, sqrt, acos
from pathlib import Path
from struct import unpack_from
from tempfile import TemporaryDirectory

import bmesh
import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import elian as art

OUT = art.ROOT / "docs/modelos"
OUT.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.name = 'Elian Vey'
scene.render.engine = 'CYCLES'
scene.cycles.samples = 4
scene.cycles.use_denoising = False
scene.cycles.max_bounces = 0
scene.cycles.filter_width = .4
scene.render.dither_intensity = 0
scene.view_settings.view_transform = 'Standard'
scene.world = bpy.data.worlds.new('Carbón')
scene.world.color = (.0009,.0012,.0033)
scene.world.node_tree.nodes.get('Background').inputs[0].default_value = (.0009,.0012,.0033,1.)
scene.render.resolution_x = 1080
scene.render.resolution_y = 1620
scene.render.resolution_percentage = 100
scene.render.fps = 24
scene.frame_end = 240
scene.render.image_settings.file_format = 'PNG'
scene.render.filepath = '//giro/Elian-'
bpy.context.preferences.filepaths.save_version = 0


def collection(name):
    group = bpy.data.collections.new(name)
    scene.collection.children.link(group)
    return group


figure = collection('01 · Elian Vey')
helmet = collection('02 · Escafandra')
studio = collection('03 · Cámaras')


def obj(name, mesh, group=figure):
    o = bpy.data.objects.new(name,mesh)
    group.objects.link(o)
    return o


def material(name):
    mat = bpy.data.materials.new(name)
    nodes = mat.node_tree.nodes
    nodes.clear()
    out = nodes.new('ShaderNodeOutputMaterial')
    out.location = (500,0)
    return mat, nodes, mat.node_tree.links.new, out


def load_palette():
    # La imagen se empaqueta, sin dependencias de la carpeta de importación de Godot.
    data = art.OUT.read_bytes()
    length = unpack_from('<I',data,12)[0]
    info = json.loads(data[20:20+length])
    view = info['bufferViews'][info['images'][0]['bufferView']]
    start = 28+length+view['byteOffset']
    with TemporaryDirectory() as temp:
        path = Path(temp)/'Tramas.png'
        path.write_bytes(data[start:start+view['byteLength']])
        image = bpy.data.images.load(str(path))
        image.pack()
        image.filepath = '//Tramas.png'
    mat, nodes, link, out = material('Marfil y acero · luz en facetas')
    tex = nodes.new('ShaderNodeTexImage')
    tex.location = (-450,0)
    tex.interpolation = 'Closest'
    tex.image = image
    nodes.active = tex
    emission = nodes.new('ShaderNodeEmission')
    emission.location = (180,0)
    link(tex.outputs['Color'],emission.inputs[0])
    link(emission.outputs[0],out.inputs[0])
    return mat, art.np.array(image.size)//256


def vector(p):
    return (p[0],-p[2],p[1])


def piece(name, origin, planes):
    # Soldar únicamente posiciones coincidentes. Las discontinuidades de la
    # paleta quedan en las UV por esquina, no separan los vértices al editar.
    vertices, faces, coords = {}, [], []
    for points, normal, uv, kind, weights in planes:
        ids = [vertices.setdefault(tuple(round(float(k),7) for k in vector(p)),len(vertices))
               for p in points]
        if len(set(ids))<3: continue
        # En los polígonos de más de cuatro lados conservar la triangulación del GLB.
        groups = [range(len(ids))] if len(ids)<=4 and name!='Head' else [(0,j,j+1) for j in range(1,len(ids)-1)]
        for group in groups:
            unique = {ids[i]:i for i in group}
            if len(unique)<3: continue
            faces.append(list(unique))
            coords.extend((uv[i,0],1-uv[i,1]) for i in unique.values())
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(list(vertices),[],faces)
    uv_layer=mesh.uv_layers.new(name='Paleta')
    uv_layer.data.foreach_set('uv',art.np.asarray(coords,'f').ravel())
    mesh.materials.append(paint)
    mesh.update()
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    o = obj(name,mesh)
    o.location = vector(origin*.001)
    return o


def parent(child, base):
    child.parent = base
    child.location -= base.matrix_world.translation


art.build()
paint,size = load_palette()
pivot = obj('Giro · 360°',None)
pivot.empty_display_size = .12
pivot.empty_display_type = 'CIRCLE'
pieces = {}
for name in art.parts:
    planes = list(art.planes(name,size))
    if name=='Head':
        for title,finish in [('Pelo',art.HAIR),('Iris',art.EYE)]:
            pieces[title] = piece(title,art.pivots[name],[p for p in planes if p[3]==finish])
        planes = [p for p in planes if p[3] not in (art.HAIR,art.EYE)]
    pieces[name] = piece(name,art.pivots[name],planes)

bpy.context.view_layer.update()
for name,base in [('Pelo','Head'),('Iris','Head'),('Head','Chest')]:
    parent(pieces[name],pieces[base])
for s in ('L','R'):
    parent(pieces['Forearm'+s],pieces['Arm'+s])
    parent(pieces['Arm'+s],pieces['Chest'])
    parent(pieces['Boot'+s],pieces['Thigh'+s])
for p in pieces.values():
    if p.parent is None: p.parent=pivot

# Esfera abierta en el aro cervical. Su borde emite dos intensidades de luz fría.
radius = .196
center = Vector((0,-.002,1.669))
rim = acos((1.532-center.z)/radius)
verts,faces = [(0,0,radius)], []
for j in range(1,57):
    t = j*rim/56
    for i in range(128):
        a = 2*pi*i/128
        verts.append((radius*sin(t)*sin(a),-radius*sin(t)*cos(a),radius*cos(t)))
        k = 1+(j-1)*128+i
        h = 1+(j-1)*128+(i+1)%128
        faces.append((0,k,h) if j==1 else (k-128,k,h,h-128))
shell = bpy.data.meshes.new('Cristal esférico')
shell.from_pydata(verts,[],faces)
for polygon in shell.polygons: polygon.use_smooth = True
glass = obj('Escafandra · cristal',shell,helmet)
glass.location=center
parent(glass,pieces['Chest'])
mat,nodes,link,out=material('Cristal · filo glacial')
mat.diffuse_color = (.35,.53,.74,.12)
mat.surface_render_method='BLENDED'
angle=nodes.new('ShaderNodeLayerWeight')
angle.location=(-650,260)
ramp=nodes.new('ShaderNodeValToRGB')
ramp.location=(-420,260)
ramp.color_ramp.interpolation='CONSTANT'
ramp.color_ramp.elements[0].color=(0,0,0,1)
ramp.color_ramp.elements[1].position=.94
ramp.color_ramp.elements[1].color=(.98,.98,.98,1)
ramp.color_ramp.elements.new(.83).color=(.46,.46,.46,1)
link(angle.outputs['Facing'],ramp.inputs[0])
light=nodes.new('ShaderNodeEmission')
light.location=(-160,-170)
light.inputs[0].default_value=(.57,.78,.98,1)
transparent=nodes.new('ShaderNodeBsdfTransparent')
transparent.location=(-160,0)
mix=nodes.new('ShaderNodeMixShader')
mix.location=(190,30)
for i,node in enumerate([ramp,transparent,light]): link(node.outputs[0],mix.inputs[i])
link(mix.outputs[0],out.inputs[0])
shell.materials.append(mat)

# Destellos de la corona en la superficie, construidos con tiras de polígonos.
def reflection(name,color,paths):
    pts,faces=[],[]
    for path in paths:
        for j,(x,z,w) in enumerate(path):
            a,b=path[max(0,j-1)][:2],path[min(len(path)-1,j+1)][:2]
            tangent=Vector((b[0]-a[0],b[1]-a[1])).normalized()
            for sign in (-1,1):
                u,v=(x+sign*w*tangent.y)*.001,(z-sign*w*tangent.x)*.001
                pts.append((u,-sqrt((radius+.0009)**2-u*u-v*v),v))
            k=len(pts)
            if j>0: faces.append((k-4,k-3,k-1,k-2))
    mm=bpy.data.meshes.new(name)
    mm.from_pydata(pts,[],faces)
    m,n,l,o=material(name)
    emission=n.new('ShaderNodeEmission')
    emission.inputs[0].default_value=(*color,1.)
    l(emission.outputs[0],o.inputs[0])
    mm.materials.append(m)
    item=obj(name,mm,helmet)
    item.parent=glass


reflection('Corona reflejada',(.59,.84,1.),[
    [(0+15*cos(t),161+15*sin(t),.38+.8*(sin(t)+1)/2) for t in art.np.linspace(0,2*pi,65)],
    [(-181,51,.1),(-168,87,2.2),(-141,121,3.3),(-109,151,.2)],
    [(151,74,.25),(137,97,.9),(125,109,.25)]])
reflection('Filamento de cobre',(.96,.31,.07),[[(9,160,1.),(32,158,.93),(58,149,.6),(84,133,.1)]])
reflection('Trama del visor',(.18,.25,.31),[
    [(-182+j*2,24+j*6,.55),(-167+j*2,39+j*6,.55)] for j in range(6)])
helmet.hide_viewport=True
helmet.hide_render=True

# Giro lineal y dos cámaras ortográficas listas para revisar las proporciones.
def camera(name, height, scale):
    data=bpy.data.cameras.new(name)
    cam=obj(name,data,studio)
    cam.location=(0,-4,height)
    cam.rotation_euler.x=pi/2
    data.type='ORTHO'
    data.ortho_scale=scale
    return cam


scene.camera=camera('Cuerpo',.926,1.96)
camera('Retrato',1.643,.49)
for frame,rotation in [(1,0.),(241,2*pi)]:
    pivot.rotation_euler.z=rotation
    pivot.keyframe_insert(data_path='rotation_euler',index=2,frame=frame)
for layer in pivot.animation_data.action.layers:
    for strip in layer.strips:
        for bag in strip.channelbags:
            for curve in bag.fcurves:
                for key in curve.keyframe_points: key.interpolation='LINEAR'
for frame,title in [(1,'Frente'),(31,'Tres cuartos'),(61,'Perfil derecho'),(121,'Espalda'),(181,'Perfil izquierdo')]:
    scene.timeline_markers.new(title,frame=frame)
scene.frame_set(1)
bpy.context.view_layer.update()
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type!='VIEW_3D': continue
        space=area.spaces.active
        space.overlay.show_overlays=False
        space.shading.type='SOLID'
        space.shading.light='FLAT'
        space.shading.color_type='TEXTURE'
        space.shading.background_type='WORLD'
        space.region_3d.view_location=(0.,0.,.92)
        space.region_3d.view_distance=1.72
        space.region_3d.view_rotation=(.7071068,.7071068,0,0)
        space.region_3d.view_perspective='ORTHO'
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'Elian-Vey.blend'),compress=True)
