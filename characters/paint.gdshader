shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform float fade = 0.0;

void fragment(){
	float grain = texture(brush,UV * .73).r;
	if (grain < fade) discard;
	float plate = UV2.x;
	float edge = pow(1.0 - clamp(dot(NORMAL,VIEW),0.0,1.0),3.0);
	vec3 tint = COLOR.rgb * (.86 + grain * .26);
	ALBEDO = tint;
	METALLIC = plate*.36;
	ROUGHNESS = mix(.86,.31,plate)+.13*(grain-.5);
	SPECULAR = .32;
	EMISSION = tint*(.105+(1.0-COLOR.a)*(1.55+.36*sin(TIME*3.0)))
		+ edge*plate*vec3(.18,.22,.26);
}
