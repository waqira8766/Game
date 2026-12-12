shader_type spatial;
uniform sampler2D ripples : source_color, repeat_enable, filter_linear_mipmap;

void fragment() {
	vec2 p = UV * vec2(26., 92.);
	float a = texture(ripples,p + TIME * vec2(.021,.055)).r;
	float b = texture(ripples,p.yx * vec2(.8, .44) - TIME * vec2(.05,.024)).r;
	float f = pow(1.0 - clamp(dot(NORMAL,VIEW),0.,1.), 3.);
	ALBEDO = mix(vec3(.015,.16,.19),vec3(.46,.51,.5),f*.77) * (.44+.82*a*b);
	ROUGHNESS = .25;
	NORMAL_MAP = vec3(.5+.18*(a-b), .5+.14*(a+b-1.2),1.);
	EMISSION = vec3(.98,.64,.31)*smoothstep(.68,.89,a*b)*f;
}
