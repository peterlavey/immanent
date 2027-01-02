"""Encaje de las caras. Usar godhead_study.py -- --union en Blender."""
import bpy
import sys
from math import pi, cos, sin
from mathutils import Vector

# Distancia longitudinal desde el extremo, salida hacia el lado sin coraza,
# altura medida desde arriba en la lámina y radio de la sección.
FIBRAS = [
    [(355,-32,215,24),(274,45,225,59),(198,136,197,49),(135,204,211,25),(106,216,258,1)],
    [(447,-52,291,31),(314,61,300,76),(186,156,297,62),(91,190,350,34),(65,249,390,18),(106,274,396,1)],
    [(488,-55,430,38),(381,62,408,84),(278,178,405,76),(218,231,365,40),(152,260,329,19),(129,281,292,1)],
    [(493,-23,560,33),(320,58,524,92),(209,160,516,72),(100,227,469,38),(85,283,466,24),(142,323,501,1)],
    [(397,-55,607,44),(311,60,609,79),(238,133,626,76),(167,207,615,51),(116,255,569,30),(135,305,548,1)],
    [(289,-18,680,45),(244,72,723,55),(195,157,708,50),(145,201,687,36),(131,262,717,1)],
    [(215,-20,778,17),(222,37,764,40),(232,114,781,22),(216,176,820,1)],
    [(317,3,584,11),(178,45,573,55),(88,70,548,40),(43,88,515,14),(40,79,489,1)],
    [(337,-10,406,32),(236,49,406,82),(144,71,376,51),(69,112,323,24),(56,149,288,1)],
    [(211,4,676,10),(131,56,669,49),(69,91,658,35),(38,96,602,13),(51,107,570,1)],
]

def ease(t):
    t=min(1,max(0,t))
    return t*t*(3-2*t)

def fiber(group,smooth,side,index,guide,material):
    rows=list(smooth(guide,9))
    n=48
    vertices=[]; faces=[]; closed=[]; colors=[]
    axis=Vector((0,0,1))
    for k,row in enumerate(rows):
        u,d,z,r=row
        # El segundo haz deja un hueco en las hileras del primero.
        t=k/(len(rows)-1)
        center=Vector((u,d,z))
        tangent=(rows[min(k+1,len(rows)-1)]-rows[max(0,k-1)]).xyz.normalized()
        axis=(axis-tangent*axis.dot(tangent)).normalized()
        across=tangent.cross(axis)
        for j in range(n):
            a=2*pi*j/n
            phase=a+1.7*t
            radial=r*(1+.11*sin(5*phase)+.032*cos(11*phase))
            # Estrías que siguen la torsión de cada haz incluso al retraerse.
            ridge=(.5+.5*sin(5*phase))**4
            stripe=(.5+.5*cos(18*phase+sin(5*t)))**3
            value=.16+.21*cos(a)**2+.42*ridge+.21*stripe
            colors.append((.19*value**1.7,.22*value**1.6,.56*value**1.15,1))
            v=center+radial*(axis*.82*cos(a)+across*sin(a))
            offset=side*ease(t)*25
            vx=(80 if side==1 else 1428)+side*v.x
            vertices.append(((vx-765)/420,v.y/420,(510-v.z-offset)/420))
            # Al recogerse el haz, las puntas se curvan hacia la cavidad trasera.
            # La cubierta y el ojo no cambian de escala.
            bend=max(v.y,0)
            rolled=side*(v.x+1.02*bend+.14*bend*sin(phase*.5+t*4))
            depth=min(v.y,0)+bend*(.10+.08*sin(index+t*4))
            closed.append(((rolled+(80 if side==1 else 1428)-765)/420,depth/420,
                           (510-v.z-offset-side*20*t)/420))
            if k:
                m=k*n
                h=(j+1)%n
                f=(m-n+j,m-n+h,m+h,m+j)
                faces.append(f if side==1 else f[::-1])
    me=bpy.data.meshes.new('Tentáculo')
    me.from_pydata(vertices,[],faces)
    me.materials.append(material)
    color=me.color_attributes.new(name='Índigo',type='FLOAT_COLOR',domain='POINT')
    for elem,rgba in zip(color.data,colors):
        elem.color=rgba
    for p in me.polygons:
        p.use_smooth=True
    ob=bpy.data.objects.new(('Marfil' if side==1 else 'Cobalto')+' · fibra %02d'%(index+1),me)
    group.objects.link(ob)
    ob.shape_key_add(name='Libre')
    fold=ob.shape_key_add(name='Recogida')
    for v,q in zip(fold.data,closed):
        v.co=q
    for frame,f in [(1,0),(78,0),(104,.18),(130,1)]:
        fold.value=f
        fold.keyframe_insert(data_path='value',frame=frame)

