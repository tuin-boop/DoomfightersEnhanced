    // DFTRAIN only. Numbered in the same order as practicePanel.
    Actor dummy[3], practiceBarrel;
    int lesson, strikes, pauseLesson;
    bool skipped;
    static int IsTraining() { return level.MapName ~== "DFTRAIN"; }
    void practiceHit(int move)
    {
        if(lesson!=move || pauseLesson) return;
        strikes++;
        if(move>2 || strikes>=3) pauseLesson=move==5 ? 65 : 23;
    }
    void clearRing()
    {
        if(practiceBarrel) practiceBarrel.Destroy();
        practiceBarrel=null;
        for(int i=0;i<3;i++)
        {
            if(dummy[i] && dummy[i].health>0) dummy[i].Destroy();
            dummy[i]=null;
        }
    }
    void practiceTick()
    {
        Actor p=players[0].mo;
        let cam=DFEView(players[0].camera);
        if(!p || !cam || level.time<6) return;
        p.bInvulnerable=true;
        if(lesson==16)
        {
            if(++pauseLesson==110) p.ACS_NamedExecuteAlways("DFLeaveTraining",0);
            return;
        }
        bool active=p.CountInv("DFFlurryActive") || p.CountInv("DFGunActive") ||
            cam.spinAge || cam.sword || cam.hookOwner || cam.dashing || cam.dashAiming ||
            cam.airborne || cam.impactAge || cam.waveAge || cam.windAge;
        if(!pauseLesson && lesson && (p.GetPlayerInput(INPUT_BUTTONS) & ~p.GetPlayerInput(INPUT_OLDBUTTONS) & BT_USE))
        {
            skipped=true;
            pauseLesson=10;
            if(p.CountInv("ExplosiveBarrelEquipped")) p.GiveInventory("ThrowAction",1);
        }
        if(!pauseLesson)
        {
            if(cam.dashImpact>0 && level.time-cam.dashImpact<4) practiceHit(7);
            if(cam.spinAge) practiceHit(8);
            if(cam.impactAge) practiceHit(9);
            if(cam.gunTime && cam.fireCount) practiceHit(cam.frost ? 12 : cam.lightning ? 11 : 10);
            if(cam.sword) practiceHit(14);
            if(cam.waveAge) practiceHit(15);
        }
        if(pauseLesson>0)
        {
            if(pauseLesson>1) { pauseLesson--; return; }
            if(active || p.CountInv("cantAttack") || p.CountInv("ExplosiveBarrelEquipped")) return;
        }
        if(!lesson || pauseLesson==1)
        {
            lesson++;
            clearRing();
            skipped=false;
            strikes=pauseLesson=0;
            cam.stopWalk(p);
            cam.repeatMove=0;
            cam.requestedTarget=null;
            p.TakeInventory("DFCharge",180);
            p.TakeInventory("DFPower",150);
            p.TakeInventory("DFChoice",8);
            p.TakeInventory("DFFatalities",10);
            p.TakeInventory("DFWaveCharge",3);
            if(lesson==16) return;
            p.SetOrigin((0,-75,0),false);
            p.vel=(0,0,0);
            cam.angle=p.angle=cam.facing=90;
            cam.pitch=lesson>=5 ? 4 : 13;
            cam.dashReady=cam.hookNext=cam.spinReady=cam.leapReady=level.time;
            p.health=p.player.health=p.GetMaxHealth(true);
        }
        if(active) return;
        if(lesson==3 || lesson==4 || lesson==13)
        {
            if(p.CountInv("DFCharge")<60) p.GiveInventory("DFCharge",60);
        }
        if(lesson==5 && !practiceBarrel && !p.CountInv("ExplosiveBarrelEquipped") && !p.CountInv("DFBarrelWindup"))
            practiceBarrel=Actor.Spawn("NewExplosiveBarrel",(0,-29,0));
        if(lesson>=10 && lesson<=12)
        {
            if(p.CountInv("DFChoice")!=lesson-5)
            {
                p.TakeInventory("DFChoice",8);
                p.GiveInventory("DFChoice",lesson-5);
            }
            if(p.CountInv("DFPower")<150) p.GiveInventory("DFPower",150);
        }
        if(lesson==14 && p.CountInv("DFFatalities")<10) p.GiveInventory("DFFatalities",10);
        if(lesson==15 && p.CountInv("DFWaveCharge")<3) p.GiveInventory("DFWaveCharge",3);
        bool close=lesson<=4 || lesson==8 || lesson==13;
        int count=lesson==1 || lesson==3 || lesson==6 || lesson==13 ? 1 : 3;
        for(int i=0;i<count;i++)
        {
            Actor m=dummy[i];
            if(!m || m.health<=0)
            {
                double y=close && !(lesson==4 && i) ? (i==0 ? -24 : -19) : 72;
                Vector3 spot=(i==0 ? 0 : i==1 ? -52 : 52,y,0);
                if((p.pos.xy-spot.xy).Length()<38) continue;
                m=Actor.Spawn(lesson==13 ? "NewBaronOfHell" : "NewDoomImp",spot);
                if(!m) continue;
                dummy[i]=m;
                m.angle=270;
                m.health=lesson==3 || lesson==4 ? 15 : 90;
                m.bNoPain=true;
                m.bDontThrust=true;
                m.tics=1000;
                Actor.Spawn("TeleportFog",spot);
                if(lesson==13) DFElite.attach(m);
            }
            if(lesson==13)
            {
                let elite=DFElite.getElite(m);
                if(elite) { m.health=min(m.health,elite.cap/4); elite.cooldown=100; }
            }
            m.vel.xy=(0,0);
            m.tics=1000;
            m.angle=m.AngleTo(p);
        }
    }
