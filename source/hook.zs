    Actor hookOwner, hooked;
    Array<Actor> links;
    int hookAge, hookNext, hookBlocked, hookDodge;
    Vector3 hookLast;
    double hookSide, hookYaw;
    Vector3 chainCamera, chainFocus;
    bool chainSide;
    void chooseChainView(Actor p,Actor m)
    {
        chainSide=false;
        if(!assist(p,'df_actioncam')) return;
        chainFocus=p.pos+(m.pos-p.pos)*.42+(0,0,31);
        for(int i=0;i<2;i++)
        {
            Vector2 off=AngleToVector(facing+(i ? 90 : -90),max(144.,p.Distance3D(m)*.94));
            chainCamera=chainFocus+(off.x,off.y,18);
            if(clearView(p,chainCamera,32.) && clearView(m,chainCamera,30.))
            {
                chainSide=true;
                return;
            }
        }
    }
    bool showChainView(Actor p)
    {
        if(!chainSide || !hooked || !clearView(p,chainCamera,32.) || !clearView(hooked,chainCamera,30.))
        {
            chainSide=false;
            return false;
        }
        chaseYaw=angle;
        chasePitch=pitch;
        Vector3 ray=chainFocus-chainCamera;
        angle=atan2(ray.y,ray.x);
        pitch=-atan2(ray.z,ray.xy.Length());
        SetOrigin(chainCamera,false);
        reverseShot=true;
        return true;
    }
    bool castChain(Actor p)
    {
        if(hookOwner || level.time<hookNext || p.pos.z>p.floorz+2 || p.health<=0 ||
           p.CountInv("cantAttack") || p.CountInv("DFGunActive") || p.CountInv("DFGunRequest") ||
           p.CountInv("DFFlurryActive") || p.CountInv("DesperateAttackAction")) return false;
        bool autoAim=assist(p,'df_meleeaim');
        Actor pick;
        double best=1e9;
        BlockThingsIterator it=BlockThingsIterator.Create(p,256);
        while(it.Next())
        {
            Actor m=it.thing;
            if(!eligible(p,m) || m.bInvulnerable || p.Distance3D(m)>256 || !p.CheckSight(m)) continue;
            if(tracer && tracer!=m) continue;
            double offset=abs(deltaangle(angle,p.AngleTo(m)));
            if(!tracer && (autoAim ? offset>55 : !aimedAt(p,m))) continue;
            // Only mobile enemies with a supported grab animation. Ignore point-blank
            // targets so a nearby imp cannot prevent a cast to a higher ledge.
            if(!m.FindState("DFCaughtThrow") || m.bBoss || m.bDormant) continue;
            if(p.Distance2D(m)-m.radius<=28 && abs(m.pos.z-p.pos.z)<=10) continue;
            double score=p.Distance3D(m)+offset*3.0;
            if(score<best) { best=score; pick=m; }
        }
        if(!pick) return false;
        stopWalk(p);
        hookOwner=p;
        hooked=pick;
        hookAge=hookBlocked=hookDodge=0;
        hookLast=pick.pos;
        hookYaw=p.AngleTo(pick);
        hookNext=level.time+5*35;
        p.GiveInventory("DFReeling",1);
        p.vel.xy=(0,0);
        p.angle=facing=p.AngleTo(pick);
        chooseChainView(p,pick);
        p.SetStateLabel("DFChainCast");
        p.A_StartSound("Throw",CHAN_WEAPON);
        return true;
    }
    void releaseChain(bool landed=false)
    {
        for(int i=0;i<links.Size();i++) if(links[i]) links[i].Destroy();
        links.Clear();
        if(hookOwner) hookOwner.TakeInventory("DFReeling",1);
        if(hooked && hooked.health>0 && hookAge>=6) hooked.vel.xy=(0,0);
        if(hookOwner && hookOwner.health>0) { angle=facing; pitch=0; }
        // The five-second cost belongs to a completed pull.
        if(!landed) hookNext=0;
        hookOwner=hooked=null;
    }
    void drawChain(Actor p,Actor m)
    {
        Vector2 hand=AngleToVector(facing,hookAge<10 ? 25 : 17)+AngleToVector(facing+90,10);
        Vector3 start=p.pos+(hand.x,hand.y,37);
        Vector3 span=m.pos+(0,0,m.height*.58)-start;
        double len=span.Length()*min(1.,hookAge/6.);
        int count=clamp(int(ceil(len/6.2)),1,48);
        int tilt=clamp(int(round(atan2(span.z,span.xy.Length())/18.)),0,4);
        double yaw=atan2(span.y,span.x);
        while(links.Size()>count) {
            Actor old=links[links.Size()-1];
            if(old) old.Destroy();
            links.Pop();
        }
        for(int i=0;i<count;i++)
        {
            Vector3 spot=start+span*((i+.5)/count*min(1.,hookAge/6.));
            if(i>=links.Size()) links.Push(null);
            Actor ring=links[i];
            if(!ring) { ring=Spawn("DFChainLink",spot); links[i]=ring; }
            if(!ring) continue;
            ring.SetOrigin(spot,true);
            ring.angle=yaw;
            ring.frame=tilt*2+(i%2);
            ring.tics=3;
        }
    }
    void reelTick(Actor p)
    {
        Actor m=hooked;
        if(!m || !eligible(p,m) || m.bInvulnerable || !p.CheckSight(m) || ++hookAge>34)
        {
            releaseChain();
            return;
        }
        p.vel.xy=(0,0);
        p.angle=facing=p.AngleTo(m);
        angle+=clamp(deltaangle(angle,facing)*.38,-16.,16.);
        if(!chainSide) pitch+=(clamp(-atan2(m.pos.z-p.pos.z,max(1.,p.Distance2D(m)))*.5,-21.,0.)-pitch)*.35;
        drawChain(p,m);
        if(hookAge<6) return;
        if(hookAge==6)
        {
            if(m.FindState("DFReeled")) m.SetStateLabel("DFReeled");
            else m.SetStateLabel("See");
            m.A_StartSound("GuardHard",CHAN_BODY);
            Actor spark=Spawn("MuzzleFX1",m.pos+(0,0,32),ALLOW_REPLACE);
            if(spark) spark.scale*=.6;
        }
        if(hookAge==10) p.SetStateLabel("DFChainReel");
        if(m.tics<3) m.tics=3;
        double dist=p.Distance2D(m);
        double dz=m.pos.z-p.pos.z;
        bool belowLip=!m.bNoGravity && m.floorz<p.pos.z-10;
        if(!belowLip && dist<=m.radius+42 && abs(dz)<=10)
        {
            m.tics=12;
            m.vel=(0,0,0);
            p.GiveInventory("DFChainLanded",1);
            p.A_StartSound("GuardLight",CHAN_BODY);
            releaseChain(true);
            return;
        }
        // Preserve world collision. Lift before crossing a high lip from below.
        double speedLimit=min(17.,(hookAge-5)*2.);
        m.angle=m.AngleTo(p);
        if((m.pos-hookLast).Length()<1) hookBlocked++;
        else hookBlocked=0;
        hookLast=m.pos;
        if(hookBlocked>=7) { releaseChain(); return; }
        if(dz< -4)
        {
            m.vel.z=min(18.,-dz+1);
            m.vel.xy=(0,0);
            return;
        }
        if(belowLip)
        {
            // Carry the target over the edge and land next to the fighter.
            // Releasing at chest height over empty space makes it fall back down.
            m.vel.z=clamp(4.-dz,-12.,12.);
            Vector2 side=AngleToVector(hookYaw+90,1.);
            double across=(m.pos.xy-p.pos.xy) dot side;
            double width=m.radius+p.radius+10;
            Vector2 goal=p.pos.xy+side*width-AngleToVector(hookYaw,8)-m.pos.xy;
            // Clear the player's square collision bounds before moving past the edge.
            if(across<width-1) goal=side*(width-across);
            m.vel.xy=goal*(min(speedLimit,goal.Length())/max(1.,goal.Length()));
            return;
        }
        if(m.floorz<m.pos.z && dz>0) m.vel.z=-min(17.,dz);
        // Strafe past a blocking actor, or off the player's head at a narrow ledge.
        if(!hookDodge && (hookBlocked>=2 || (dz>10 && dist<m.radius+p.radius+4)))
        {
            hookSide=m.angle+90;
            FLineTraceData sideWall;
            if(m.LineTrace(hookSide,m.radius+44,0,TRF_THRUACTORS,4,0,0,sideWall)) hookSide+=180;
            hookDodge=4;
        }
        if(hookDodge>0)
        {
            hookDodge--;
            m.vel.xy=AngleToVector(hookSide,13.);
            return;
        }
        double reach=m.floorz>p.pos.z+10 ? m.radius+p.radius+1 : m.radius+20;
        m.vel.xy=AngleToVector(m.angle,clamp(dist-reach,0.,speedLimit));
    }
