shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://game/human/rays.gdshaderinc"
#include "res://game/human/horizon.gdshaderinc"

uniform sampler2D lab : source_color, filter_linear, repeat_disable;
uniform vec3 camera;
uniform mat3 basis;
uniform float aperture;
uniform float exposure;

// Orden de Geometry.Finish. A partir de STRIP los materiales son emisores.
const int MAT_HULL = 0;
const int MAT_IRON = 1;
const int MAT_CERAMIC = 2;
const int MAT_COPPER = 3;
const int MAT_DECK = 4;
const int MAT_SEAT = 5;
const int MAT_HELMET = 6;
const int MAT_STRIP = 7;
const int MAT_ALARM = 8;
const int MAT_DIAL = 9;
const int MAT_DISPLAY = 10;
const int MAT_KEYS = 11;
const int MAT_RADAR = 12;
const int MAT_TELEMETRY = 13;
const int MAT_BUTTON = 14;

float grid(vec2 st, float width) {
	vec2 f = abs(fract(st+.5)-.5);
	return 1.-smoothstep(width,width+.003,min(f.x,f.y));
}

float alarm() {
	return .66+.32*sin(seconds*1.75)+.02*sin(seconds*17.);
}

vec3 readout(vec2 uv) {
	vec2 p=uv-.5;
	float r=length(p);
	float chart=exp(-abs(r-.316)*156.)+exp(-abs(r-.182)*120.)*.53;
	float scope=(1.-smoothstep(0.,.03,abs(p.y-.044*sin(p.x*17.+seconds)-.135*sin(p.x*7.))));
	float pixels=step(.71,hash(floor(uv*vec2(28.,38.))))*step(.35,abs(p.x));
	return blue*(.025+.086*grid(uv*vec2(12.,9.),.027)+.31*chart+.64*scope+.49*pixels)
		+ember*(step(.428,abs(p.y))*.36+exp(-abs(p.x-.2*cos(seconds*.37))*170.));
}

vec3 emit_light(Hit hit) {
	vec2 uv = hit.local.xy/hit.extent.xy*vec2(.5,-.5)+.5;
	if (hit.id==MAT_STRIP) return vec3(.28,.61,1.)*2.13;
	if (hit.id==MAT_ALARM) return vec3(1.,.018,.004)*alarm()*5.;
	if (hit.id==MAT_DIAL) return vec3(1.,.277,.059)*1.82;
	if (hit.id==MAT_DISPLAY) {
		// La trama aparece sobre el propio cristal al separarse de la simulación.
		vec2 border=min(uv,1.-uv);
		float rim=exp(-min(border.x,border.y)*94.);
		float scan=.5+.5*cos(uv.y*6.283185*306.);
		float lines=smoothstep(.0,.044,exposure)*(1.-smoothstep(.09,.21,exposure));
		return texture(lab,uv).rgb*(1.-.12*exposure-.15*lines*scan)+rim*.073*blue;
	}
	if (hit.id==MAT_KEYS) {
		vec2 pad=hit.local.xz*vec2(16.,19.);
		float key=hash(floor(pad));
		vec3 tint=key>.75?ember:blue;
		return tint*smoothstep(.4,.99,key)*(.22+.93*step(.91,key))*(1.-grid(pad,.109));
	}
	if (hit.id==MAT_RADAR) return readout(uv);
	if (hit.id==MAT_TELEMETRY) {
		vec2 cell = floor(uv*vec2(28.,18.));
		float alive = smoothstep(.82,.89,hash(cell+23.));
		float bar = 1.-step(.79,fract(uv.y*18.));
		float level = hash(vec2(cell.y,11.));
		float dots = step(.37,hash(cell))*step(.76,uv.x);
		float running = step(uv.x,level*.63+.031*sin(seconds*2.+cell.y));
		vec3 tint = (level>.86)?ember:blue;
		return tint*(.019+bar*(.35*dots+.43*running*(.19+.78*alive)))+ember*step(.93,uv.y)*alarm();
	}
	if (hit.id==MAT_BUTTON) {
		float r=length(hit.local.xz)/hit.extent.x;
		return vec3(.72,.9,1.)*(3.47*exp(-abs(r-.86)*24.)+.028);
	}
	return vec3(.0);
}