def setup(sc,group,material,smooth,cam,orbit,out,test,lateral,profiles,inner):
    tissue=material('Fibras índigo',(.1,.1,.2),.29,.46)
    tree=tissue.node_tree
    attr=tree.nodes.new('ShaderNodeVertexColor')
    attr.layer_name='Índigo'
    for socket in ('Base Color','Emission Color'):
        tree.links.new(attr.outputs[0],tree.nodes.get('Principled BSDF').inputs[socket])
    if profiles:
        from godhead_mass import surface
        for rows,side in profiles:
            surface(group,smooth,rows,side,inner,tissue)
    else:
        for side in (1,-1):
            for i,guide in enumerate(FIBRAS):
                fiber(group,smooth,side,i,guide,tissue)
    rigs=[]
    for sign,title,x in [(1,'Marfil',-365/420),(-1,'Cobalto',343/420)]:
        root=bpy.data.objects.new('Eje · '+title,None)
        group.objects.link(root)
        for ob in list(group.objects):
            if ob.name.startswith(title):
                ob.parent=root
                ob.location.x-=x
        rigs.append((root,sign,x))
    orbit(0)
    sc.name='Godhead · Un rostro'
    sc.frame_end=145
    # Al cruzarse, una parte pasa por delante y la otra por detrás.
    for frame in range(1,146):
        a=ease((frame-12)/72)
        b=ease((frame-82)/49)
        for root,sign,x in rigs:
            angle=(pi/2*a) if sign==1 else (pi*1.5*a)
            gap=(.89+.05*sin(a*pi))*(1-b)
            offset=(.89-abs(x)) if profiles else (abs(x)-.89)
            root.location=(sign*(-cos(pi*a)*gap+offset*(1-a)),
                           -sign*1.15*sin(pi*a),sign*.15*sin(pi*a))
            root.rotation_euler.z=angle
            root.keyframe_insert(data_path='location',frame=frame)
            root.keyframe_insert(data_path='rotation_euler',frame=frame)
        cam.ortho_scale=4.03+.31*sin(a*pi)-.36*b
        if profiles:
            # Misma proyección que el original 1536 × 1024 al comenzar el giro.
            blend=ease(a*3)
            cam.ortho_scale+=(1536/420-4.03)*(1-blend)
            sc.camera.location=((1-blend)*3/420,-7,.035*blend-(1-blend)*2/420)
            sc.camera.rotation_euler=(pi/2,0,0)
            sc.camera.keyframe_insert(data_path='location',frame=frame)
        cam.keyframe_insert(data_path='ortho_scale',frame=frame)
    for i,name in [(1,'Perfil'),(84,'Costados expuestos'),(107,'Enlace'),(133,'Rostro')]:
        sc.timeline_markers.new(name,frame=i)
    suffix='-masa' if profiles else ('-lateral' if lateral else '')
    if test:
        for frame in (1,42,67,84,99,107,115,133):
            sc.frame_set(frame)
            sc.render.filepath='/private/tmp/contacto%s-%s.png'%(suffix,frame)
            bpy.ops.render.render(write_still=True)

        sc.frame_set(133)
        sc.camera.animation_data_clear()
        for angle in (25,45,65,90):
            orbit(angle)
            sc.render.filepath='/private/tmp/angulo%s-%s.png'%(suffix,angle)
            bpy.ops.render.render(write_still=True)
        return
    out.mkdir(exist_ok=True)
    if '--comparar' in sys.argv:
        comparisons(sc,group,cam,out,profiles)
        return
    sc.frame_set(133)
    if profiles:
        sc.frame_set(1)
        sc.render.resolution_x=1536
        sc.render.resolution_y=1024
        sc.render.image_settings.file_format='PNG'
        sc.cycles.samples=32
        sc.render.filepath=str(out/'Godhead-13-perfil-masa.png')
        bpy.ops.render.render(write_still=True)
    sc.render.resolution_x=1440
    sc.render.resolution_y=960
    sc.render.image_settings.file_format='PNG'
    sc.cycles.samples=32
    for fr,tag in [(84,'abierto'),(133,'rostro')]:
        sc.frame_set(fr)
        sc.render.filepath=str(out/('Godhead-13-'+tag+suffix+'.png'))
        bpy.ops.render.render(write_still=True)
    sc.render.resolution_x=1080
    sc.render.resolution_y=720
    sc.cycles.samples=10
    sc.render.image_settings.media_type='VIDEO'
    sc.render.image_settings.file_format='FFMPEG'
    sc.render.ffmpeg.format='MPEG4'
    sc.render.ffmpeg.codec='H264'
    sc.render.ffmpeg.constant_rate_factor='HIGH'
    sc.render.filepath='//Godhead-13-union'+suffix+'.mp4'
    sc.render.use_file_extension=False
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.overlay.show_overlays=False
            space.region_3d.view_perspective='CAMERA'
            space.shading.type='MATERIAL'
    sc.frame_set(1)
    bpy.ops.wm.save_as_mainfile(filepath=str(out/('Godhead-13-union'+suffix+'.blend')),compress=True)
    if '--video' in sys.argv:
        bpy.ops.render.render(animation=True)


