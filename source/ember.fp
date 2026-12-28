// Turn the outer flame tongues in discrete pixel steps, keeping the core sharp.
vec4 ProcessTexel()
{
    vec2 uv=vTexCoord.st;
    vec2 p=floor(uv*48.)-23.5;
    float tick=floor(timer*20.)*.45;
    float a=atan(p.y,p.x);
    float d=length(p);
    float flicker=sin(5.*a-.26*d+tick)+.5*sin(a*8.+tick*2.);
    vec2 shift=floor(.5+vec2(-p.y,p.x)*.084*flicker*smoothstep(7.,19.,d));
    vec4 c=getTexel(uv+shift/48.);
    float spark=pow(max(0.,cos(3.*a-.43*d+tick)),6.);
    c.rgb+=vec3(.11,.40,.16)*spark*smoothstep(4.,14.,d);
    return c;
}
