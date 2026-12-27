    // One controller per squad member. Only player controllers drive a camera.
    bool partnerAI, jogging;
    Actor marine, foe, throwAt;
    int positionID, lostTicks, recovery, swing, comboStep, throwTicks, quiet, jam;
    Vector2 previous;
    double intercept(Actor p,Actor m,double lead)
    {
        Vector2 v=m.pos.xy-p.pos.xy+m.vel.xy*lead;
        return atan2(v.y,v.x);
    }
    Actor threat(Actor p,Actor lead,Actor exclude=null)
    {
        Actor pick;
        double best=1e9;
        DFCombat squad=DFCombat(EventHandler.Find("DFCombat"));
        DFEView view=DFEView(lead.player.camera);
        bool ranged=p.CountInv("DFChoice")>0;
        double radius=exclude ? 540. : ranged ? 1280. : min(1280.,700.+p.Distance2D(lead));
        BlockThingsIterator it=BlockThingsIterator.Create(p,radius);
        while(it.Next())
        {
            Actor m=it.thing;
            if(!m || !m.bIsMonster || m.health<=0 || m.bFriendly || m==exclude) continue;
            if(view && (m==view.victim || m==view.bladeTarget)) continue;
            double d=p.Distance2D(m);
            if(exclude && (d>540 || abs(m.pos.z-p.pos.z)>40)) continue;
            if(!exclude && !ranged && (lead.Distance2D(m)>700 || m.pos.z>p.pos.z+p.height+12 || m.pos.z+m.height<p.pos.z-8)) continue;
            double cost=d+.25*lead.Distance2D(m)-(m==foe ? 60 : 0);
            if(m.target==lead || lead.Distance2D(m)<120) cost-=100;
            if(cost>=best) continue;
            bool reserved=false;
            for(int j=0;j<3;j++)
            {
                DFEView ally=squad.team[j];
                if(!ally || ally==self) continue;
                if(ally.foe==m) cost+=240;
                if(ally.victim==m || ally.bladeTarget==m) reserved=true;
            }
            if(!reserved && cost<best && attackable(p,m)) { best=cost; pick=m; }
        }
        return pick;
    }
    void jog(Actor p,bool moving)
    {
        if(jogging==moving) return;
        jogging=moving;
        if(moving) p.SetStateLabel("DFRun");
        else p.SetStateLabel("See");
    }
    void advance(Actor p,double yaw,double speedLimit)
    {
        if((previous-p.pos.xy).Length()<1) jam++; else jam=0;
        previous=p.pos.xy;
        if(jam>=5) yaw+=positionID==1 ? -55 : 55;
        FLineTraceData ground;
        if(!p.LineTrace(yaw,74,90,TRF_THRUACTORS,28,21,0,ground)) speedLimit=0;
        p.vel.xy=AngleToVector(yaw,speedLimit);
        p.angle=yaw;
        if(!swing) jog(p,speedLimit>0);
    }
    // A probe lets a marine choose the kick only when two enemies are in reach.
    int kickArc(Actor p,bool heavy,bool probe=false)
    {
        BlockThingsIterator it=BlockThingsIterator.Create(p,160);
        int count=0;
        double yaw=p.angle;
        while(it.Next())
        {
            Actor m=it.thing;
            if(!m || !m.bIsMonster || p.Distance2D(m)-m.radius>60 ||
                abs(deltaangle(yaw,p.AngleTo(m)))>70 || !canFinish(p,m,true)) continue;
            if(probe) { if(++count>=2) break; continue; }
            int before=m.health;
            m.DamageMobj(p,p,heavy ? 6 : 5,heavy ? 'HardAttack' : 'MediumAttack');
            if(m && m.health>=before) continue;
            count++;
            if(m && m.health>0 && !m.bDontThrust)
                m.vel.xy+=AngleToVector(p.AngleTo(m),clamp((heavy ? 550. : 210.)/max(1,m.mass),1.,6.));
        }
        return count;
    }
    void partnerTick()
    {
        Actor p=marine;
        if(!p || p.health<=0) { Destroy(); return; }
        Actor lead=players[user_owner].mo;
        if(!lead || lead.health<=0) { p.vel.xy=(0,0); return; }
        Vector2 offset=AngleToVector(lead.angle+(positionID==0 ? 105 : positionID==1 ? -105 : 148),positionID==2 ? 152 : 88);
        double away=p.Distance3D(lead);
        bool apart=away>850 || (away>120 && !p.CheckSight(lead)) || abs(p.pos.z-lead.pos.z)>96 || (away>200 && jam>24);
        lostTicks=apart ? lostTicks+1 : 0;
        if(lostTicks>=60 || away>1600)
        {
            if(p.CountInv("DFGunActive"))
            {
                gunTime=lowerTics=gun=0;
                gunTarget=null;
                p.TakeInventory("DFGunActive",1);
            }
            if(sword) endSword(p);
            victim=foe=throwAt=null;
            p.TakeInventory("DFFlurryActive",1);
            // Try a clear landing beside the leader. Allies can pass through each other.
            FLineTraceData wall;
            double yaw=atan2(offset.y,offset.x);
            if(!lead.LineTrace(yaw,64,0,TRF_THRUACTORS,28,0,0,wall))
            {
                p.SetOrigin(lead.pos+(AngleToVector(yaw,56),0),false);
                if(!p.TestMobjLocation() || abs(p.floorz-lead.pos.z)>24) p.SetOrigin(lead.pos,false);
            }
            else p.SetOrigin(lead.pos,false);
            p.vel=(0,0,0);
            p.pitch=0;
            p.SetStateLabel("See");
            Spawn("TeleportFog",p.pos+(0,0,8),ALLOW_REPLACE);
            lostTicks=jam=swing=recovery=throwTicks=comboStep=0;
            jogging=false;
            away=0;
        }
        if(p.CountInv("DFGunActive")) { barrage(p); return; }
        if(p.CountInv("DFFlurryActive")) { if(sword) swordTick(p); else flurry(p); return; }
        if(throwTicks>0)
        {
            if(throwAt && throwAt.health>0) p.angle=intercept(p,throwAt,min(9.,p.Distance2D(throwAt)/28.));
            if(!--throwTicks) throwAt=null;
            return;
        }
        if(recovery>0) { recovery--; return; }
        if((foe && !attackable(p,foe)) || (!swing && (level.time+positionID)%5==0))
            foe=threat(p,lead);
        if(away>750 || lostTicks>8 || jam>28) foe=null;
        if(!foe)
        {
            swing=0;
            if(quiet>=16 && comboStep<4) comboStep=0;
            if(++quiet>175 && quiet%35==0 && p.health<DFCombat(EventHandler.Find("DFCombat")).squadCap) p.health++;

            Vector2 path=lead.pos.xy+offset-p.pos.xy;
            if(path.Length()>22)
                advance(p,atan2(path.y,path.x),min(away>320 ? 14. : 8.,path.Length()*.4));
            else { jam=0; jog(p,false); p.vel.xy=(0,0); p.angle=lead.angle; }
            return;
        }
        quiet=0;
        p.target=foe;
        double gap=p.Distance2D(foe)-foe.radius;
        p.angle=p.AngleTo(foe);
        // Let each connected kick chain finish before spending a newly filled meter.
        bool available=!swing && (comboStep==0 || comboStep>=4);
        if(available && p.CountInv("DFChoice"))
        {
            jog(p,false);
            angle=facing=p.angle;
            p.GiveInventory("DFGunActive",1);
            barrage(p);
            return;
        }
        if(available && p.CountInv("DFSwordReady") && startSword(p))
        {
            jogging=false;
            p.TakeInventory("DFSwordReady",1);
            p.TakeInventory("DFCharge",60);
            return;
        }
        if(gap>29)
        {
            advance(p,intercept(p,foe,clamp(gap/9.,1.,6.)),min(10.,gap-23));
            if(!swing || gap>43) { swing=0; return; }
        }
        else { p.vel.xy=(0,0); jog(p,false); jam=0; }
        if(!canFinish(p,foe,true)) { swing=0; foe=null; return; }
        if(available && p.CountInv("DFCharge")>=60)
        {
            p.TakeInventory("DFCharge",60);
            if(foe.health<=30 && foe.FindState("DFCaughtThrow")) throwAt=threat(p,lead,foe);
            if(throwAt)
            {
                foe.target=p;
                foe.SetStateLabel("DFCaughtThrow");
                if(!foe || foe.health<=0) healFinisher(p);
                p.angle=p.AngleTo(throwAt);
                p.SetStateLabel("GrappleThrow");
                throwTicks=30;
                foe=null;
            }
            else
            {
                victim=foe;
                punchTick=0;
                punchDamage=max(1,(foe.health+23)/24);
                p.GiveInventory("DFFlurryActive",1);
                flurry(p);
            }
            return;
        }
        if(available && (comboStep==0 || comboStep==4))
            comboStep=kickArc(p,false,true)>=2 ? 0 : 4;
        // Strike and recovery together match the player's animation lengths.
        static const int windup[]={5,9,6,6,2,2,4};
        static const int lengthTics[]={13,20,19,16,6,6,11};

        if(!swing)
        {
            switch(comboStep)
            {
                case 0: p.SetStateLabel("DFKickOpen"); break;
                case 1: p.SetStateLabel("DFKickSecond"); break;
                case 2: p.SetStateLabel("DFKickThird"); break;
                case 3: p.SetStateLabel("DFKickEnd"); break;
                case 4: p.SetStateLabel("DFJab"); break;
                case 5: p.SetStateLabel("DFCross"); break;
                case 6: p.SetStateLabel("DFHook"); break;
            }
            p.A_StartSound("Punches",CHAN_WEAPON,0,.4);
            swing=windup[comboStep];
            return;
        }
        if(--swing) return;
        int hp=foe.health;
        int stage=comboStep;
        recovery=lengthTics[stage]-windup[stage]-1;
        if(stage<4)
        {
            if(!kickArc(p,stage==3)) return;
            p.A_StartSound(stage==3 ? "HitHard" : "HitLight",CHAN_BODY,0,.5);
        }
        else
        {
            foe.DamageMobj(p,p,stage==6 ? 4 : 3,stage==6 ? 'MediumAttack' : 'LightAttack');
            if(foe && foe.health>=hp) return;
        }
        comboStep=(stage+1)%7;
        if(p.CountInv("DFCharge")<60)
        {
            p.GiveInventory("DFCharge",10);
            if(p.CountInv("DFCharge")==60 && Random[DFBuddy](1,100)<=10) p.GiveInventory("DFSwordReady",1);
        }
        if(p.CountInv("DFPower")>=150) return;
        p.GiveInventory("DFPower",10);
        if(p.CountInv("DFPower")==150)
        {
            int roll=Random[DFBuddy](1,100);
            p.GiveInventory("DFChoice",roll<=55 ? 5 : roll<=80 ? 6 : roll<=98 ? 7 : 8);
        }
    }
