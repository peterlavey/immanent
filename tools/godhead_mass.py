"""Superficie continua: una envolvente deformable por mitad, sin piezas insertadas."""
import bpy
import numpy as np
from math import pi

def surface(group, smooth, rows, side, skin, material):
    # Una sección cerrada por altura. La parte que mira al observador toma su
    # perfil del dibujo y el costado sin placa se puede extender libremente.
    n=160
    sections=np.asarray(list(smooth(rows,18)),dtype=float)
    z,a,b,r,_=sections.T[:,:,None]
    nz=len(sections)
    theta=2*pi*np.arange(n)/n
    u=.5-.5*np.cos(theta)
    x=a+(b-a)*u
    h=np.sin(theta)
    ridge=np.sin(.03*x-.042*z+.7*np.cos(.018*z))
    d=-r*h*(.90+.056*ridge)
    open_side=np.maximum(0,-h)
    spread=np.zeros_like(x)
    # Los máximos en la superficie dan lugar a prolongaciones. Al cambiar
    # la distribución, dos extremos pueden volver a una sola superficie lisa.
    for height,angle,length,width in [
        (249,.62,167,45),(338,.49,251,42),(425,.62,307,45),
        (517,.46,293,45),(610,.61,241,46),(694,.49,178,39)]:
        radius=((z-height-side*16)/width)**2+((u-angle)/.165)**2
        spread+=length/(1+radius**1.94*4.1)
    y=np.where(h>=0,d,open_side*(r*(.34+.055*ridge)+spread))
    # La raíz se aloja bajo la placa y la cara externa conserva el perfil.
    root=np.minimum(1,2-2*u)*(1-np.abs(h))**2
    seat=np.minimum(.67*r,.44*abs(b-a))*np.maximum(0,1-u/.45)**2
    # Las puntas se funden en una superficie de contacto ancha y blanda.
    bridge=np.exp(-((u-.52)/.126)**4-((z-465)/136)**6)
    bridge=np.minimum(1,1.08*bridge)*np.maximum(0,np.sign(-h))
    pad=open_side*r*.33*(1-bridge)+(.89*420)*bridge
    def geometry(fraction,stretch,contact):
        y0=np.minimum(y,0)
        positive=(1-contact)*np.maximum(y,0)+contact*pad
        # Al replegarse, la masa pasa al espacio posterior de cada placa.
        flow=fraction*open_side
        reach=positive*(1-fraction)
        py=y0*(1+.28*fraction)+reach-.52*r*(fraction*(1-np.abs(h))**2+(1-fraction)*root)
        px=x+side*(u*(x-a)*side*.06*fraction + flow*.09*r-seat
                   - .11*reach + .09*reach*np.sin(z*.022))
        pz=z+reach*(1-contact)*(.068*np.sin(z*.028+side)+.102*np.cos(z*.032)*np.sin(reach/89))
        # Redistribuir el volumen a lo largo del eje que se aleja de la placa.
        px+=(px-a)*stretch
        return np.stack([(px-765)/420,py/420,(510-pz)/420],axis=-1).reshape(-1,3)
    faces=[]
    for i in range(1,nz):
        for j in range(n):
            p=(i-1)*n
            k=(j+1)%n
            quad=(p+j,p+n+j,p+n+k,p+k)
            faces.append(quad if side==1 else quad[::-1])
    for i in (0,nz-1):
        cap=tuple(range(i*n,(i+1)*n))
        faces.append(cap if (i==0)==(side==1) else cap[::-1])
    # Medir el volumen de cada estado y compensar a lo largo del tejido.
    tri=np.array([(f[0],f[j],f[j+1]) for f in faces for j in range(1,len(f)-1)])
    def volume(p):
        aa,bb,cc=p[tri].transpose(1,0,2)
        return abs(np.sum(aa*np.cross(bb,cc)))/6
    base=geometry(0,0,0)
    vol=volume(base)
    me=bpy.data.meshes.new('Masa continua')
    me.from_pydata(base.tolist(),[],faces)
    me.materials.append(skin)
    me.materials.append(material)
    uv=me.uv_layers.new(name='Perfil')
    # Sin ojales, juntas ni duplicación del ojo en el lado blando.
    for f in me.polygons:
        f.use_smooth=True
        f.material_index=int(f.index%n>=n//2 or f.index%n<19 or f.index>=n*(nz-1))
    for loop in me.loops:
        i,j=divmod(loop.vertex_index,n)
        s=x[i,j]-side*min(9,abs(b[i,0]-a[i,0])*.055)*max(0,min(1,(u[j]-.68)/.23))
        if side<0 and z[i,0]<300:
            s+=max(0,min(1,(300-z[i,0])/60))*12*u[j]
        uv.data[loop.index].uv=(s/1536,1-z[i,0]/1024)
    col=me.color_attributes.new(name='Índigo',type='FLOAT_COLOR',domain='POINT')
    line=.052*x+.097*z+1.36*np.sin(x*.029)+2.5*np.sin(.037*z)+.51*np.sin(.046*x+.067*z)
    grain=np.random.default_rng(131).random(line.shape)
    value=.105+.22*(.5+.5*ridge)**2+.47*(.5+.5*np.cos(line))**3+.21*np.sin(2*line)**6+.21*grain
    rgba=np.stack([.35*value**1.75,.432*value**1.68,.83*value**1.18,np.ones_like(value)],axis=-1)
    col.data.foreach_set('color',rgba.astype('f').ravel())
    me.update()
    name='Marfil' if side==1 else 'Cobalto'
    ob=bpy.data.objects.new(name+' · masa azul',me)
    group.objects.link(ob)
    ob.shape_key_add(name='Tentáculos')
    previous=base
    for frame in range(87,132,4):
        t=(frame-82)/49
        fraction=t*t*(3-2*t)
        q=min(1,max(0,(frame-84)/21))
        contact=q*q*(3-2*q)
        raw=geometry(fraction,0,contact)
        stretch=(vol-volume(raw))/(volume(geometry(fraction,1,contact))-volume(raw))
        new=geometry(fraction,stretch,contact)
        key=ob.shape_key_add(name='Flujo %d'%frame,from_mix=False)
        key.data.foreach_set('co',(new-previous+base).astype('f').ravel())
        for stamp,val in [(frame-4,0),(frame,1)]:
            key.value=val
            key.keyframe_insert(data_path='value',frame=stamp)
        print(name,frame,'volumen %.4f, intermedio %.4f, extensión %.3f'%(volume(new),volume(.5*(previous+new)),stretch))
        previous=new
    for layer in me.shape_keys.animation_data.action.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                for curve in bag.fcurves:
                    for point in curve.keyframe_points:
                        point.interpolation='LINEAR'
