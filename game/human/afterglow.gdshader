shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
void fragment() {
	float d = abs(UV.y*2.-1.);
	float a = pow(1.-UV.x,1.45);
	float core = exp(-d*d*230.);
	float halo = exp(-d*d*6.);
	ALBEDO = vec3(.47,.33,1.)*core+vec3(.18,.058,.58)*halo;
	ALPHA = a*COLOR.a;
}
