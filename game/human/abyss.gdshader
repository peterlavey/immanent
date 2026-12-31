shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D lab : source_color, repeat_disable, filter_linear;
uniform sampler2D view : source_color, repeat_disable, filter_linear;
uniform float extent;
uniform float zoom_start;
uniform float clock;
uniform bool back;
uniform vec2 portal;

const vec2 aspect=vec2(1.77777778,1.);
float hash(vec2 p) {
	vec3 v=fract(p.xyx*vec3(.1031,.103,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

vec3 linear_light(vec3 s) {
	return s*s/max(vec3(.001),1.-s*s);
}

vec3 decode(vec2 uv) {
	return linear_light(texture(view,uv).rgb);
}

// Suavizar a lo largo del borde antes de expandir la luz de los neones.
vec3 antialias(vec2 uv) {
	vec2 px=1./vec2(textureSize(view,0));
	vec3 luma=vec3(.299,.587,.114);
	vec3 center=texture(view,uv).rgb;
	float nw=dot(texture(view,uv-px).rgb,luma);
	float ne=dot(texture(view,uv+px*vec2(1.,-1.)).rgb,luma);
	float sw=dot(texture(view,uv+px*vec2(-1.,1.)).rgb,luma);
	float se=dot(texture(view,uv+px).rgb,luma);
	float low=min(min(nw,ne),min(sw,se));
	float high=max(max(nw,ne),max(sw,se));
	if (high-low<max(.028,high*.09)) return linear_light(center);
	vec2 axis=vec2(sw+se-nw-ne,nw+sw-ne-se);
	float bias=max((nw+ne+sw+se)*.03125,.008);
	vec2 span=px*clamp(axis/(min(abs(axis.x),abs(axis.y))+bias),vec2(-6.),vec2(6.));
	vec3 a=.5*(texture(view,uv-span/6.).rgb+texture(view,uv+span/6.).rgb);
	vec3 b=.5*a+.25*(texture(view,uv-.5*span).rgb+texture(view,uv+.5*span).rgb);
	float mid=dot(b,luma);
	return linear_light(mix(center,(mid<low || mid>high)?a:b,.81));
}

vec3 photographic(vec2 uv) {
	vec3 col=antialias(uv);
	vec3 glow=vec3(0.);
	for (int j=1;j<=24;j++) {
		float k=float(j);
		float radius=.001+.00012*k*k;
		vec2 offset=vec2(cos(2.4*k),sin(2.4*k))*radius/aspect;
		glow+=min(vec3(3.),max(vec3(.0),decode(uv+offset)-.32));
	}
	vec2 p=uv-.5;
	col+=glow*.019;
	// Destellos horizontales de la óptica al mirar las tiras de neón.
	for (int i=-8;i<=8;i++) {
		float k=float(i);
		vec3 light=decode(uv+vec2(k*.007,0.));
		col+=clamp(light-.72,vec3(0.),vec3(3.))*.014*exp(-abs(k)*.21);
	}
	col*=1.03-smoothstep(.12,.66,length(p))*.82;
	col=col*(1.+col*.16)/(1.+col);
	col=pow(max(vec3(0.),col),vec3(.85));
	return col+.012*(hash(floor(uv*vec2(1920.,1080.))+fract(clock))-.5);
}


// El pulso queda anclado a los anillos de Nadir en el laboratorio.
// Antes de revelar el bisel, ambos planos ya muestran el mismo fotograma.
vec3 pulse(vec2 uv, float phase) {
	vec2 p=(uv-portal)*aspect;
	float r=length(p);
	vec2 dir=p/max(.00001,r);
	float a=atan(p.y,p.x+.0001);
	float strength=smoothstep(0.,.39,phase)*(1.-smoothstep(.43,.97,phase));
	float wave=r-1.68*phase;
	float crest=exp(-wave*wave*27.);
	float field=exp(-r*6.3);
	float refraction=strength*(.097*field+.019*crest*sin(wave*36.));
	float twist=strength*(.89*field+.026*crest);
	vec2 bent=cos(twist)*dir+sin(twist)*vec2(-dir.y,dir.x);
	vec2 at=portal+bent*(r-refraction)/aspect;
	vec2 fringe=dir*strength*(.003+.009*crest)/aspect;
	vec3 col=texture(lab,at).rgb;
	col.r=texture(lab,at+fringe).r;
	col.b=texture(lab,at-fringe).b;
	vec3 cold=vec3(.4,.69,.97);
	vec3 tint=mix(cold,vec3(1.,.27,.068),smoothstep(.44,.86,cos(a+.12)));
	float intensity=dot(col,vec3(.23,.68,.09));
	col=mix(col,cold*intensity,strength*.52);
	float front=r-(.034+.063*strength);
	float fragments=hash(vec2(floor(a*57.),.5));
	float flare=exp(-abs(front)*165.);
	col*=1.-strength*(1.-smoothstep(-.008,0.,front));
	col+=tint*strength*(flare*(.59+fragments)+.22*exp(-abs(front)*29.));
	col+=cold*strength*crest*pow(.5+.5*cos(wave*74.),6.)*.14;
	return col;
}

// Durante el zoom se apagan los laterales. El cristal y sus cuatro bordes
// conservan su forma, incluso cuando el sonido cae casi al silencio.
vec3 edges(vec2 uv, vec3 col) {
	float amount=smoothstep(zoom_start,.51,extent)*(1.-smoothstep(.53,.88,extent));
	vec2 p=(uv-.5)*2.;
	float edge=smoothstep(.66,1.09,max(abs(p.x),abs(p.y)));
	float a=atan(p.y,p.x*aspect.x+.0001);
	float r=length(p*aspect);
	float t=back?1.-extent:extent;
	float seed=hash(vec2(floor(a*208.),71.));
	float tail=fract(log(max(.01,r))*.65+seed+t*2.88);
	float streak=pow(tail,9.)*pow(seed,3.);
	vec3 tint=mix(vec3(.31,.63,1.),vec3(1.,.24,.068),smoothstep(.42,.93,cos(a+.12)));
	return col*(1.-.74*amount*edge)+tint*amount*edge*streak*.87;
}

void fragment() {
	vec3 col;
	if (extent<zoom_start) {
		float phase=extent/zoom_start;
		col=pulse(UV,phase);
		if (phase>.71) col=mix(col,photographic(UV),smoothstep(.71,1.,phase));
	} else {
		col=photographic(UV);
		if (extent<.88) col=edges(UV,col);
	}
	COLOR=vec4(col,1.);
}
