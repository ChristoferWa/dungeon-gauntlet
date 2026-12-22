shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform float fade = 0.0;
void fragment(){
	float grain = texture(brush,UV).r;
	if (grain < fade) discard;
	vec3 tint = COLOR.rgb * (.76 + grain * .46);
	ALBEDO = tint;
	EMISSION = tint * (0.18 + (1.0-COLOR.a)*(1.6+.45*sin(TIME*4.0)));
}
