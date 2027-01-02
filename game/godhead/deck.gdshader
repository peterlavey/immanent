shader_type spatial;
render_mode unshaded;
uniform float clock;
uniform vec2 hero;
uniform vec2 ally;
float shadow(vec2 offset){
	return 1.-smoothstep(.16,.94,length(offset*vec2(1.,.82)));
}
void fragment(){
	vec2 p = (UV-.5)*vec2(24.,18.)+vec2(0.,2.);
	float x = abs(p.x);
	float r = length(vec2(x*.88,p.y+.6))+.13*sin(x*2.+p.y*.81);
	float fold = fract(r*.87);
	vec3 c = mix(vec3(.065,.05,.14),vec3(.24,.21,.34),fold*.84);
	c += vec3(.09,.49,.53)*exp(-.31*x-.33*abs(p.y-1.));
	c += vec3(.81,.25,.06)*exp(-1.45*abs(x-4.)-.32*abs(p.y));
	float line = abs(r-4.76);
	c += vec3(.94,.44,.11)*(.74*exp(-38.*line)+.26*exp(-5.*line));
	float vein = abs(x-2.96-.51*sin(p.y*.9));
	c += vec3(.12,.69,.76)*exp(-31.*vein)*(.65+.34*sin(p.y*3.+clock*3.));
	c *= 1.-.86*max(shadow(p-hero),shadow(p-ally));
	ALBEDO = floor(c*32.)/32.;
}
