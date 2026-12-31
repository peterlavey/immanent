shader_type spatial;
render_mode unshaded;

void fragment() {
	vec2 p = (UV-.5)*vec2(24.,18.)+vec2(0.,2.);
	float r = length(p*vec2(1.,1.05));
	vec2 cell = abs(fract(p/1.4)-.5);
	float edge = max(cell.x,cell.y);
	float tile = step(edge,.487);
	float lip = step(.477,edge);
	vec3 steel = vec3(.095,.134,.212)*(.43+.57*tile+.25*lip);
	steel += vec3(.06,.23,.25)*exp(-.39*(abs(p.x)+p.y*p.y*.24));
	steel += vec3(.19,.08,.03)*exp(-1.6*abs(abs(p.x)-3.95)-.14*p.y*p.y);
	steel += vec3(.17,.25,.29)*exp(-9.*abs(r-2.64));
	steel += vec3(.04,.24,.26)*exp(-2.*abs(p.y-1.1))*step(abs(p.x),2.24);
	steel *= 1.-.41*smoothstep(4.5,8.,r);
	if (min(abs(fract(p.x/1.4)-.5),abs(fract(p.y/1.4)-.5))>.436 && edge<.46) steel *= .32;
	float angle = atan(p.y,p.x+.001);
	float outer = abs(r-5.62);
	if (outer<.37 || abs(r-2.64)<.15) steel *= .37;
	if (abs(outer-.28)<.021 || abs(r-2.79)<.024) steel += vec3(.35,.39,.45);
	if (outer<.081 && fract(angle*9.55)<.72) steel = vec3(.97,.53,.24);
	if (abs(r-2.64)<.045 || (abs(abs(p.x)-1.12)<.044 && p.y>2.73)) steel = vec3(.39,.82,.84);
	if (abs(p.x)<1.04 && p.y>2.8) {
		steel *= .61;
		float chevron = fract((p.y-abs(p.x)*.45)*1.45);
		if (chevron<.115 && abs(p.x)<.36 && p.y<4.98) steel += vec3(.31,.44,.47);
	}
	ALBEDO = steel;
}
