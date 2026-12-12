shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
varying float seed;
void vertex(){
	seed=MODEL_MATRIX[3].x*.37;
	MODELVIEW_MATRIX=VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
float hash(vec2 p){return fract(sin(dot(p,vec2(33.42,71.19)))*13453.17);}
float noise(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void fragment(){
	vec2 uv=UV;
	vec2 coord=uv*vec2(6.,9.)+vec2(seed,TIME*.3);
	float f=noise(coord)*.58+noise(coord*2.7)*.29+noise(coord*5.5)*.13;
	float body=abs(uv.x-.35-.24*uv.y+f*.23-.1);
	float a=1.-smoothstep(.0,.45-.31*uv.y,body);
	ALBEDO=mix(vec3(.16,.12,.16),vec3(.69,.46,.36),f);
	ALPHA=a*smoothstep(.0,.43,uv.y)*(1.-smoothstep(.87,1.,uv.y))*(.2+.65*f);
}
