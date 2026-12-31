shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D room : source_color, filter_nearest, repeat_disable;
uniform sampler2D colony : source_color, filter_linear, repeat_disable;
uniform float distance_out;
uniform bool inward;
uniform vec2 origin;
uniform vec2 center;
const vec2 aspect = vec2(1.7777778, 1.0);

vec2 rotate(vec2 v, float a) {
	return mat2(vec2(cos(a), sin(a)),vec2(-sin(a),cos(a))) * v;
}

float hash(float n) {
	return fract(sin(n*19.47)*374.97);
}

vec3 prism(float phase) {
	return 0.55 + 0.45*cos(phase + vec3(0., 4.2, 2.1));
}

// La imagen de alta resolución y su proyección coinciden antes de mover la cámara.
vec3 source(vec2 uv, float reveal) {
	uv = 1.0-abs(mod(uv,2.0)-1.0);
	return mix(texture(colony,uv).rgb,texture(room,uv).rgb,reveal);
}

vec3 travel(vec2 coord, float d) {
	float t = inward ? 1.-d : d;
	float strength = smoothstep(.0,.43,t)*(1.-smoothstep(.49,.96,t));
	float reveal = smoothstep(.06,.21,d);
	vec2 focus = mix(origin,center,smoothstep(.06,.36,d));
	vec2 p = (coord-focus)*aspect;
	float radius = length(p);
	vec2 dir = p/max(radius,.0001);
	float a = atan(dir.y,dir.x+.00001);
	float spin = inward ? -1. : 1.;
	float wave = radius-t*2.45;
	float front = exp(-42.*wave*wave);
	float ripple = sin(wave*41.)*front*smoothstep(0.,.09,t);
	float twist = strength*(.13*sin(7.*radius-9.*t)+.55*radius*radius);
	float depth = log(max(.01,radius));
	float phase = spin*depth*14.0 + t*32.0;
	float edge = smoothstep(.10,.85,radius);
	float shear = .040*ripple + strength*(.057*sin(phase*.66)*edge-.18*radius);
	vec2 ray = rotate(dir,spin*twist);
	vec2 uv = focus+ray*(radius+shear)/aspect;
	vec2 split = ray/aspect*(strength*(.004+.021*radius)+.008*front);
	vec3 col = source(uv,reveal);
	col.r = source(uv+split,reveal).r;
	col.b = source(uv-split,reveal).b;
	// Ecos radiales de la imagen de origen, plegados sobre el contorno del tubo.
	float tunnel = strength*strength*edge;
	vec3 echoes = vec3(0.);
	for (int i=1; i<=5; i++) {
		float k = float(i)*.2;
		vec2 sample_at = focus + rotate(ray,spin*k*.25*strength)*radius*(1.+k*1.15)/aspect;
		echoes += source(sample_at,reveal)*prism(k*5.+a+phase*.18)*.51;
	}
	col = mix(col,echoes,tunnel*.81);
	float fold = a*6.+spin*depth*3.0-t*5.;
	float flutes = sin(fold)+.5*cos(fold*2.-phase*.31);
	float arc = phase+flutes*2.4;
	float line = .014/(.025+abs(sin(arc*.49)));
	vec3 spectrum = prism(phase*.31+flutes+spin*a*2.);
	float corona = exp(-9.*abs(radius-.55-.04*flutes));
	col += spectrum*tunnel*(line+.18+.61*corona);
	col += prism(3.+a*.7+wave*7.)*front*strength*(.66+.32*sin(wave*81.));
	// Hilos de luz de longitudes distintas que cruzan el campo en la dirección del viaje.
	float sector = floor((a+3.142)*103.);
	float tail = fract(hash(sector)*6.+depth*.42+spin*t*2.7);
	float streaks = pow(tail,10.)*pow(hash(sector+142.),3.);
	col += (spectrum+.35)*streaks*strength*edge*2.2;
	return col;
}

void fragment() {
	float d = distance_out;
	vec3 col;
	if (d >= .9999) {
		col = texture(room,UV).rgb;
	} else {
		col = travel(UV,d);
	}
	// Reflejo difuso de los indicadores. Desaparece al acercarse al vidrio.
	if (d>.68) {
		vec3 glow = vec3(0.);
		for (int i=0; i<12; i++) {
			float k = float(i);
			vec2 uv = UV+rotate(vec2(.002+k*.00155,0.),2.4*k)/aspect;
			glow += max(vec3(0.),texture(room,uv).rgb-.47);
		}
		vec2 pos = UV*2.-1.;
		vec3 lab = (col+glow*.055)*(1.-.16*dot(pos,pos));
		col = mix(col,lab,smoothstep(.68,.98,d));
	}
	COLOR = vec4(col,1.);
}
