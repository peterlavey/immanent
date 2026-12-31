shader_type spatial;
render_mode unshaded;
float hash(vec2 pos) {
	return fract(sin(dot(mod(pos,100.),vec2(45.54,123.45)))*2341.47);
}
float cloud(vec2 pos) {
	vec2 p = floor(pos);
	vec2 u = smoothstep(vec2(0.),vec2(1.),fract(pos));
	return mix(mix(hash(p),hash(p+vec2(1,0)),u.x),mix(hash(p+vec2(0,1)),hash(p+vec2(1.)),u.x),u.y);
}

void fragment() {
	vec2 p = (UV-.5)*vec2(40.,22.);
	vec2 pixel = floor(p*33.)/33.;
	float dust = cloud(pixel*.7)+.4*cloud(pixel*1.9)+.2*cloud(pixel*4.3);
	float band = exp(-.22*abs(p.y+1.5+.28*p.x+2.*dust));
	vec3 sky = vec3(.019,.026,.09)+vec3(.21,.18,.46)*band*dust;
	sky += vec3(.26,.20,.12)*step(.996,hash(floor(pixel*32.)))*(1.+hash(floor(pixel*32.)+.4));
	vec2 q = (p-vec2(-6.25,-1.05))*1.31;
	q = mat2(vec2(.96,.28),vec2(-.28,.96))*q;
	float ring = length(q*vec2(1.,5.5));
	float r = length(q);
	sky += vec3(.42,.24,.47)*exp(-2.*abs(r-2.63));
	if (r<2.63) {
		vec3 n = vec3(q/2.63,sqrt(1.-pow(r/2.63,2.)));
		float day = clamp(dot(n,normalize(vec3(.85,-.69,-.48))),0.,1.);
		float gas = .53+.29*sin(9.*q.y+3.*cloud(pixel))+.16*sin(q.y*36.);
		sky = mix(vec3(.06,.037,.16),vec3(1.,.56,.33),sqrt(day)*(.67+.39*gas));
		sky += pow(1.-n.z,3.)*vec3(.46,.56,.98);
		sky += vec3(.22,.21,.3)*pow(max(0.,n.x),2.);
	}
	if (ring>3.09 && ring<5.17 && (q.y>0. || r>2.63)) {
		float lines = .58+.16*cos(8.*ring)+.16*sin(37.*ring);
		if (ring>4.39 && ring<4.58) lines *= .18;
		sky = mix(sky,vec3(1.,.68,.47),lines*.94);
	}
	ALBEDO = sky;
}
