
// Attached only to the four enhanced replacement actors.
class DFElite : Inventory
{
    DFEliteEdge edges[4];
    int edgeColor;
    void updateEdges(Actor m)
    {
        Actor eye=players[0].camera;
        int mode=CVar.GetCVar('df_eliteedge',players[0]).GetInt();
        bool show=mode && eye && !m.bFriendly && !m.bDormant && m.Distance3D(eye)<1000;
        bool changed=mode!=edgeColor;
        edgeColor=mode;
        for(int i=0;i<4;i++)
        {
            if((!show || changed) && edges[i]) { edges[i].Destroy(); edges[i]=null; }
            if(!show || edges[i]) continue;
            let edge=DFEliteEdge(Spawn(mode==3 ? "DFEliteBlack" : mode==2 ? "DFEliteEdge" : "DFEliteRed",m.pos));
            if(edge)
            {
                edge.target=m;
                edge.corner=i;
                edges[i]=edge;
            }
        }
    }
    override void OnDestroy()
    {
        for(int i=0;i<4;i++) if(edges[i]) edges[i].Destroy();
        Super.OnDestroy();
    }
    int kind, cap, stagger, broken, shock, shield, guard, sequence, cooldown, turn, combo, quiet;
    double heading;
    bool angry;
    Default { Inventory.MaxAmount 1; +INVENTORY.UNDROPPABLE }
    static int speciesID(Actor m)
    {
        if(!m) return 0;
        switch(m.GetClassName())
        {
            case 'NewBaronOfHell': return 1;
            case 'Mancubus': return 2;
            case 'NewSpiderMastermind': return 3;
            case 'NewCyberdemon': return 4;
        }
        return 0;
    }
    static void attach(Actor m)
    {
        int id=speciesID(m);
        if(!id || m.health<=0) return;
        static const int eliteHP[]={0,250,300,900,1200};
        if(!m.FindInventory("DFElite")) m.GiveInventory("DFElite",1);
        let b=getElite(m);
        if(!b) return;
        b.kind=id;
        b.cap=eliteHP[id];
        m.health=b.cap;
        m.painchance=id==1 ? 42 : 36;
        b.cooldown=27;
        b.broken=b.stagger=b.sequence=b.shield=b.shock=b.combo=b.guard=0;
        b.angry=b.signature=b.nextSignature=false;
    }
    static DFElite getElite(Actor m)
    {
        return speciesID(m) ? DFElite(m.FindInventory("DFElite")) : null;
    }
    bool openKill() const { return broken>0 || Owner.health*4<=cap; }
    static bool throwable(Actor m)
    {
        let b=getElite(m);
        return m && m.FindState("DFCaughtThrow") && (!b || b.openKill());
    }
    static int limitFor(Actor m,int percent)
    {
        let b=getElite(m);
        return b && !b.openKill() ? b.cap*percent/100 : 0;
    }
    void pressure(int points)
    {
        if(broken) return;
        stagger=min(100,stagger+points);
        if(stagger<100) return;
        broken=105;
        sequence=shield=combo=guard=shock=0;
        cooldown=35;
        Owner.vel.xy=(0,0);
        Owner.A_StartSound("HitHard",CHAN_BODY);
        if(Owner.tics==1) Owner.tics=2;
    }
    override void ModifyDamage(int damage,Name dtype,out int amountIn,bool passive,
                               Actor inflictor,Actor source,int flags,double yaw)
    {
        if(!passive || !Owner || Owner.health<=0 || amountIn<=0 || !source ||
            (!source.player && !DFMarinePawn(source)) || amountIn>=1000000) return;
        // Barrage can concentrate all 28 projectiles on a single elite.
        // Apply resistance before stagger and shield multipliers.
        if(dtype=='DFSkyImpact') amountIn=clamp(amountIn/4,1,cap/5);
        else if(dtype=='DFEmber') amountIn=max(1,amountIn/(kind==2 ? 10 : 5));
        else if(dtype=='DFLightning' || dtype=='DFIce')
        {
            amountIn=max(1,amountIn*3/10);
            if(kind==2 && dtype=='DFIce') amountIn=amountIn*5/4;
        }
        if(broken) { amountIn*=2; return; }
        if(dtype=='DFLightning') shock=14;
        if(openKill() && (dtype=='DFFlurry' || dtype=='DFSword')) return;
        if(shield && dtype!='DFWave') amountIn=max(1,amountIn/3);
        int points=0;
        if(dtype=='LightAttack' || dtype=='MediumAttack')
        {
            if(kind==1 && !shock && !sequence)
            {
                quiet=28;
                if(++combo>=5) { combo=0; counter(); }
                else if(Random[DFBlock](1,5)==1)
                {
                    guard=7;
                    amountIn=0;
                    Owner.A_StartSound("HitLight",CHAN_BODY);
                    return;
                }
            }
            points=2;
        }
        else if(dtype=='HardAttack') points=6;
        else if(dtype=='DFBlastDash') points=14;
        else if(dtype=='XHardAttack') points=8;
        else if(dtype=='DFSkyImpact') points=18;
        else if(dtype=='DFLightning' || dtype=='DFIce') points=6;
        if(points) pressure(source.player ? points : points/2);
    }
    static void spark(Vector3 point,Vector3 velocity,int tint,double width,int life)
    {
        FSpawnParticleParams fx;
        fx.flags=SPF_FULLBRIGHT;
        fx.pos=point; fx.vel=velocity; fx.color1=tint;
        fx.size=width; fx.sizestep=-width/life;
        fx.lifetime=life; fx.startalpha=1.; fx.fadeoutstep=.65/life;
        Level.SpawnParticle(fx);
    }
    void halo(double r,double z,int tint,int count,double speed=0)
    {
        for(int i=0;i<count;i++)
        {
            Vector2 v=AngleToVector(level.time*9.+360.*i/count,1.);
            spark(Owner.pos+(v*r,z), (v*speed,.6),tint,5.,7);
        }
    }
    // Only check fighters. Dense maps can contain thousands of other actors.
    int sweep(double reach,double yaw,double width,int harm,double force,double inner=0)
    {
        let game=DFCombat(EventHandler.Find("DFCombat"));
        int hits=0;
        for(int i=-3;i<MAXPLAYERS;i++)
        {
            Actor f=null;
            if(i<0) { let brain=game.team[-1-i]; if(brain) f=brain.marine; }
            else if(playeringame[i]) f=players[i].mo;
            else continue;
            if(!f || f.health<=0 || f.Distance3D(Owner)>reach+f.radius ||
                (inner>0 && f.Distance3D(Owner)<=inner+f.radius) || !Owner.CheckSight(f)) continue;
            double dir=Owner.AngleTo(f);
            if(abs(deltaangle(yaw,dir))>width) continue;
            hits++;
            if(!harm) continue;
            if(force) f.vel.xy+=AngleToVector(dir,force);
            f.DamageMobj(Owner,Owner,harm,'DFEliteStrike',DMG_THRUSTLESS);
        }
        return hits;
    }
    void ink(Vector3 at,double size,double tilt,bool claw=false)
    {
        Actor fx=Spawn(claw ? "DFInkClaw" : "DFInkBurst",at);
        if(!fx) return;
        fx.scale=(size,size);
        fx.roll=tilt;
        if(claw)
        {
            fx.SetStateLabel("Rake");
            fx.vel=(AngleToVector(Owner.angle,2.),-1.6);
        }
        else if(kind==1) fx.SetStateLabel("Green");
        else if(kind==3) fx.SetStateLabel("Blue");
        else if(kind==4) fx.SetStateLabel("Red");
    }
    void counter()
    {
        ink(Owner.pos+(AngleToVector(Owner.angle,36.),42),.34,-41,true);
        ink(Owner.pos+(AngleToVector(Owner.angle,44.),35),.46,22);
        halo(27,34,0x88ff44,20,5);
        if(sweep(94,0,180,13,16)) Owner.A_StartSound("HitHard",CHAN_WEAPON);
    }
    // The second move locks its aim before the windup. Stagger cancels the cast.
    bool signature, nextSignature;
    Vector3 mark;
    static void circleFX(Vector3 center,double r,int tint,int n,double rise)
    {
        for(int j=0;j<n;j++)
        {
            Vector2 v=AngleToVector(360.*j/n,1.);
            spark(center+(v*r,0),(v*.24,rise),j%6 ? tint : 0xffffea,4.4,6);
        }
    }
    void sigil(Vector3 at,double r)
    {
        Actor glyph=Spawn("DFThreatMark",at);
        if(!glyph) return;
        if(kind==2) glyph.SetStateLabel("Flame");
        if(kind==3) glyph.SetStateLabel("Ion");
        if(kind==4) glyph.SetStateLabel("Bomb");
        glyph.angle=sequence*3.;
        glyph.scale=(r/86.,r/86.);
        glyph.alpha=.72;
    }
    void strikeAt(Vector3 center,double r,int harm,double shove)
    {
        BlockThingsIterator it=BlockThingsIterator.Create(Owner,950);
        while(it.Next())
        {
            Actor f=it.thing;
            if(!f || (!f.player && !DFMarinePawn(f)) || f.health<=0 ||
               (f.pos.xy-center.xy).Length()>r+f.radius || f.pos.z>center.z+55 ||
               f.pos.z+f.height<center.z || !Owner.CheckSight(f)) continue;
            f.vel.xy+=AngleToVector(Owner.AngleTo(f),shove);
            f.DamageMobj(Owner,Owner,harm,'DFEliteStrike',DMG_THRUSTLESS);
        }
    }
    void rail(Actor m,bool fire)
    {
        Vector3 start=m.pos+(0,0,34);
        Vector3 ray=mark-start;
        double len=max(1.,ray.Length());
        ray/=len;
        double reach=820;
        FLineTraceData wall;
        if(m.LineTrace(heading,reach,atan2(-ray.z,ray.xy.Length()),TRF_THRUACTORS,34,0,0,wall))
            reach=min(reach,wall.Distance);
        for(double dist=38.;dist<reach;dist+=fire ? 2.5 : 6.)
        {
            Vector3 spot=start+ray*dist;
            if(fire)
            {
                spark(spot,(0,0,0),0x226aff,24,13);
                spark(spot,(0,0,0),0xcaffff,13,13);
                spark(spot,(AngleToVector(dist*7.,1.4),sin(dist*8.)*2),0x35ccff,5,13);
            }
            else spark(spot,(0,0,0),0x49dcff,5,5);
        }
        if(!fire) return;
        ink(start+ray*65,.65,12);
        ink(mark,.75,35);
        m.A_StartSound("DFThunder",CHAN_WEAPON,0,.8);
        Actor ring=Spawn("DFWaveRing",start+ray*60);
        if(ring) ring.scale=(.13,.13);
        BlockThingsIterator it=BlockThingsIterator.Create(m,900);
        while(it.Next())
        {
            Actor f=it.thing;
            if(!f || (!f.player && !DFMarinePawn(f)) || f.health<=0 || !m.CheckSight(f)) continue;
            Vector3 delta=f.pos+(0,0,f.height*.5)-start;
            double along=delta dot ray;
            if(along<0 || along>reach || (delta-ray*along).Length()>f.radius+9) continue;
            f.DamageMobj(m,m,22,'DFEliteStrike',DMG_THRUSTLESS);
        }
    }
    void signatureAttack(Actor m,Actor foe)
    {
        int t=++sequence;
        int wind=kind==4 ? 32 : 26;
        int tint=kind==1 ? 0x54ff33 : kind==2 ? 0xff9a15 : kind==3 ? 0x37baff : 0xff1934;
        if(t==1)
        {
            heading=m.AngleTo(foe);
            mark=foe.pos+(0,0,kind==3 ? foe.height*.5 : 4.);
            m.SetStateLabel("DFBossWind");
            m.A_StartSound("weapons/bfgf",CHAN_WEAPON,0,.36);
        }
        m.angle=heading;
        Vector2 side=AngleToVector(heading+90,1.);
        int a=t-wind;
        if(a<0)
        {
            if(t%3==1)
            {
                sigil(mark-(0,0,kind==3 ? foe.height*.5-4 : 0),kind==2 ? 44 : 56);
                circleFX(mark,kind==3 ? 24 : kind==2 ? 44 : 56,tint,32,.24);
                circleFX(mark,56.*(-a)/wind,tint,18,1.);
                if(kind==3) rail(m,false);
                if(kind==4 || kind==2)
                    for(int i=-1;i<=1;i+=2) sigil(mark+(side*(i*100.),0),44);
            }
            if(t%6==0)
            {
                double d=kind==3 ? 56. : kind==2 ? 36. : 23.;
                Vector3 tip=m.pos+(AngleToVector(heading,d),kind==1 ? 49. : 34.);
                double size=.12+.2*t/wind;
                if(kind==2) { ink(tip+(side*25.,0),size,t*6); ink(tip-(side*25.,0),size,-t*6); }
                else ink(tip,size,t*6);
            }
            if(kind==1 && a==-5) ink(m.pos+(AngleToVector(heading,29.),46),.32,-51,true);
            halo(34.-t*.72,36,tint,5);
            return;
        }
        if(!a) m.SetStateLabel("DFBossStrike");
        if(kind==1)
        {
            // A fan of emerald claws erupts from the marked floor.
            if(!a) ink(mark+(0,0,32),.47,-42,true);
            if(a==0) { m.A_StartSound("baron/attack",CHAN_BODY); strikeAt(mark,56,18,12); }
            side=AngleToVector(heading+47,1.);
            if(a<9)
            {
                for(int i=-2;i<=2;i++)
                {
                    Vector3 root=mark+(side*(i*19.),0);
                    if(!a)
                    {
                        Actor spike=Spawn("DFHellSpike",root);
                        if(spike)
                        {
                            spike.scale=(.77,.23-.045*abs(i));
                            spike.roll=i*14;
                        }
                    }
                    double h=(3-abs(i))*24.;
                    for(int j=0;j<15;j++)
                    {
                        double u=j/15.;
                        Vector3 point=root+(side*(i*u*u*11.),h*u*min(1.,(a+1)*.25));
                        spark(point,(0,0,1.8),tint,14.-u*9.,7);
                        spark(point+(0,0,2),(0,0,2.4),0xf0ffb3,6.-u*4.,6);
                    }
                }
            }
            else sequence=0;
        }
        else if(kind==3)
        {
            if(!a) rail(m,true);
            if(a>=9) sequence=0;
        }
        else
        {
            // Furnace vents open together. The Cyberdemon walks a salvo across the flank.
            for(int i=-1;i<=1;i++)
            {
                Vector3 spot=mark+(side*(100.*i),0);
                int age=a-(kind==2 ? 0 : i==0 ? 0 : i<0 ? 8 : 16);
                if(age<0 && a%3==0) sigil(spot,44);
                if(age!=0) continue;
                if(kind==4)
                {
                    Actor column=Spawn("DFHellSpike",spot);
                    if(column) column.SetStateLabel("Pillar");
                    for(int j=0;j<38;j++)
                    {
                        Vector3 point=spot+(0,0,j*5.);
                        spark(point,(0,0,-1),0xff1634,23,10);
                        spark(point,(0,0,-1),0xffefb5,11,8);
                    }
                    m.A_Quake(3,5,0,330);
                }
                else
                {
                    Actor fire=Spawn("DFBurnPatch",spot);
                    if(fire)
                    {
                        if(abs(fire.floorz-spot.z)>40 || !m.CheckSight(fire)) fire.Destroy();
                        else { fire.target=m; fire.SetOrigin((spot.xy,fire.floorz+2),false); }
                    }
                }
                ink(spot+(0,0,18),.58,18+i*24);
                if(!i || kind==4) m.A_StartSound("Explosions",CHAN_BODY,0,.65);
                DFBlaze.erupt(spot+(0,0,10),false);
                circleFX(spot,40,tint,32,4.);
                strikeAt(spot,kind==4 && !i ? 56 : 44,kind==4 ? 17 : 10,5);
            }
            if(a>=(kind==4 ? 23 : 8)) sequence=0;
        }
    }
    void attack(Actor m,Actor foe)
    {
        int t=++sequence;
        double range=m.Distance2D(foe);
        if(t<=12)
        {
            if(t==1) m.SetStateLabel("DFBossWind");
            m.angle=m.AngleTo(foe);
            heading=m.AngleTo(foe);
            halo(m.radius+14-t,6,kind==1 ? 0x55ff11 : kind==3 ? 0x50caff : 0xff4020,9);
            return;
        }
        int a=t-13;
        if(!a || (kind==1 && a%8==0) || ((kind==2 || kind==3) && a%4==0))
            m.SetStateLabel("DFBossStrike");
        if(kind==2) m.angle=heading; // Commit to the direction shown during windup.
        if(kind==4) m.angle=m.AngleTo(foe);
        if(kind==1)
        {
            m.angle=heading;
            halo(17,26,0x55ff11,8);
            if(range<78) { counter(); sequence=0; m.vel.xy=(0,0); }
            else if(a<15) m.vel.xy=AngleToVector(heading,19.);
            else
            {
                // A dodged or obstructed rush still follows through visually.
                ink(m.pos+(AngleToVector(heading,34.),40),.31,-40,true);
                sequence=0; m.vel.xy=(0,0);
            }
        }
        else if(kind==2)
        {
            if(!a && (range<140 || sweep(200,0,180,0,0)>=2))
            {
                DFBlaze.erupt(m.pos+(0,0,24),false);
                m.A_StartSound("Explosions",CHAN_BODY);
                sweep(162,0,180,8,7);
            }
            if(a%3==0)
            {
                double side=(a/6)%2 ? 1. : -1.;
                double yaw=heading+side*8.;
                Vector3 muzzle=m.pos+(AngleToVector(yaw+side*90.,26.),32.);
                ink(muzzle+(AngleToVector(yaw,30.),0),.35,22.*a);
                for(int j=0;j<4;j++)
                {
                    Actor jet=Spawn("DFEmberTrail",muzzle+(AngleToVector(yaw,36.+j*32.),0));
                    if(jet) { jet.scale=(.41+j*.11,.41+j*.11); jet.vel=(AngleToVector(yaw,10.),0); }
                }
                for(int i=0;i<9;i++)
                    spark(muzzle,(AngleToVector(yaw+FRandom[DFHeatJet](-12,12),18.),FRandom[DFHeatJet](-2,2)),
                        i%2 ? 0xff5511 : 0xffcc33,13,12);
                m.A_StartSound("world/barrelx",CHAN_WEAPON,0,.24);
                // Keep both streams visible, with one damage pulse per alternating pair.
                if(a%6==0) sweep(206,yaw,19,2,0);
                if(a%9==0)
                {
                    Actor fire=Spawn("DFBurnPatch",m.pos+(AngleToVector(yaw,min(range,154.)),0));
                    if(fire)
                    {
                        if(!m.CheckSight(fire) || abs(fire.floorz-m.pos.z)>40) fire.Destroy();
                        else { fire.target=m; fire.SetOrigin((fire.pos.xy,fire.floorz+2),false); }
                    }
                }
            }
            if(a>=33) sequence=0;
        }
        else if(kind==3)
        {
            if(!a)
            {
                shield=63;
                Actor pulse=Spawn("DFWaveRing",m.pos+(0,0,32));
                if(pulse) pulse.scale=(.27,.27);
                halo(65,32,0x50caff,42,10);
                m.A_StartSound("DFThunder",CHAN_BODY,0,.45);
                sweep(158,0,180,12,11);
            }
            if(a%2==0)
            {
                double yaw=heading-52.+a*3.;
                m.angle=yaw;
                m.A_StartSound("spider/attack",CHAN_WEAPON,0,.42);
                Vector3 muzzle=m.pos+(AngleToVector(yaw,53.),32.);
                ink(muzzle,.26,a*9.);
                spark(muzzle,(0,0,0),0xffe6aa,16,3);
                for(int i=0;i<6;i++) spark(muzzle+(AngleToVector(yaw,12.*i),0),(AngleToVector(yaw,38.),0),0xffba43,3,5);
                sweep(720,yaw,7,4,0);
            }
            if(a>=34) sequence=0;
        }
        else
        {
            if(!a)
            {
                m.A_StartSound("Explosions",CHAN_BODY);
                ink(m.pos+(0,0,12),.83,33);
                Actor ground=Spawn("DFHurricaneTrail",m.pos+(0,0,4));
                if(ground) ground.scale=(.46,.46);
                m.A_Quake(4,8,0,320);
            }
            if(a<=12)
            {
                double r=22.+a*16.;
                halo(r,6,0xff1522,40,2);
                // One hit per fighter as the wave reaches them.
                sweep(r,0,180,12,10,a ? r-16 : 0);
            }
            if(a>=14 && (a-14)%(angry ? 4 : 7)==0)
            {
                ink(m.pos+(AngleToVector(m.AngleTo(foe),30.),34),.51,15.);
                m.SpawnMissileXYZ(m.pos+(0,0,34),foe,"CyberdemonRocket",true,m);
                if(a>=14+(angry ? 4 : 7)*(turn-1)) sequence=0;
            }
        }
    }
    override void Tick()
    {
        Super.Tick();
        Actor m=Owner;
        if(!m || m.health<=0) { Destroy(); return; }
        if(level.time%5==0) updateEdges(m);
        if(m.bFriendly || m.bDormant || Level.isFrozen()) return;
        if(kind==1 && level.time%4==0 && m.target)
            halo(26,3,0x52ff38,8);
        if(quiet && !--quiet) combo=0;
        if(guard) { guard--; halo(26,38,0xc0ff80,9); }
        if(broken || shock)
        {
            if(m.tics==1) m.tics=2;
            m.vel.xy=(0,0);
            if(broken)
            {
                halo(16,m.height+8,0xffce16,3);
                if(!--broken) stagger=0;
            }
            else { shock--; halo(m.radius,28,0x88ddff,6); }
            return;
        }
        if(shield)
        {
            shield--;
            halo(m.radius+5,32+25*sin(level.time*16.),0x3388ff,16);
            halo(m.radius+4,32-25*sin(level.time*16.),0x88eaff,12);
        }
        Actor foe=m.target;
        if(!foe || foe.health<=0 || (!foe.player && !DFMarinePawn(foe))) { sequence=0; return; }
        if(m.bInvulnerable || m.FindInventory("DFFrostLock") || m.FindInventory("DFDashStun")) return;
        angry=kind==4 && m.health*10<cap*3;
        if(angry && m.tics>1 && level.time%2==0) m.tics--;
        if(!sequence && cooldown>0) { cooldown--; return; }
        if(!sequence)
        {
            // Let an ordinary attack release before the special takes over.
            if(m.CurState==m.MissileState || (m.MeleeState && m.CurState==m.MeleeState) ||
               (kind==1 && m.InStateSequence(m.CurState,m.MissileState))) return;
            if(m.Distance3D(foe)>(kind==1 ? 330 : kind==2 ? 238 : 720) || !m.CheckSight(foe))
            { cooldown=12; return; }
            signature=nextSignature;
            nextSignature=!signature;
            cooldown=angry ? 42 : kind==1 ? 76 : 108;
            if(kind==4) turn=sweep(300,0,180,0,0)>=2 ? 6 : angry ? 4 : 2;
        }
        if(m.tics==1) m.tics=2;
        m.vel.xy=(0,0);
        if(signature) signatureAttack(m,foe);
        else attack(m,foe);
    }
}
class DFBurnPatch : Actor
{
    int age;
    Default { +NOINTERACTION +NOGRAVITY }
    States { Spawn: TNT1 A -1; Stop; }
    override void Tick()
    {
        Super.Tick();
        if(++age>74 || !target) { Destroy(); return; }
        for(int i=0;i<5;i++)
            DFElite.spark(pos+(AngleToVector(i*137.+age*23.,i*7.),0),(0,0,2.4),i%2 ? 0xff4812 : 0xffbf22,8,10);
        if(age%12) return;
        BlockThingsIterator it=BlockThingsIterator.Create(self,48);
        while(it.Next())
        {
            Actor f=it.thing;
            if(!f || f.health<=0 || Distance3D(f)>=40 || !CheckSight(f)) continue;
            // Patches share a per-fighter burn timer, even across multiple Mancubi.
            let fighter=DFFighterPawn(f);
            let buddy=DFMarinePawn(f);
            if((fighter && fighter.acceptFloorBurn()) || (buddy && buddy.acceptFloorBurn()))
                f.DamageMobj(self,target,1,'DFEliteStrike',DMG_THRUSTLESS);
        }
    }
}

