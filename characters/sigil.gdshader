shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform bool fire;
uniform float opacity = 1.;
void fragment(){
	vec2 p = UV*2.-1.;
	float r = length(p);
	float a = atan(p.y,p.x)+TIME*(fire ? .8 : 2.);
	float spark = pow(abs(cos(a*9.)),18.);
	float crest = .69+.09*sin(5.*a+r*4.)+.025*sin(10.*a);
	float arcs = pow(.5+.5*cos(a*5.+r*7.),2.);
	float v = .45*exp(-9.*abs(r-.65)) + .8*exp(-140.*abs(r-.84))
		+ spark*exp(-12.*abs(r-.78)) + arcs*exp(-40.*abs(r-crest))
		+ .7*exp(-100.*abs(r-.55));
	ALBEDO = fire ? mix(vec3(1.,.026,.018),vec3(1.,.81,.16),v) :
		mix(vec3(.12,.22,1.),vec3(.31,1.,1.),v);
	ALPHA = opacity*v*(1.-smoothstep(.93,1.,r));
}
