shader_type spatial;
render_mode unshaded;
varying vec2 tile;

void vertex() {
	tile = VERTEX.xz;
}

void fragment() {
	vec2 p = tile;
	float t = TIME * 1.4;
	float ripple = sin(17.0*p.y + t + 2.0*sin(p.x*3.0 - t)) +
		0.53*sin(29.0*p.y + p.x*5.0 - t) + 0.4*sin(48.0*p.y + 2.0*t);
	vec2 delta = vec2(abs(p.x) - 3.34, mod(p.y, 6.0) - 3.0);
	delta += ripple * vec2(.37, .1);
	float glow = exp(-dot(delta, delta) * .63);
	float crest = smoothstep(.91, 1.93, ripple);
	vec3 blue = vec3(.022, .084, .115) + vec3(.12,.29,.28) * (.2 + crest*.37);
	ALBEDO = blue + vec3(.91,.42,.095) * glow * (.25 + crest*.83);
}
