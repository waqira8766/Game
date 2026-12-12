shader_type sky;
void sky() {
	vec3 d=EYEDIR;
	float sun=distance(d,normalize(vec3(0.38,0.19,-1.0)));
	vec3 c=mix(vec3(1.,.72,.51),vec3(.16,.38,.55),smoothstep(.0,.68,d.y));
	c+=vec3(.45,.31,.12)*exp(-sun*4.)+vec3(1.,.95,.68)*(1.-smoothstep(.047,.051,sun));
	COLOR=c;
}
