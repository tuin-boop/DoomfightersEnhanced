float hashStroke(float n) { return fract(sin(n*37.31+2.3)*43758.54); }
float strokes(vec2 v, float r, float sectors, float phase)
{
    float angle=(atan(v.y,v.x)/6.2831853+0.5)*sectors;
    float n=floor(angle);
    float h=hashStroke(n+phase);
    float reach=.37+.52*h;
    float w=(.05+.31*hashStroke(n+87.))*smoothstep(reach,reach+.48,r);
    return (1.-smoothstep(w,w+.025,abs(fract(angle)-.5)))*smoothstep(reach,reach+.13,r);
}
// A curved blade with a tapered white edge, crimson glow and broken parallel cuts.
vec3 bladeStroke(vec2 p,float slope,float age)
{
    float along=p.x+slope*p.y;
    float d=p.y-slope*p.x+.055*along*along-.08;
    float tip=1.-smoothstep(.15,1.96,abs(along));
    float sweep=smoothstep(-.4,.15,age*.97+1.-along);
    float width=.004+.029*tip;
    float core=1.-smoothstep(width*.18,width*.48,abs(d));
    float rim=1.-smoothstep(width,width+.009,abs(d));
    float echo=exp(-abs(d-.078+.026*along)*185.)*step(.23,hashStroke(floor(along*19.)));
    vec3 scar=vec3(1.,.008,.033)*(rim+.7*echo+.88*exp(-abs(d)*17.));
    return (scar+vec3(.8,.96,.8)*core)*sweep*sqrt(tip);
}
void main()
{
    vec2 uv=TexCoord, v=uv*2.-1.;
    vec2 res=vec2(textureSize(InputTexture,0));
    vec2 q=v*vec2(res.x/res.y,1.);
    float t=float(uPhase),r=length(v);
    if(t>1000.)
    {
        float age=t-1000.;
        float charge=smoothstep(0.,288.,age);
        float beam=step(288.,age)*(1.-step(493.,age));
        float blast=smoothstep(492.,495.,age)*(1.-smoothstep(495.,533.,age));
        float power=(.57*charge+.43*beam+.43*blast)*(1.-smoothstep(510.,598.,age));
        float pulse=exp(-abs(age-289.)*.18)+blast;
        float shock=exp(-abs(length(q)-mod(max(age-493.,0.),30.)*.067)*23.)*blast;
        float lines=strokes(q,r,156.,floor(age/3.));
        vec3 col=texture(InputTexture,uv-v*(.017*shock+.011*pulse)).rgb;
        vec3 ice=vec3(.31,.82,1.);
        col=mix(col,col*vec3(.43,.69,.97),power*smoothstep(.35,1.3,r));
        col+=mix(vec3(.05,.4,1.),ice,.4+.5*sin(age*.15))*lines*power;
        col+=ice*(.5*shock+.32*pulse);
        float spark=atan(q.y,q.x);
        float crack=abs(fract(spark*1.59+.025*sin(24.*r+floor(age/3.))+.012*sin(71.*r)+age*.002)-.5);
        col+=ice*(1.-smoothstep(.0,.012,crack))*smoothstep(.76,1.22,r)*power;
        FragColor=vec4(clamp(col,0.,1.),1.);
        return;
    }
    if(t>=600.)
    {
        float age=t-600.;
        float strength=1.-smoothstep(8.,17.,age);
        float impact=exp(-abs(age-6.)*.55);
        float ring=step(6.,age)*exp(-abs(length(q)-(age-6.)*.17)*31.);
        vec3 col=texture(InputTexture,uv).rgb;
        if(age<7.)
        {
            for(int i=1;i<=4;i++) col+=texture(InputTexture,uv-v*r*.007*float(i)).rgb;
            col*=.2;
        }
        float lines=strokes(q,r,114.,floor(age/2.));
        vec3 gold=mix(vec3(1.,.36,.018),vec3(1.,.94,.55),impact);
        col+=gold*(strength*lines*.88+ring*.82+.19*impact);
        FragColor=vec4(clamp(col,0.,1.),1.);
        return;
    }
    if(t>=200.)
    {
        bool last=t>=400.;
        bool hit=t>=300.;
        float age=last ? t-401. : mod(t,10.);
        float slope=(!last && t>=310.) ? -.43 : .43;
        float fade=last ? 1.-smoothstep(10.,22.,age) : 1.;
        float flash=hit ? 1.-smoothstep(0.,last ? 7. : 3.,age) : 0.;
        float lines=strokes(q,r,147.,floor(t/2.));
        vec3 col=texture(InputTexture,uv-v*.012*flash).rgb;
        float value=dot(col,vec3(.299,.587,.114));
        col=mix(col,vec3(value*.66,value*.17,value*.21),fade*.56*smoothstep(.35,1.2,r));
        if(last) col=mix(col,mix(vec3(.045,.004,.012),vec3(1.,.29,.21),smoothstep(.22,.48,value)),flash*.68);
        col+=vec3(.96,.017,.041)*lines*fade*(hit ? .76 : .49);
        if(hit)
        {
            float strength=1.-smoothstep(1.,last ? 12. : 5.,age);
            col+=bladeStroke(q,slope,age)*strength;
            if(last) col+=bladeStroke(vec2(-q.x,q.y),slope,age-2.)*smoothstep(.5,2.,age)*strength;
        }
        FragColor=vec4(clamp(col,0.,1.),1.);
        return;
    }
    if(t<0.)
    {
        float age=-t;
        float power=smoothstep(4.,19.,age)*(1.-smoothstep(24.,43.,age));
        float surge=smoothstep(18.,21.,age)*(1.-smoothstep(21.,30.,age));
        float ring=exp(-abs(length(q)-(age-19.)*.15)*21.)*step(19.,age);
        vec3 col=texture(InputTexture,uv-v*.012*ring).rgb;
        float lines=strokes(q,r,112.,floor(age/3.));
        float lane=floor(uv.x*142.);
        float trail=smoothstep(.35,1.,abs(v.x))*step(.78,hashStroke(lane))*
            smoothstep(.58,1.,fract(uv.y*.8+hashStroke(lane+5.)+age*.078));
        vec3 blue=vec3(.11,.56,1.);
        vec3 ice=vec3(.89,1.,1.);
        col=mix(col,blue,power*.22*smoothstep(.65,1.3,r));
        col=mix(col,mix(blue,ice,surge),power*lines*.86);
        col+=ice*(.52*ring+.15*surge+trail*power*step(19.,age));
        FragColor=vec4(clamp(col,0.,1.),1.);
        return;
    }
    float env=smoothstep(1.,13.,t)*(1.-smoothstep(91.,109.,t));
    float punch=smoothstep(79.,82.,t)*(1.-smoothstep(83.,91.,t));
    float wave=exp(-abs(length(q)-(t<81. ? mod(t-21.,12.) : t-81.)*.115)*23.)*step(21.,t);
    vec2 tap=uv-v*(wave*.014+punch*.006*r);
    vec3 base=texture(InputTexture,tap).rgb;
    vec3 c=base;
    float lum=dot(c,vec3(.299,.587,.114));
    float edge=length(fwidth(lum));
    vec3 ink=vec3(.045,.009,.014);
    vec3 red=vec3(.93,.09,.015);
    vec3 gold=vec3(1.,.61,.07);
    vec3 paper=vec3(1.,.93,.72);
    vec3 cel=floor(c*6.+.45)/6.;
    c=mix(c,cel,env*.55);
    c=mix(c,ink,env*smoothstep(.35,1.35,r)*.64);
    c=mix(c,ink,smoothstep(.08,.30,edge)*.46*env);
    vec3 printColor=mix(ink,red,smoothstep(.12,.28,lum));
    printColor=mix(printColor,paper,smoothstep(.31,.53,lum));
    c=mix(c,printColor,.69*punch);
    c+=gold*wave*.48;
    float beat=floor(t/3.);
    float dark=strokes(q,r,131.,beat);
    float light=strokes(q,r,89.,beat+74.);
    c=mix(c,ink,dark*env*.94);
    c=mix(c,mix(red,paper,.38+.58*punch),light*env*.92);
    FragColor=vec4(clamp(c,0.,1.),1.);
}
