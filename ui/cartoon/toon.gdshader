shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float fade = 0.;
void fragment() {
 float l=dot(NORMAL,normalize(vec3(-.6,.8,.55)));
 float lit=.56+.32*smoothstep(-.06,.02,l)+.32*smoothstep(.54,.65,l);
 ALBEDO=COLOR.rgb*lit+pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),4.)*vec3(.11,.18,.3);
 ALPHA=1.-fade;
}
