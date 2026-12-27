    // 35 Hz timeline for the supplied 17.28 second recording.
    int waveAge,waveEarned;
    double wavePower;
    // Interpolate between balance points once, before the charge starts.
    static double powerForCrowd(int living)
    {
        static const int counts[]={25,50,100,250,500,1000,2500,5000};
        static const int percent[]={15,20,30,40,50,65,80,100};
        if(living<=counts[0]) return .15;
        for(int i=1;i<8;i++)
        {
            if(living>counts[i]) continue;
            double f=double(living-counts[i-1])/(counts[i]-counts[i-1]);
            return (percent[i-1]+f*(percent[i]-percent[i-1]))*.01;
        }
        return 1.;
    }
    Vector3 waveImpact;
    Array<Actor> waveNodes;
    void waveNode(int i,Vector3 where,double diameter,double opacity)
    {
        if(waveNodes.Size()<=i) waveNodes.Resize(i+1);
        Actor node=waveNodes[i];
        if(!node)
        {
            node=Spawn(i<2 ? "DFWaveOrb" : "DFWaveLight",where);
            waveNodes[i]=node;
        }
        if(!node) return;
        node.SetOrigin(where,false);
        node.scale=(diameter/128.,diameter/128.);
        node.alpha=clamp(opacity,0.,1.);
        node.tics=3;
    }
    void waveTrim(int keep)
    {
        while(waveNodes.Size()>keep)
        {
            Actor dotFX=waveNodes[waveNodes.Size()-1];
            if(dotFX) dotFX.Destroy();
            waveNodes.Pop();
        }
    }
    void waveEnd(Actor p)
    {
        waveTrim(0);
        if(p)
        {
            if(waveAge<605) p.A_StopSound(CHAN_WEAPON);
            p.TakeInventory("DFWaveGuard",1);
            if(p.health>0) p.SetStateLabel("UnnarmedSpawn");
        }
        waveAge=0;
    }
    void waveBurst(Vector3 center,int amount,double force,bool inward)
    {
        for(int i=0;i<amount;i++)
        {
            double tilt=FRandom[DFWaveFX](-70,70);
            Vector3 axis=(AngleToVector(FRandom[DFWaveFX](0,360),cos(tilt)),sin(tilt));
            FSpawnParticleParams fx;
            fx.flags=SPF_FULLBRIGHT;
            fx.color1=i%3==0 ? 0x318cff : i%3==1 ? 0x47faff : 0xffffff;
            fx.lifetime=inward ? 13 : 19;
            fx.size=FRandom[DFWaveFX](1.2,4.4);
            fx.sizestep=-fx.size/fx.lifetime;
            fx.startalpha=1.;
            fx.fadeoutstep=.036;
            fx.pos=center+axis*(inward ? force*12. : 3.);
            fx.vel=axis*(inward ? -force : force*FRandom[DFWaveFX](.36,1.));
            Level.SpawnParticle(fx);
        }
    }
    void waveRing(Vector3 center,double size)
    {
        Actor ring=Spawn("DFWaveRing",center);
        if(ring) ring.scale=(size,size);
    }
    void waveDamage(Actor p,Vector3 center,double radius,int amount,bool throughWalls=false)
    {
        Array<Actor> victims;
        Array<int> damage;
        Actor impact=waveNodes.Size()>1 ? waveNodes[1] : null;
        BlockThingsIterator it=BlockThingsIterator.CreateFromPos(center.x,center.y,center.z-radius,2*radius,radius+128,true);
        while(it.Next())
        {
            Actor m=it.thing;
            if(!m || !m.bShootable || m.bFriendly || !m.bIsMonster || m.player ||
               m.species=='Player' || m.health<=0 || m.bInvulnerable) continue;
            Vector3 delta=m.pos-center;
            delta.z=clamp(0.,delta.z,delta.z+m.height);
            double distance=delta.Length();
            if(distance>radius+m.radius) continue;
            double scaled=amount*wavePower;
            if(throughWalls)
            {
                scaled*=1.-.70*min(1.,distance/radius);
                // Cover is measured from the detonation, even around a corner from Doomguy.
                if(impact && !impact.CheckSight(m,SF_IGNOREVISIBILITY)) scaled*=.5;
            }
            else if(!p.CheckSight(m) || (impact && !impact.CheckSight(m))) continue;
            victims.Push(m);
            damage.Push(int(scaled+.5));
        }
        for(int i=0;i<victims.Size();i++)
        {
            Actor enemy=victims[i];
            if(enemy && enemy.health>0) enemy.DamageMobj(p,p,damage[i],'DFWave');
        }
    }
    // Stop at geometry, ignore allies, and find the first monster inside the beam.
    double waveTrace(Actor p,Vector3 origin,Vector3 dir)
    {
        FLineTraceData wall;
        double reach=2048.;
        if(p.LineTrace(facing,reach,pitch,TRF_THRUACTORS,origin.z-p.pos.z,0,0,wall))
            reach=max(1.,wall.Distance-3.);
        for(double start=0.;start<reach;start+=256.)
        {
            Vector3 c=origin+dir*(start+128.);
            BlockThingsIterator it=BlockThingsIterator.CreateFromPos(c.x,c.y,c.z-256,512,256,true);
            while(it.Next())
            {
                Actor m=it.thing;
                if(!m || !m.bShootable || !m.bIsMonster || m.bFriendly || m.player ||
                   m.species=='Player' || m.health<=0 || m.bInvulnerable) continue;
                Vector3 v=m.pos+(0,0,m.height*.5)-origin;
                double along=v dot dir;
                if(along<=0 || along>=reach) continue;
                Vector3 diff=v-dir*along;
                if(diff.xy.Length()>m.radius+16 || abs(diff.z)>m.height*.5+16 || !p.CheckSight(m)) continue;
                reach=along;
            }
        }
        return reach;
    }
    void waveTick(Actor p)
    {
        int t=waveAge;
        if(t>=605 || !p.CountInv("DFWaveGuard")) { waveEnd(p); return; }
        p.vel.xy=(0,0);
        facing+=p.GetPlayerInput(INPUT_YAW)*360./65536.;
        pitch=clamp(pitch-p.GetPlayerInput(INPUT_PITCH)*360./65536.,-64.,64.);
        angle=p.angle=facing;
        p.pitch=pitch;
        Vector2 forward=AngleToVector(facing,1.);
        Vector2 right=AngleToVector(facing-90,1.);
        Vector3 origin=p.pos+(0,0,36);
        Vector3 dir=(forward*cos(pitch),-sin(pitch));
        Vector3 palm=origin+(forward*28.,0)+dir*9.;
        if(t==283) p.SetStateLabel("DFWaveThrust");
        if(t==592) p.SetStateLabel("DFWaveLower");
        if(t<288)
        {
            double f=t/288.;
            double thrust=clamp((t-283.)/5.,0.,1.);
            Vector3 coil=p.pos+(forward*14.+right*10.,31.);
            Vector3 ball=coil+(palm-coil)*thrust;
            waveNode(0,ball,(8.+35.*f)*(1.+.065*sin(t*19)),min(1.,t/20.));
            waveBurst(ball,2+int(f*6),3.+4.*f,true);
            if(t%24==0 || (t>242 && t%7==0)) waveRing(ball,.12+.17*f);
            if(t%17==0)
            {
                Actor floorRing=Spawn("DFSkyRing",p.pos+(0,0,2));
                if(floorRing) floorRing.scale=(.20,.20);
            }
        }
        else if(t<493)
        {
            double reach=waveTrace(p,origin,dir);
            waveImpact=origin+dir*reach;
            waveNode(0,palm,55+5*sin(t*71),1.);
            waveNode(1,waveImpact,95+12*sin(t*39),1.);
            int n=2;
            Vector3 path=waveImpact-palm;
            double length=path.Length();
            for(double d=0;d<length && n<270;d+=8.)
            {
                Vector3 spot=palm+path*(d/length);
                waveNode(n++,spot,55.+6.*sin(d*3.-t*42.),.49);
            }
            waveTrim(n);
            waveBurst(waveImpact,9,9,false);
            if(t%4==0) { waveDamage(p,waveImpact,94,260); waveRing(palm+path*.12,.34); }
            if(t%7==0) waveRing(waveImpact,.68);
        }
        else
        {
            int age=t-493;
            if(!age)
            {
                waveTrim(2);
                waveDamage(p,waveImpact,1248,3500,true);
                waveBurst(waveImpact,220,58,false);
            }
            double fade=clamp((112.-age)/80.,0.,1.);
            double diameter=3.*(155.+900.*(1.-exp(-age*.088)))*(.8+.2*fade);
            // Keep a bright edge even as the near face passes the camera.
            double proximity=clamp((waveImpact-p.pos).Length()/max(1.,diameter*.39),.32,1.);
            fade*=proximity;
            waveNode(0,waveImpact,diameter,fade);
            waveNode(1,waveImpact,diameter*1.24,fade*.38);
            if(age<48 && age%6==0) waveRing(waveImpact,3.+age*.171);
            if(age<60) waveBurst(waveImpact,6,19,false);
        }
        // Side orbit during the charge, settle into an over-shoulder aim.
        double orbit=assist(p,'df_actioncam') ? clamp((278.-t)/70.,0.,1.) : 0.;
        double yaw=facing+180.+22.+orbit*(98.+18.*sin(t*.72));
        double dist=125.+orbit*9.+(t>493 && assist(p,'df_actioncam') ? 96.*sin((t-493.)*180./112.) : 0.);
        Vector3 camspot=p.pos+(AngleToVector(yaw,dist*cos(pitch)),64.+dist*sin(pitch));
        while(dist>9 && !clearView(p,camspot,42))
        {
            dist*=.77;
            camspot=origin+(camspot-origin)*.77;
        }
        Vector3 look=origin+dir*(15.+(1.-orbit)*500.)-camspot;
        chaseYaw=facing; chasePitch=pitch;
        reverseShot=true;
        angle=atan2(look.y,look.x);
        pitch=atan2(-look.z,look.xy.Length());
        SetOrigin(camspot,(camspot-pos).Length()<48);
        waveAge++;
    }
