shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

// La luz principal, las sombras angulares y la trama están dibujadas en la
// malla. En el puente solo se añaden el contraluz y los reflejos del entorno.
uniform sampler2D palette : source_color, filter_nearest_mipmap, repeat_disable;
uniform float alarm;
uniform float blink;
uniform vec2 toss;

void vertex() {
	if (abs(UV2.x-1.) < .25) {
		VERTEX.xy += toss*UV2.y;
	}
}

void fragment() {
	vec3 ink = texture(palette, UV).rgb;
	float finish = UV2.x;
	vec3 n = normalize(NORMAL);
	if (!FRONT_FACING) n = -n;
	float rim = abs(dot(n, VIEW));
	vec3 edge = n.x<0. ? vec3(.96,.91,.83) : vec3(.61,.72,.83);
	// Al cruzar el eclipse cambia el filo, sin gradientes sobre los planos.
	float glint = 1.-step(.115,rim);
	float metal = step(2.5,finish);
	vec3 col = ink;
	if (abs(finish-2.)<.25) {
		col = mix(vec3(.015,.009,.024),vec3(.77,.46,.98),1.-blink);
	} else {
		float amount = (.17+.29*metal)*step(.09,ink.r);
		if (abs(finish-1.)<.25) amount = .21;
		col = mix(ink,edge,amount*glint);
		col += alarm*vec3(.10,.027,.008)*metal*step(.6,n.x)*step(.17,ink.r);
	}
	ALBEDO = col;
}