vec2 mapping(Hit hit) {
	vec3 w=abs(hit.local/hit.extent);
	if (w.y>w.x && w.y>w.z) return hit.local.xz;
	return w.x>w.z?hit.local.zy:hit.local.xy;
}

vec3 shade(Hit hit,vec3 pos,vec3 ray, bool direct) {
	if (hit.id>=MAT_STRIP) return emit_light(hit);
	vec3 n=hit.normal;
	vec2 uv=mapping(hit);
	vec3 base=vec3(.107,.144,.183);
	if (hit.id==MAT_HULL) base*=.46;
	if (hit.id==MAT_CERAMIC) base=vec3(.49,.52,.53);
	if (hit.id==MAT_COPPER) base=vec3(.46,.21,.096);
	if (hit.id==MAT_DECK) base=vec3(.058,.092,.117);
	if (hit.id==MAT_SEAT) base=vec3(.036,.049,.063);
	if (hit.id==MAT_HELMET) base=vec3(.012,.032,.056);
	float scuffs=grain(uv*vec2(.13,1.3));
	float paint=.56+.32*scuffs+.23*grain(uv*.048);
	if (hit.id==MAT_DECK || hit.id==MAT_IRON || hit.id==MAT_HULL) {
		vec2 tile=hit.id==MAT_DECK ? uv*vec2(.89,.78):uv*vec2(1.6,2.6);
		float seam=grid(tile,.003);
		vec2 corner=abs(fract(tile+.5)-.5);
		float bolt=1.-smoothstep(.009,.015,length(corner-.042));
		paint*=1.-.74*seam-.86*bolt;
		float plate = grid(tile*vec2(1.,4.),.012);
		float vent = step(.302,corner.y)*step(corner.x,.32)*plate;
		paint*=1.-.65*vent;
		paint*=.88+.29*hash(floor(tile));
		paint+=.21*grid(tile+.007,.002);
	}
	if (hit.id==MAT_SEAT) paint*=.73+.27*smoothstep(.0,.058,abs(sin(uv.y*32.)));
	float fresnel=pow(max(0.,1.+dot(ray,n)),4.);
	float light=max(dot(n,pole),0.);
	if (direct && light>.001 && trace_ray(pos+n*.002,pole,true).id>=0) light*=.13;
	vec3 surf=base*paint;
	vec3 col=surf*(vec3(.122,.161,.19)+blue*(light*1.71+fresnel*.34));
	vec3 reflected=reflect(ray,n);
	// Iluminación lineal de las balizas suspendidas a ambos lados del puente.
	for (int i=0;i<2;i++){
		float s=i==0?-1.:1.;
		vec3 offset=vec3(s*4.13,2.56,clamp(pos.z,-4.5,3.6))-pos;
		float power=alarm()/(.64+dot(offset,offset)*.53);
		vec3 l=normalize(offset);
		col+=vec3(1.,.046,.018)*power*(surf*max(0.,dot(l,n))*1.66+.72*pow(max(0.,dot(l,reflected)),12.));
		vec3 rim=normalize(vec3(s*.65,.39,-.71));
		col+=blue*(.64*pow(max(0.,dot(rim,reflected)),61.)+.031*max(0.,dot(n,rim)));
		vec3 strip=vec3(s*1.37,.09,clamp(pos.z,-1.4,5.4))-pos;
		float grazing=pow(max(0.,dot(normalize(strip),reflected)),8.);
		col+=blue*(.09*surf+.16*grazing)/(.52+1.8*dot(strip,strip));
	}
	col+=blue*surf*.44/(.1+length(pos-vec3(0.,1.18,-.34)));
	if (hit.id==MAT_DECK) {
		float dist=length(vec2(abs(pos.x)-2.35,pos.z));
		col+=blue*.36*exp(-10.*abs(dist-.52));
		col+=blue*.17*exp(-13.*abs(abs(pos.x)-1.37));
		col*=.31+.69*smoothstep(.37,1.,dist);
		col*=.38+.62*smoothstep(.37,1.21,length(vec2(max(abs(pos.x)-.49,0.),pos.z+.57)));
	}
	return col;
}

