uniform sampler2D dust : filter_linear_mipmap, repeat_enable;
uniform float seconds;
const vec3 pole = vec3(.0,.208,-.978);
const vec3 blue = vec3(.31,.68,1.);
const vec3 ember = vec3(1.,.21,.042);

float hash(vec2 p) {
	vec3 k = fract(p.xyx*vec3(.1031,.103,.0973));
	k += dot(k,k.yzx+33.33);
	return fract((k.x+k.y)*k.z);
}

float grain(vec2 p) {
	return textureLod(dust,p,0.).r;
}

float clouds(vec2 p) {
	return .54*grain(p)+.27*grain(2.07*p.yx)+.13*grain(4.28*p)+.06*grain(8.66*p.yx);
}

float stars(vec2 p) {
	vec2 cell=floor(p);
	float seed=hash(cell);
	vec2 d=fract(p)-.15-.7*vec2(hash(cell+7.),hash(cell+11.));
	return pow(seed,31.)*exp(-dot(d,d)*68.);
}

// El cielo se evalúa también para los rayos que abandonan la nave tras rebotar.
vec3 horizon(vec3 ray) {
	vec2 p=vec2(ray.x,dot(ray,vec3(0.,.978,.208)))/max(.2,dot(ray,pole));
	if (dot(ray,pole)<.1) return vec3(.002,.005,.011);
	float r=max(length(p),.0001);
	float a=atan(p.y,p.x+.00001);
	float edge=r-.172;
	vec2 lensed=p*(1.-.026/(r*r));
	float gas=clouds(lensed*vec2(.123,.39)+.114);
	float star=stars(66.*lensed)+.26*stars(148.*lensed);
	vec3 sky=blue*(.002+pow(gas,6.)*.12+star*.84);
	// Plasma estriado. La estela de cobre atraviesa el borde de la corona fría.
	float orbit=grain(vec2(a*.036+seconds*.003,r*.13));
	float hot=pow(max(0.,sin(a+.62)),6.);
	vec2 flow=vec2(a*.139-seconds*.004,edge*2.2+.027*orbit);
	float wisps=clouds(flow);
	float threads=grain(flow*vec2(.62,4.37));
	float band=abs(edge+.005*(wisps-.5));
	float filament=exp(-abs(edge)*42.)*(.22+2.7*wisps*wisps)*(.24+threads);
	float flare=pow(.53+.47*cos(a-1.53),13.);
	vec3 corona=mix(blue,vec3(.93,.975,1.),flare);
	sky+=corona*(.21+.65*hot+flare*3.1)*(filament+2.8*exp(-band*460.));
	sky+=blue*exp(-abs(edge)*8.1)*(.038+.37*flare)*(.48+gas);
	float curve=p.y-.106*p.x+.019-.23*p.x*p.x;
	float width=.002+abs(p.x)*.044;
	float curls=clouds(vec2(p.x*.16-seconds*.009,curve*3.+sin(p.x*8.)*.021));
	float arc=exp(-abs(curve)/width)*pow(curls,2.)*smoothstep(-.45,.32,p.x);
	sky+=mix(ember,vec3(1.,.68,.32),exp(-abs(curve)*280.))*arc*4.;
	sky+=ember*exp(-abs(curve)*600.)*smoothstep(.13,.22,p.x)*3.2;
	// El disco interior apenas devuelve luz.
	return sky*smoothstep(-.002,.0004,edge)+blue*pow(clamp(1.+edge*23.,0.,1.),6.)*.018;
}
