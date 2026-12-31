shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 paint : source_color;
uniform float emission;
varying vec3 shade;

// Luz fría de la pantalla y contraluz de cobre, interpoladas por vértice.
void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	vec3 n = normalize(MODEL_NORMAL_MATRIX*NORMAL);
	vec3 lamp = vec3(0.,3.,.8)-p;
	float monitor = max(.0,dot(n,normalize(lamp)))/(1.+.12*dot(lamp,lamp));
	float skylight = max(.0,dot(n,normalize(vec3(.6,1.,-.33))));
	float gold = max(.0,dot(n,normalize(vec3(-1.,.3,-.5))));
	float rim = pow(max(0.,1.-abs(dot(n,normalize(CAMERA_POSITION_WORLD-p)))),3.);
	shade = vec3(.37,.42,.60)+skylight*vec3(.62,.72,.82)+gold*vec3(.8,.37,.13);
	shade += vec3(.19,.97,1.)*monitor*1.28 + vec3(.11,.33,.49)*rim;
}

void fragment() {
	// Ligeras bandas de color como en las superficies de 16 bits.
	vec3 metal = floor(paint.rgb*shade*32.+.5)/32.;
	ALBEDO = mix(metal,paint.rgb,emission);
}
