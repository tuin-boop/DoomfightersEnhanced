// Only the 3D view passes through this shader.
vec3 dfTap(vec2 uv) { return texture(InputTexture,clamp(uv,vec2(0.0),vec2(1.0))).rgb; }
vec3 dfPSX(vec2 uv, vec2 res)
{
    // Integer-sized pixels keep the pattern regular during pans.
    float block = max(1.0, floor(res.y / 240.0 + 0.5));
    vec2 cell = floor(uv * res / block);
    vec3 rgb = dfTap((cell * block + floor(block * 0.5) + 0.5) / res);
    const int matrix4[16] = int[16](-4,0,-3,1, 2,-2,3,-1, -3,1,-4,0, 3,-1,2,-2);
    ivec2 id = ivec2(mod(cell,4.0));
    float bias = float(matrix4[id.x + id.y*4]) + 0.5;
    return clamp(floor((rgb * 255.0 + 4.0 + bias) / 8.0),0.0,31.0)/31.0;
}
vec3 dfPS2(vec2 uv, vec2 res)
{
    vec2 stepUV = vec2(1.0,1.0) / min(res.y,448.0) * vec2(res.y/res.x,1.0);
    vec2 dx = vec2(stepUV.x,0.0), dy = vec2(0.0,stepUV.y);
    vec3 base = dfTap(uv)*0.46 + (dfTap(uv-dx)+dfTap(uv+dx))*0.11
                + (dfTap(uv-dy)+dfTap(uv+dy))*0.16;
    vec3 halo = vec3(0.0);
    for(int i=0;i<4;i++) {
        vec2 shift = (i<2 ? dx : dy) * ((i%2==0) ? 1.0 : -1.0);
        halo += max(dfTap(uv+shift*2.0)-0.44,0.0)*0.085;
        halo += max(dfTap(uv+shift*4.0)-0.55,0.0)*0.045;
    }
    return base * vec3(1.035,1.01,0.985) + vec3(0.008,0.008,0.014) + halo;
}
vec3 dfCRT(vec2 uv, vec2 res)
{
    vec2 q=uv*2.0-1.0;
    vec2 curved=q*(1.0+0.026*q.yx*q.yx);
    vec2 st=curved*0.5+0.5;
    vec2 dx=vec2(0.75/res.x,0.0);
    vec3 beam=dfTap(st)*0.68+(dfTap(st-dx)+dfTap(st+dx))*0.16;
    float lines=min(240.0,floor(res.y/2.5));
    float scan=1.0-0.155*cos(st.y*lines*6.2831853);
    int column=int(mod(floor(uv.x*res.x),3.0));
    vec3 mask=vec3(0.965);
    mask[column]=1.07;
    float edge=1.0-smoothstep(0.993,1.0,max(abs(curved.x),abs(curved.y)));
    return beam*mask*scan*(1.105-0.079*dot(q,q))*edge;
}
void main()
{
    vec2 res=vec2(textureSize(InputTexture,0));
    vec3 rgb=uStyle==1 ? dfPSX(TexCoord,res) : uStyle==2 ? dfPS2(TexCoord,res) : dfCRT(TexCoord,res);
    FragColor=vec4(clamp(rgb,0.0,1.0),1.0);
}
