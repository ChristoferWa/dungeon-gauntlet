shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D fabric : source_color, filter_linear_mipmap;
uniform sampler2D heraldry : source_color, filter_linear_mipmap;
uniform float fury = 0.0;
uniform float fade = 0.0;

void fragment(){
	float grain = texture(brush,UV * .73).r;
	if (grain < fade) discard;
	float plate = UV2.x;
	float edge = pow(1.0 - clamp(dot(NORMAL,VIEW),0.0,1.0),3.0);
	vec3 tint = COLOR.rgb * (.86 + grain * .26);
	float tile = round(UV2.y) - 1.;
	if (tile >= 0.) {
		float local = mod(tile,9.);
		vec2 cell = vec2(mod(local,3.),floor(local/3.));
		bool emblem = tile>=9. || tile==3.;
		vec2 coord = emblem ? clamp(UV,.02,.98) : fract(UV*1.35+.44);
		vec2 atlas = (cell+mix(vec2(.016),vec2(.984),coord))/3.;
		if (tile>=9.) {
			tint = mix(tint,texture(heraldry,atlas).rgb,.91);
		} else {
			vec3 ink = texture(fabric,atlas).rgb;
			tint = mix(tint,ink * (tile==3. ? vec3(1.0) : .52+.64*tint),
				tile==3. ? .98 : (tile==5. ? .54 : .69));
		}
	}
	ALBEDO = tint;
	METALLIC = plate*.36;
	ROUGHNESS = mix(.86,.31,plate)+.13*(grain-.5);
	SPECULAR = .32;
	EMISSION = tint*(.105+(1.0-COLOR.a)*(1.55+.36*sin(TIME*3.0)))
		+ edge*plate*vec3(.18,.22,.26) + fury*(edge+.12)*vec3(1.,.23,.036);
}