vec3 radiance(vec3 origin,vec3 ray, out float distance_hit) {
	Hit hit=trace_ray(origin,ray,false);
	distance_hit=hit.t;
	if (hit.id<0) return horizon(ray);
	vec3 pos=origin+hit.t*ray;
	vec3 col=shade(hit,pos,ray,true);
	if (hit.id<MAT_STRIP && hit.id!=MAT_SEAT) {
		vec3 n=hit.normal;
		float fresnel=pow(max(0.,1.+dot(n,ray)),3.);
		float polish=.036+fresnel*.24;
		if (hit.id==MAT_DECK) {
			vec2 p=pos.xz;
			vec2 distortion=vec2(grain(p*vec2(.33,.054)),grain(p*.12))-.5;
			n=normalize(n+vec3(distortion.x,0.,distortion.y)*.024);
			polish=(.4+.31*fresnel)*(.32+.8*clouds(p*.041));
		}
		if (hit.id==MAT_HELMET) polish=.62+.36*fresnel;
		if (hit.id==MAT_COPPER) polish=.27;
		vec3 next_origin=pos+.003*hit.normal;
		vec3 next_ray=reflect(ray,n);
		Hit bounce=trace_ray(next_origin,next_ray,false);
		vec3 mirrored;
		if (bounce.id<0) {
			mirrored=horizon(next_ray);
		} else {
			mirrored=shade(bounce,next_origin+bounce.t*next_ray,next_ray,false);
		}
		col+=mirrored*polish;
	}
	return col;
}

vec3 atmosphere(vec3 eye, vec3 dir, float end) {
	float limit=min(end,10.);
	float accumulation=0.;
	float motes=0.;
	float red=0.;
	for (int i=0;i<12;i++) {
		float z=4.81-float(i)*.83;
		float t=(z-eye.z)/dir.z;
		if (t<0. || t>limit) continue;
		vec3 p=eye+t*dir;
		vec2 q=p.xy+vec2(.031,-.023)*seconds+float(i)*5.7;
		float mist=clouds(q*vec2(.005,.014)+p.z*.041);
		float wisp=smoothstep(.29,.81,mist);
		float shaft=exp(-abs(abs(p.x)+p.y*.27-3.64)*2.);
		float low=exp(-abs(p.y-.12)*2.49);
		accumulation+=wisp*(.002+low*.117+shaft*.008);
		float lamp=length(vec2(abs(p.x)-4.28,max(0.,abs(p.y-2.56)-.71)));
		red+=wisp*(.018*shaft+.21*exp(-lamp*2.9));
		float beam = exp(-11.*abs(abs(p.x)+p.y*.51-3.38-.32*z));
		accumulation+=wisp*.065*beam;
		float spill=exp(-3.2*abs(abs(p.x)-1.37))*exp(-3.1*abs(p.y-.22));
		accumulation+=spill*wisp*.11;
		vec2 xy=q*4.2;
		float seed=hash(floor(xy));
		vec2 d=fract(xy)-.48-.25*sin(vec2(seed*48.,seed*32.)+seconds*.18);
		float size=.00039+.0058*(1.-smoothstep(.01,2.,t));
		motes+=step(.89,seed)*exp(-dot(d,d)/size)*(.068+.73*seed)*min(1.,t);
	}
	return vec3(.36,.64,.86)*accumulation+ember*red*alarm()+vec3(.66,.86,1.)*motes;
}

void fragment() {
	vec2 screen=(UV*2.-1.)*vec2(1.77777778,-1.);
	vec3 ray=normalize(basis*vec3(screen*aperture,-1.));
	float travel;
	vec3 col=radiance(camera,ray,travel);
	col+=atmosphere(camera,ray,travel)*exposure;
	// Codificación HDR compacta para el resplandor del segundo pase.
	col=max(col,vec3(0.));
	COLOR=vec4(sqrt(col/(1.+col)),1.);
}
