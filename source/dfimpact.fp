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
    if(t>=950.)
    {
        float age=t-950.;
        float pulse=exp(-age*.125);
        float edge=smoothstep(.43,1.15,r);
        vec3 col=texture(InputTexture,uv-v*.009*pulse*edge).rgb;
        float a=atan(q.y,q.x);
        float branch=a*2.7+.058*sin(21.*r)+.027*sin(81.*r+floor(age/3.));
        float wire=abs(fract(branch+.28)-.5);
        float flare=(.4*exp(-wire*31.)+.9*exp(-wire*222.))*edge;
        float ink=strokes(q,r,147.,floor(age/4.));
        col=mix(col,col*vec3(.47,.52,.9),edge*.48*pulse);
        col+=vec3(.29,.54,1.)*ink*(.19+.45*pulse);
        col+=vec3(.53,.87,1.)*flare*(.2+.92*pulse);
        FragColor=vec4(clamp(col,0.,1.),1.);
        return;
    }
    if(t>=900.)
    {
        float age=t-900.;
        float beat=exp(-age*.56);
        float heat=smoothstep(.35,1.12,r);
        vec2 warp=vec2(sin(v.y*48.+age*1.3+v.x*9.),cos(v.x*33.-age));
        vec3 col=texture(InputTexture,clamp(uv+heat*(.0018*warp-.009*beat*v),.001,.999)).rgb;
        float speed=strokes(q,r,112.,floor(age/2.));
        float ember=strokes(q,r,67.,14.+floor(age/2.));
        col+=vec3(1.,.22,.025)*(.42*speed+.09*heat)*(.63+.55*beat);
        col+=vec3(1.,.76,.25)*ember*.56*beat;
        FragColor=vec4(clamp(col,0.,1.),1.);
        return;
    }
    if(t>=860.)
    {
        float age=t-860.;
        float wave=exp(-abs(length(q)-age*.129)*18.);
        float fade=1.-smoothstep(6.,21.,age);
        float lines=strokes(q,r,162.,floor(age/3.));
        vec3 col=texture(InputTexture,uv-v*(.026*wave+.008*fade)).rgb;
        vec3 flame=mix(vec3(.24,.86,1.),vec3(1.,.32,.035),smoothstep(.0,6.,age));
        col+=flame*(wave+lines*fade*.91+.22*exp(-age*.16));
        FragColor=vec4(clamp(col,0.,1.),1.);
        return;
    }
    if(t>=800.)
    {
        float age=t-800.;
        float wave=exp(-abs(length(q-vec2(0.,.20))-age*.115)*23.);
        float fade=1.-smoothstep(8.,29.,age);
        float surge=1.-smoothstep(1.,7.,age);
        vec3 col=texture(InputTexture,uv-v*(.019*wave+.012*surge)).rgb;
        float lum=dot(col,vec3(.299,.587,.114));
        col=mix(col,mix(vec3(.01,.05,.16),vec3(.7,.95,1.),smoothstep(.19,.39,lum)),surge*.65);
        col+=vec3(.25,.78,1.)*(wave*.92+surge*.18+strokes(q,r,148.,floor(age/2.))*fade);
        FragColor=vec4(clamp(col,0.,1.),1.);
        return;
    }
    if(t>=700.)
    {
        float age=t-700.;
        float frost=smoothstep(0.,17.,age)*(1.-smoothstep(66.,95.,age));
        float gale=smoothstep(4.,15.,age)*(1.-smoothstep(28.,49.,age));
        float burst=exp(-abs(age-67.)*.22);
        float edge=smoothstep(.43,1.34,r);
        float angle=atan(q.y,q.x);
        float cut=abs(fract(angle*2.7+.05*sin(25.*r)+.08*sin(9.*r))-.5);
        float veins=(exp(-cut*110.)+.23*exp(-cut*22.))*edge;
        float shard=strokes(q,r,74.,13.);
        vec3 col=texture(InputTexture,uv-v*.018*burst+vec2(.004,-.002)*shard*frost).rgb;
        float stream=sin(v.y*14.+age*.42+sin(v.x*5.-age*.4)*.7);
        float lane=floor((v.y+.06*stream)*97.);
        float gust=pow(max(0.,sin(q.x*4.+age*.61+hashStroke(lane)*16.)),6.);
        float flake=step(.88,hashStroke(lane))*gust;
        col=mix(col,vec3(.04,.31,.64),gale*(.21+edge*.35));
        col+=vec3(.16,.68,1.)*gale*(.13+.14*stream+.75*flake);
        col=mix(col,vec3(.34,.67,.95),edge*frost*.46);
        col+=vec3(.42,.89,1.)*(veins+.54*shard)*frost;
        col+=vec3(.54,.89,1.)*burst*(.34+strokes(q,r,163.,floor(age/3.)));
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
        float rip=exp(-abs(length(q)-(age-6.)*.23)*18.)*step(6.,age);
        float sparks=strokes(q,r,63.,floor(age*.5));
        col+=gold*(strength*lines+ring*.92+.28*impact);
        col+=vec3(1.,.51,.055)*(rip*.66+.7*sparks*strength);
        col=mix(col,vec3(1.,.77,.34),impact*.23*smoothstep(.15,1.1,r));
        FragColor=vec4(clamp(col,0.,1.),1.);
        return;
    }
    if(t>=200.)
    {
        bool last=t>=400.;
        bool hit=t>=300.;
        float age=last ? t-401. : mod(t,10.);
        float slope=(!last && t>=310.) ? -.43 : .43;
        float fade=last ? 1.-smoothstep(15.,27.,age) : 1.;
        float flash=hit ? 1.-smoothstep(0.,last ? 8. : 3.,age) : 0.;
        float ink=strokes(q,r,162.,floor(t/2.));
        float shock=last ? exp(-abs(length(q)-max(age-7.,0.)*.144)*29.)*step(7.,age) : 0.;
        float side=sign(q.y-slope*q.x);
        vec2 sampleUV=uv-v*(.012*flash+.019*shock);
        sampleUV.x+=side*flash*.012;
        vec3 col=texture(InputTexture,sampleUV).rgb;
        float value=dot(col,vec3(.299,.587,.114));
        col=mix(col,vec3(value*.62,value*.12,value*.15),fade*.65*smoothstep(.35,1.2,r));
        if(!hit)
        {
            // Directional smear stays on the outer edge, away from the fighter.
            vec3 trail=vec3(0.);
            for(int j=1;j<=4;j++) trail+=texture(InputTexture,uv-v*.014*float(j)).rgb;
            col=mix(col,trail*.25,.56*smoothstep(.32,1.04,r));
            col.r+=.14*smoothstep(.59,1.34,r);
        }
        if(last)
        {
            float grain=hashStroke(floor(uv.x*res.x)+floor(uv.y*res.y)*63.);
            float hatch=step(.73,fract((uv.x*res.x+uv.y*res.y*1.6)/5.));
            float tone=smoothstep(.33,.51,value+.026*grain);
            vec3 paper=mix(vec3(.016,.004,.021),vec3(.91,.85,.77),tone);
            paper*=1.-.33*hatch*(1.-smoothstep(.19,.47,value));
            col=mix(col,paper,.87*(1.-smoothstep(2.,6.,age)));
            float rays=strokes(q,r,87.,21.);
            col*=1.-fade*.49*rays;
            col+=vec3(1.,.04,.09)*shock*.83;
        }
        col+=vec3(.96,.017,.041)*ink*fade*(hit ? .76 : .49);
        if(hit)
        {
            float strength=1.-smoothstep(1.,last ? 10. : 5.,age);
            col+=bladeStroke(q,slope,age)*strength;
            if(last)
            {
                col+=bladeStroke(vec2(-q.x,q.y),.65,age-4.)*step(4.,age)*(1.-smoothstep(5.,14.,age));
                col+=bladeStroke(q,.06,age-8.)*step(8.,age)*(1.-smoothstep(9.,16.,age));
                col+=vec3(1.,.41,.28)*exp(-length(q)*5.)*exp(-abs(age-8.)*.39);
            }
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