class DFThreatMark : Actor
{
    Default { +NOINTERACTION +NOBLOCKMAP +NOGRAVITY +FLATSPRITE RenderStyle "Add"; }
    States {
        Spawn: DFEX A 4 Bright; Stop;
        Flame: DFEX B 4 Bright; Stop;
        Ion: DFEX C 4 Bright; Stop;
        Bomb: DFEX D 4 Bright; Stop;
    }
}
class DFHellSpike : Actor
{
    Default { +NOINTERACTION +NOBLOCKMAP +NOGRAVITY +FORCEYBILLBOARD +ROLLSPRITE RenderStyle "Add"; }
    override void Tick()
    {
        if(tics>10) scale.y*=1.33;
        if(tics<8) { alpha*=.76; scale.x*=.86; }
        Super.Tick();
    }
    States {
        Spawn: DFEX E 15 Bright; Stop;
        Pillar: DFEX F 10 Bright; Stop;
    }
}

class DFInkBurst : Actor
{
    Default { +NOINTERACTION +NOBLOCKMAP +NOGRAVITY +FORCEYBILLBOARD +ROLLSPRITE RenderStyle "Add"; }
    States {
        Spawn: DFEX H 7 Bright; Stop;
        Blue: DFEX I 7 Bright; Stop;
        Red: DFEX J 7 Bright; Stop;
        Green: DFEX K 7 Bright; Stop;
        Rake: DFEX G 11 Bright; Stop;
    }
    override void Tick()
    {
        if(tics>5) scale*=1.11;
        else { scale.y*=.82; alpha*=.76; }
        roll+=3;
        Super.Tick();
    }
}

