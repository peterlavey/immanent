shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec2 resolution;
uniform vec2 curvature;

void fragment() {
	// Misma proyección que en board_pointer(). El centro de cada lado queda visible.
	vec2 p = UV * 2.0 - 1.0;
	vec2 source = p * (1.006 + curvature * p.yx * p.yx);
	vec2 pixel = (source + 1.0) * 0.5 * resolution;
	vec2 edge = (1.0 - abs(source)) * resolution * 0.5;
	vec2 corner = max(12.0 - edge, vec2(0.0));
	float glass = smoothstep(-0.5, 0.5, 12.0 - length(corner));

	// UV pertenece a la colonia. SCREEN_UV también incluye las bandas de la ventana.
	vec2 span = SCREEN_PIXEL_SIZE / fwidth(UV);
	vec2 sample_uv = (floor(pixel) + 0.5) / resolution;
	vec3 ink = texture(screen, SCREEN_UV + (sample_uv - UV) * span).rgb;

	// Atenuar la trama cuando la ventana no tiene dos muestras por píxel.
	vec2 strength = 1.0 - smoothstep(vec2(0.5), vec2(0.92), fwidth(pixel));
	vec2 grid = sin(6.2831853 * pixel) * strength;
	float beam = 1.02 + 0.105 * grid.y + 0.045 * grid.x;
	float rim = dot(p*p, p*p);
	vec3 light = ink * beam * (1.0 - 0.135 * rim);
	light += vec3(0.022, 0.033, 0.045) * smoothstep(0.77, 1.0, -p.y) * (1.0 - p.x*p.x);
	COLOR = vec4(light * glass, 1.0);
}
