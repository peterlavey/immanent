shader_type spatial;
render_mode unshaded;
uniform float clock;

float spark(vec2 p) {
	return fract(sin(dot(floor(p),vec2(43.2,31.7)))*1773.);
}

void fragment() {
	vec2 p = (UV-.5)*vec2(40.,-22.);
	float x = p.x, y = p.y;
	vec3 c = mix(vec3(.12,.08,.23),vec3(.07,.34,.45),smoothstep(-5.,5.,x+y));
	c += vec3(.2,.34,.37)*exp(-.19*abs(y-2.-.32*x));
	// Cavidades excavadas a ambos lados de la corriente.
	for(int i=0;i<4;i++){
		float k = float(i);
		float u = abs(x+.55*y)-3.-2.3*k;
		float v = mod(y+.26*abs(x)+k*1.33,3.8)-1.9;
		float r = length(vec2((u-3.)*.48,v));
		if(u>0. && r<1.84){
			float edge = smoothstep(1.54,1.84,r);
			vec3 rock = mix(vec3(.14,.12,.23),vec3(.68,.49,.44),edge);
			float fire = exp(-2.3*r)*(1.+.14*sin(clock*2.+k));
			rock += vec3(1.,.49,.08)*(fire*2.9+.28*exp(-9.*abs(r-.86)));
			c = mix(c,rock,.54+.11*k);
		}
	}
	for(int i=0;i<2;i++){
		float s = float(i)*2.-1.;
		float d = y-1.85-.22*x-1.26*sin(.51*x+.54*s);
		float dust = spark(vec2(x*13.-s*clock*23.,d*18.));
		vec3 tint = i==0 ? vec3(.02,.89,.87) : vec3(1.,.27,.25);
		c += tint*(.39*exp(-1.9*abs(d))+.61*exp(-15.*abs(d))+.43*step(.89,dust)*exp(-4.*abs(d)));
	}
	// Fuego cruzado por encima del refugio. El impacto se extingue en la roca.
	for(int i=0;i<2;i++){
		float s = float(i)*2.-1.;
		float t = mod(clock+float(i)*1.25,7.);
		float dx = x*s-7.+max(0.,1.25-t)*13.;
		float dy = y-2.5+.14*x*s;
		vec3 flash = i==0 ? vec3(1.,.26,.09) : vec3(.26,.78,1.);
		float age = max(0.,t-1.25);
		vec2 debris = vec2(dx,dy+age*age*2.);
		float radius = length(debris);
		float ray = floor(atan(debris.y,debris.x+.001)*9.);
		float shell = abs(radius-age*(1.+spark(vec2(ray,s))*3.));
		c += flash*step(1.25,t)*exp(-shell*21.-age*2.3)*1.65;
		c += flash*(exp(-abs(dy)*23.-abs(dx)*1.2)*step(t,1.25)*2.+exp(-length(vec2(dx,dy))*1.4-abs(t-1.25)*5.)*2.);
	}
	ALBEDO = floor(c*32.)/32.;
}