class DFInkClaw : DFInkBurst { Default { RenderStyle "Translucent"; } }
class DFBaronSwing : DFInkClaw
{
    Default { Scale .19; }
    States { Spawn: DFEX G 8 Bright NoDelay { roll=-44; } Stop; }
}

// Place the silhouettes behind the real body along the camera ray, scaling
// with depth so only the four narrow offsets show around its visible edge.
class DFEliteEdge : Actor
{
    int corner;
    bool placed;
    Default
    {
        +NOINTERACTION +NOBLOCKMAP +NOGRAVITY +NOCLIP +NOTIMEFREEZE
        RenderStyle "Stencil"; StencilColor "ffae12";
    }
    States { Spawn: TNT1 A -1 Bright; Stop; }
    override void Tick()
    {
        Super.Tick();
        Actor m=target;
        Actor eye=players[0].camera;
        if(!m || m.health<=0 || !eye) { Destroy(); return; }
        Vector3 d=m.pos-eye.pos;
        double distance=d.Length();
        if(distance<24 || abs(deltaangle(eye.angle,eye.AngleTo(m)))>105 || m.bInvisible)
        {
            sprite=GetSpriteIndex("TNT1");
            placed=false;
            return;
        }
        sprite=m.sprite;
        frame=m.frame;
        angle=m.angle;
        double f=1.+7./distance;
        double width=clamp(distance*.0045,.77,2.4);
        if(self is "DFEliteBlack") width*=1.24;
        double a=45.+90.*corner;
        Vector2 side=AngleToVector(eye.angle-90,width*cos(a));
        SetOrigin(eye.pos+d*f+(side,sin(a)*width),placed);
        scale=m.scale*f;
        placed=true;
    }
}

class DFEliteRed : DFEliteEdge { Default { StencilColor "ff2538"; } }
class DFEliteBlack : DFEliteEdge { Default { StencilColor "000000"; } }
