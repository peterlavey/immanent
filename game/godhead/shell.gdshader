shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D pattern : source_color, filter_nearest, hint_default_white;
uniform vec4 paint : source_color;
uniform bool ally;
uniform bool tissue;

// El aliado tiene dos lóbulos arriba y una punta inferior más larga.
void vertex() {
	if (ally) {
		float crown = smoothstep(.32,1.,VERTEX.y);
		VERTEX.y += crown*(.32*sin(abs(VERTEX.x)*5.)-.19);
		VERTEX.y -= .16*smoothstep(.46,1.,-VERTEX.y);
	}
}

void fragment() {
	vec3 c = texture(pattern, UV).rgb * paint.rgb;
	vec3 n = normalize(NORMAL);
	float side = dot(n, normalize(vec3(-.6,.8,.38)));
	float rim = pow(1.-abs(dot(n,VIEW)),3.);
	float gold = smoothstep(.08,.35,c.r-c.b)*smoothstep(.5,.85,c.r);
	if(ally) {
		float v = max(c.r,c.b);
		c = mix(vec3(.24,.035,.32),vec3(1.,.68,.92),v*v)*smoothstep(.06,.29,v);
	} else if(tissue) {
		c *= vec3(.72,1.15,1.34);
	} else {
		c = mix(c,vec3(1.,.61,.08),gold);
	}
	vec3 light = vec3(.81,.8,.87)+.21*side;
	vec3 edge = mix(vec3(.21,.92,1.),vec3(1.,.49,.18),smoothstep(-.5,.4,-n.x));
	ALBEDO = floor((c*light+rim*edge*.54+gold*.07)*32.)/32.;
}
