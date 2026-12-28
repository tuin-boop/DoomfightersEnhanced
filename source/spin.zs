    int windAge,leapAge,leapReady;
    int flightLeft,flightTicks,launchDelay,impactAge;
    double launchRise;
    Actor leapTarget;
    Vector3 landingSpot;
    bool airborne,impactClock;
    int stepOff;
    double exitYaw;

    Actor leapFocus(Actor p,Vector2 axis)
    {
        if(!assist(p,'df_meleeaim')) return null;
        Actor pick;
        double best=1.e6;
        for(int i=0;i<8;i++)
        {
            Vector2 sample=p.pos.xy+axis*(128.+256.*i);
            BlockThingsIterator it=BlockThingsIterator.CreateFromPos(sample.x,sample.y,p.pos.z-1024,2048,310,true);
            while(it.Next())
            {
                Actor m=it.thing;
                if(!m || !m.bIsMonster || m.bFriendly || !m.bShootable || m.health<=0) continue;
                double d=p.Distance2D(m);
                if(d>2048 || d<30 || m.floorz-p.pos.z>840) continue;
                double yawError=abs(deltaangle(angle,p.AngleTo(m)));
                double tiltError=abs(pitch+atan2(m.pos.z+m.height*.5-p.pos.z-32.,d));
                double cost=yawError+tiltError+d*.0005;
                if(yawError>5. || tiltError>5. || cost>=best || !canFinishLeap(p,m)) continue;
                pick=m;
                best=cost;
            }
        }
        return pick;
    }
    void planLeap(Actor p)
    {
        Vector2 axis=AngleToVector(angle,1.);
        FLineTraceData ray;
        bool hit=p.LineTrace(angle,2560,pitch,0,32,0,0,ray);
        leapTarget=null;
        double reach=clamp(1150.-pitch*(pitch>0 ? 50. : 17.),70.,2048.);
        double room=max(0.,p.ceilingz-p.pos.z-p.height-4);
        double rise=0.;
        bool ledge=false;
        leapTarget=hit && ray.HitActor && canFinishLeap(p,ray.HitActor) ? ray.HitActor : leapFocus(p,axis);
        if(leapTarget)
        {
            axis=AngleToVector(p.AngleTo(leapTarget),1.);
            reach=max(0.,p.Distance2D(leapTarget)-leapTarget.radius-p.radius-10);
            rise=leapTarget.floorz-p.pos.z;
        }
        else if(hit && ray.Distance*cos(pitch)<2048 && pitch>=0 && ray.HitType==TRACE_HitFloor)
            reach=max(12.,ray.Distance*cos(pitch));
        else if(hit && ray.HitType==TRACE_HitWall && ray.Distance*cos(pitch)<2048)
        {
            double wall=ray.Distance*cos(pitch);
            Vector2 top=p.pos.xy+axis*(wall+36.);
            let sec=level.PointInSector(top);
            double lip=sec.floorplane.ZAtPoint(top)-p.pos.z;
            if(lip>0 && lip<=min(840.,room-10.) && sec.ceilingplane.ZAtPoint(top)-p.pos.z-lip>p.height)
            {
                reach=wall+36.;
                rise=lip;
                ledge=true;
            }
            else reach=min(reach,max(0.,wall-p.radius-9.));
        }
        if(!ledge && !leapTarget)
        {
            Vector2 dest=p.pos.xy+axis*reach;
            rise=level.PointInSector(dest).floorplane.ZAtPoint(dest)-p.pos.z;
        }
        double g=max(.1,p.GetGravity());
        double apex=min(room,max(595.,rise+120.));
        rise=clamp(rise,-2048.,apex);
        launchRise=max(1.,sqrt(2.*g*apex)-.5*g);
        double peak=launchRise/g+.5;
        flightTicks=max(2,int(ceil(peak+sqrt(max(0.,peak*peak-2.*rise/g)))));
        launchDelay=0;
        if(ledge || rise>24.)
        {
            double climb=peak-sqrt(max(0.,peak*peak-2.*rise/g));
            launchDelay=max(0,int(ceil(climb))-int(max(0.,reach-64.)/40.));
        }
        reach=min(reach,40.*(flightTicks-launchDelay));
        landingSpot=p.pos+(axis*reach,rise);
        int n=0;
        for(int i=1;i<flightTicks;i+=max(1,flightTicks/32))
        {
            double travel=reach*max(0.,i-launchDelay)/(flightTicks-launchDelay);
            double z=i*(launchRise-.5*g*(i-1));
            arcMark(n++,p.pos+(axis*travel,z+5),clamp((travel+96)*.00053,.14,.95),false);
        }
        double size=clamp((reach+90)*.00155,.52,3.2);
        arcMark(n++,landingSpot+(0,0,15*size+1),size,true);
        while(arcDots.Size()>n)
        {
            Actor tail=arcDots[arcDots.Size()-1];
            if(tail) tail.Destroy();
            arcDots.Pop();
        }
    }
    bool canFinishLeap(Actor p,Actor m)
    {
        return m && m.bIsMonster && !m.bFriendly && !m.player && m.health>0 &&
            m.bShootable && p.Distance2D(m)<=2048 && p.CheckSight(m);
    }
    void launchLeap(Actor p)
    {
        if(!arcDots.Size()) planLeap(p);
        clearArc();
        stepOff=0;
        flightLeft=flightTicks;
        airborne=false;
        leapAge=1;
        leapReady=level.time+525;
        p.vel=(launchDelay ? (0.,0.) : (landingSpot.xy-p.pos.xy)/flightTicks,launchRise);
    }
    void stopImpact()
    {
        if(impactClock)
        {
            Level.SetFrozen(false);
            players[user_owner].timefreezer &= ~(1<<user_owner);
            bNoTimeFreeze=false;
            impactClock=false;
        }
        impactAge=0;
    }
    void slam(Actor p)
    {
        airborne=false;
        flightLeft=0;
        leapTarget=null;
        p.vel.xy=(0,0);
        impactAge=1;
        // A solid monster can support the fighter above the sector floor.
        // Leave the stack in the direction we came from if the slam doesn't clear it.
        if(p.bOnMobj) { stepOff=35; exitYaw=p.angle+180.; }
        if(!multiplayer && !spinClock && !Level.isFrozen() && !p.player.timefreezer)
        {
            impactClock=true;
            bNoTimeFreeze=true;
            p.player.timefreezer|=1<<user_owner;
            Level.SetFrozen(true);
        }
        p.A_StartSound("Explosions",CHAN_BODY,0,.92);
        waveBurst(p.pos+(0,0,14),104,14,false);
        Array<Actor> crowd;
        BlockThingsIterator it=BlockThingsIterator.Create(p,416);
        while(it.Next())
        {
            Actor m=it.thing;
            if(!m || !m.bIsMonster || m.bFriendly || !m.bShootable || m.bInvulnerable ||
               m.player || m.species=='Player' || m.health<=0 || p.Distance2D(m)>288+m.radius ||
               m.pos.z>p.pos.z+130 || m.pos.z+m.height<p.pos.z-64 || !p.CheckSight(m)) continue;
            crowd.Push(m);
        }
        for(int i=0;i<crowd.Size();i++)
        {
            Actor m=crowd[i];
            if(!m || m.health<=0) continue;
            double gap=max(0.,p.Distance2D(m)-m.radius);
            double yaw=p.AngleTo(m);
            m.DamageMobj(p,p,int(clamp(240.-(gap-64.)*.8,60.,240.)),'DFSkyImpact');
            if(m && m.health>0 && !m.bDontThrust)
                m.vel+=(AngleToVector(yaw,clamp(1450./max(1,m.mass),2.,14.)),3.);
        }
    }
    void flightTick(Actor p)
    {
        if(impactAge)
        {
            if(++impactAge>29 || spinAge || sword || waveAge) stopImpact();
            else if(impactClock)
                Level.SetFrozen(impactAge<7 || (impactAge<23 && impactAge%6<4));
        }
        if(flightLeft)
        {
            if(p.pos.z>p.floorz+.2) airborne=true;
            if(airborne && (p.bOnMobj || p.pos.z<=p.floorz+.2) && p.vel.z<=0) slam(p);
            else if(!airborne && p.vel.z<=0) flightLeft=0;
            else
            {
                if(canFinishLeap(p,leapTarget))
                {
                    double d=max(0.,p.Distance2D(leapTarget)-leapTarget.radius-p.radius-10);
                    landingSpot.xy=p.pos.xy+AngleToVector(p.AngleTo(leapTarget),d);
                }
                int left=max(1,flightLeft-(airborne ? 1 : 0));
                Vector2 v=(landingSpot.xy-p.pos.xy)/left;
                if(v.Length()>40.) v*=40./v.Length();
                if(flightLeft>0) p.vel.xy=flightTicks-flightLeft<launchDelay ? (0.,0.) : v;
                if(--flightLeft==0) { flightLeft=-1; p.vel.xy=(0,0); }
                if(flightLeft < -175) { flightLeft=0; airborne=false; }
            }
        }
        if(stepOff)
        {
            if(p.GetPlayerInput(INPUT_FORWARDMOVE) || p.GetPlayerInput(INPUT_SIDEMOVE))
                stepOff=0;
            else if(!p.bOnMobj || p.pos.z<=p.floorz+.2)
            {
                // Brake the automatic shove once clear of the supporting actor.
                if(stepOff<35) p.vel.xy*=.16;
                stepOff=0;
            }
            else
            {
                if(stepOff%9==0) exitYaw+=90.;
                p.vel.xy=AngleToVector(exitYaw,9.);
                stepOff--;
            }
        }
        if(impactAge==1 || impactAge==5 || impactAge==9)
        {
            Actor ring=Spawn("DFSkyRing",p.pos+(0,0,impactAge*2));
            if(ring) ring.scale=impactAge==1 ? (.61,.61) : (.38,.38);
        }
    }
    void leapTick(Actor p)
    {
        flightTick(p);
        if(windAge && (p.CountInv("cantAttack")))
            windAge=0;
        if(leapAge && (++leapAge>24 || (leapAge>3 && p.vel.z<=0))) leapAge=0;
        if(windAge<5 && !leapAge) return;
        if(windAge>=19 && level.time%3!=0) return;
        bool rising=leapAge>0;
        int age=rising ? leapAge : windAge;
        if(age==6 || (rising && (age==2 || age==11)) || (!rising && age==14))
        {
            Actor ring=Spawn("DFSkyRing",p.pos+(0,0,rising ? 4 : 2));
            if(ring)
            {
                ring.angle=p.angle+age*73;
                if(rising && age>2) ring.vel.z=p.vel.z*.68;
                ring.scale=rising ? (.28,.28) : (.15,.15);
                ring.alpha=rising ? 1. : .7;
            }
        }
        int count=rising && age==2 ? 52 : rising ? 6 : 4;
        for(int i=0;i<count;i++)
        {
            Vector2 v=AngleToVector(FRandom[DFLeap](0,360));
            FSpawnParticleParams fx;
            fx.flags=SPF_FULLBRIGHT;
            fx.color1=i%3==0 ? 0xffffff : i%3==1 ? 0x72efff : 0x348aff;
            fx.lifetime=rising ? 12 : 8;
            fx.size=FRandom[DFLeap](1.,3.4);
            fx.sizestep=-fx.size/fx.lifetime;
            fx.startalpha=1.;
            fx.fadeoutstep=.05;
            fx.pos=p.pos+(v*(rising ? 16. : 59.),FRandom[DFLeap](4,32));
            fx.vel=(v*(rising ? (age==2 ? 6. : .6) : -6.),rising ? -4. : 2.);
            Level.SpawnParticle(fx);
        }
    }
    bool slamView(Actor p)
    {
        double f=sin(180.*impactAge/30.);
        double yaw=angle+180.+27.*f;
        double eye=min(p.ceilingz-p.pos.z-8.,86.+62.*f);
        Vector3 spot=p.pos+(AngleToVector(yaw,141.+42.*f),eye);
        if(!clearView(p,spot,32)) return false;
        chaseYaw=angle;
        chasePitch=pitch;
        reverseShot=true;
        angle=yaw+180;
        pitch=atan2(eye-24.,141.+42.*f);
        SetOrigin(spot,impactAge>1);
        return true;
    }
    int spinAge,spinReady;
    double spinYaw;
    bool spinClock;
    void stopSpin()
    {
        if(spinClock)
        {
            Level.SetFrozen(false);
            players[user_owner].timefreezer &= ~(1<<user_owner);
            spinClock=false;
            bNoTimeFreeze=false;
        }
        spinAge=0;
    }
    void spinTick(Actor p)
    {
        if(!spinAge) return;
        if(spinAge>=110 || (spinAge>3 && !p.CountInv("DesperateAttackAction")))
        {
            stopSpin();
            return;
        }
        // Advance the world in pairs of tics so homing missiles retain their cadence.
        if(spinClock && !(level.maptime & 1))
        {
            bool slow=spinAge<16 ? (spinAge%4<2) : spinAge<=26 ? true :
                      spinAge<99 ? (spinAge%6<4) : spinAge<106 && (spinAge%4<2);
            Level.SetFrozen(slow);
        }
        if(spinAge<=15 || (spinAge>=21 && spinAge<=100))
        {
            int amount=spinAge==82 ? 72 : spinAge>=22 && spinAge<=70 && (spinAge-22)%12==0 ? 32 : spinAge<16 ? 4 : 3;
            for(int i=0;i<amount;i++)
            {
                double yaw=FRandom[DFSpinSpark](0,360);
                bool charge=spinAge<16;
                Vector2 v=AngleToVector(yaw,1);
                FSpawnParticleParams fx;
                fx.color1=i%3==0 ? 0xff4515 : i%3==1 ? 0xffb325 : 0xfff8cc;
                fx.flags=SPF_FULLBRIGHT|SPF_NOTIMEFREEZE;
                fx.lifetime=charge ? 8 : 13;
                fx.size=FRandom[DFSpinSpark](1.1,3.8);
                fx.sizestep=-fx.size/fx.lifetime;
                fx.startalpha=1.;
                fx.fadeoutstep=.04;
                fx.pos=p.pos+(v*(charge ? 80. : 26.),FRandom[DFSpinSpark](10,46));
                fx.vel=(v*(charge ? -8. : FRandom[DFSpinSpark](4,12)),FRandom[DFSpinSpark](-1,4));
                fx.accel=(0,0,-.25);
                Level.SpawnParticle(fx);
            }
        }
        int sweepTime=(spinAge-20)%12;
        if(spinAge==5 || (spinAge>=20 && spinAge<=86 && (sweepTime==0 || sweepTime==3 || sweepTime==6)))
        {
            Actor sweep=Spawn("DFHurricaneTrail",p.pos+(0,0,spinAge==5 ? 2 : sweepTime==0 ? 35 : sweepTime==3 ? 19 : 3));
            if(sweep)
            {
                sweep.angle=spinYaw+spinAge*71;
                sweep.scale=spinAge==5 ? (.28,.28) : (.19,.19);
                sweep.alpha=spinAge==5 ? .68 : 1.;
            }
        }
        spinAge++;
    }
    bool spinView(Actor p,bool continuing)
    {
        return orbitView(p,continuing,spinYaw,spinAge);
    }
    bool orbitView(Actor p,bool continuing,double startYaw,double age)
    {
        double f=clamp(age/109.,0.,1.);
        double reach=146.+42.*sin(180*f)-28.*exp(-abs(age-82)*.27);
        double eye=min(p.ceilingz-p.pos.z-8,43.+48.*sin(180*f));
        double yaw=startYaw+125.+114.*f;
        Vector2 off=AngleToVector(yaw,reach);
        Vector3 spot=p.pos+(off,eye);
        if(!clearView(p,spot,32)) return false;
        chaseYaw=angle;
        chasePitch=pitch;
        angle=yaw+180;
        pitch=atan2(eye-31,reach);
        SetOrigin(spot,continuing && (spot-pos).Length()<48);
        reverseShot=true;
        return true;
    }
