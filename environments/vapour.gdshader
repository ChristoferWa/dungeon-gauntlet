shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec4 tint : source_color;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;

void fragment() {
	vec2 uv = UV * vec2(.75,1.08);
	uv.y += .058*sin(10.0*UV.x+TIME*.23)+.041*sin(UV.x*18.-TIME*.18);
	float haze = texture(clouds,uv + vec2(TIME*.024,0.)).r;
	haze += .46*texture(clouds,2.1*uv - vec2(TIME*.013,TIME*.016)).r;
	float band = 1.0-smoothstep(.04,.5,abs(UV.y-.5));
	ALBEDO = tint.rgb;
	ALPHA = tint.a * band * smoothstep(.47,1.14,haze);
}
