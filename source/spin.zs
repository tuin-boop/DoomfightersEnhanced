    int windAge,leapAge,leapReady;
    void leapTick(Actor p)
    {
        if(windAge && (p.CountInv("cantAttack")))
            windAge=0;
        if(leapAge && (++leapAge>24 || (leapAge>3 && p.vel.z<=0))) leapAge=0;
        if(windAge<5 && !leapAge) return;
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
        double f=clamp(spinAge/109.,0.,1.);
        double reach=146.+42.*sin(180*f)-28.*exp(-abs(spinAge-82)*.27);
        double eye=min(p.ceilingz-p.pos.z-8,43.+48.*sin(180*f));
        double yaw=spinYaw+125.+114.*f;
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