def comparisons(sc,group,cam,out,profiles):
    # Todas las instancias toman la misma pose. La segunda lámina requiere
    # haber generado la variante original con --union sin --lateral.
    sc.frame_set(133)
    cam.animation_data_clear()
    sc.render.image_settings.media_type='IMAGE'
    sc.render.image_settings.file_format='PNG'
    sc.cycles.samples=30
    sc.collection.children.unlink(group)
    for lamp in (obj for obj in sc.objects if obj.type=='LIGHT'):
        lamp.location*=4
        lamp.data.energy*=16
        lamp.data.size*=4
    def pose(source,x,angle):
        obj=bpy.data.objects.new('Muestra',None)
        obj.instance_type='COLLECTION'
        obj.instance_collection=source
        sc.collection.objects.link(obj)
        obj.location.x=x
        obj.rotation_euler.z=angle*pi/180
        return obj
    def render(tag,width):
        cam.ortho_scale=width
        sc.render.resolution_x=round(370*width)
        sc.render.resolution_y=960
        sc.render.filepath=str(out/('Godhead-13-'+tag+'.png'))
        bpy.ops.render.render(write_still=True)
    positions=(-2.19,-.29,2.03) if profiles else (-1.83,-.16,1.65)
    samples=[pose(group,x,angle) for x,angle in zip(positions,(0,45,90))]
    render('angulos-masa' if profiles else 'angulos',6.06 if profiles else 5.48)
    for obj in samples:
        bpy.data.objects.remove(obj,do_unlink=True)
    with bpy.data.libraries.load(str(out/('Godhead-13-union-lateral.blend' if profiles else 'Godhead-13-union.blend'))) as (src,dst):
        dst.collections=['01 · Dos mitades']
    pose(dst.collections[0],-.80,0)
    pose(group,.80,0)
    sc.frame_set(133)
    render('comparacion-masa' if profiles else 'comparacion',3.36)
    if profiles:
        # Fijar tres instantes del mismo gesto a la misma escala.
        for ob in list(sc.collection.objects):
            if ob.instance_type=='COLLECTION':
                bpy.data.objects.remove(ob,do_unlink=True)
        sc.collection.children.link(group)
        for frame,x in [(84,-1.96),(107,.9),(133,2.88)]:
            sc.frame_set(frame)
            dg=bpy.context.evaluated_depsgraph_get()
            for ob in group.objects:
                if ob.type not in ('MESH','CURVE'):
                    continue
                state=ob.evaluated_get(dg)
                mesh=bpy.data.meshes.new_from_object(state)
                copy=bpy.data.objects.new('Instante %d'%frame,mesh)
                sc.collection.objects.link(copy)
                copy.matrix_world=state.matrix_world.copy()
                copy.location.x+=x
        sc.collection.children.unlink(group)
        render('flujo-masa',7.62)
