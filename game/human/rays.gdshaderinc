// Cada fila tiene dos esquinas del volumen y, en las hojas, centro, radios y giro.
uniform sampler2D geometry : filter_nearest, repeat_disable;
struct Hit {
	float t;
	int id;
	vec3 normal;
	vec3 local;
	vec3 extent;
};

vec3 turn(vec3 v, vec4 q) {
	return v+2.*cross(q.xyz,cross(q.xyz,v)+q.w*v);
}

vec2 slab(vec3 delta, vec3 radius, vec3 inv) {
	vec3 b = delta*inv;
	vec3 r = radius*abs(inv);
	vec3 low = b-r, high = b+r;
	return vec2(max(low.x,max(low.y,low.z)),min(high.x,min(high.y,high.z)));
}

float object_hit(vec3 eye, vec3 dir, vec3 r, int shape, out vec3 normal) {
	normal = vec3(0.);
	if (shape==0) {
		vec2 range_t = slab(-eye,r,1./(dir+vec3(1e-8)));
		if (range_t.x>range_t.y || range_t.x<.0004) return -1.;
		vec3 point = eye+dir*range_t.x;
		float bevel = min(.019,.28*min(r.x,min(r.y,r.z)));
		normal = normalize(sign(point)*max(abs(point)-r+bevel,vec3(0.)));
		return range_t.x;
	}
	vec3 v = dir/r, p = eye/r;
	if (shape==2) {
		p.y = 0.;
		v.y = 0.;
	}
	float a = dot(v,v), b = dot(p,v), c = dot(p,p)-1.;
	float disc = b*b-a*c;
	if (disc<0.) return -1.;
	float t = (-b-sqrt(disc))/max(a,1e-9);
	if (shape==2) {
		float cap = (-sign(dir.y)*r.y-eye.y)/(dir.y+1e-9);
		if (cap>t) {
			vec2 end = eye.xz+dir.xz*cap;
			if (dot(end,end)>r.x*r.x) return -1.;
			normal.y = -sign(dir.y);
			return cap;
		}
		if (abs(eye.y+dir.y*t)>r.y) return -1.;
	}
	normal = normalize((p+t*v)/r);
	return t;
}

Hit trace_ray(vec3 eye, vec3 dir, bool shadow) {
	Hit closest = Hit(100.,-1,vec3(0.),vec3(0.),vec3(1.));
	int count = textureSize(geometry,0).y;
	vec3 inv = 1./(dir+vec3(1e-8));
	int i=0;
	while (i<count) {
		vec4 lo = texelFetch(geometry,ivec2(0,i),0);
		vec4 hi = texelFetch(geometry,ivec2(1,i),0);
		vec2 gate = slab((hi.xyz+lo.xyz)*.5-eye,(hi.xyz-lo.xyz)*.5+.0001,inv);
		if (max(gate.x,0.)>min(gate.y,closest.t)) {
			i=max(i+1,int(lo.w));
			continue;
		}
		if (hi.w>.5) {
			vec4 obj = texelFetch(geometry,ivec2(2,i),0);
			vec4 size = texelFetch(geometry,ivec2(3,i),0);
			vec4 q = texelFetch(geometry,ivec2(4,i),0);
			vec4 iq = vec4(-q.xyz,q.w);
			vec3 origin = turn(eye-obj.xyz,iq);
			vec3 ray = turn(dir,iq);
			vec3 normal;
			float t = object_hit(origin,ray,size.xyz,int(size.w),normal);
			if (t>.0004 && t<closest.t) {
				closest = Hit(t,int(obj.w),turn(normal,q),origin+t*ray,size.xyz);
				if (shadow) break;
			}
		}
		i++;
	}
	return closest;
}
