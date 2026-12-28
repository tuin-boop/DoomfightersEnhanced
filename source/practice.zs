    // Dedicated practice map. Advance only after successful combat actions.
    Actor dummy[3];
    int lesson, strikes, pauseLesson;
    static int IsTraining() { return level.MapName ~== "DFTRAIN"; }
    void practiceHit(int move)
    {
        if(lesson==move && !pauseLesson)
        {
            strikes++;
            if(move>2 || strikes>=3) pauseLesson=18;
        }
    }
    void clearRing()
    {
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
        if(lesson==5)
        {
            if(++pauseLesson==110) p.ACS_NamedExecuteAlways("DFLeaveTraining",0);
            return;
        }
        if(pauseLesson>0)
        {
            if(pauseLesson>1) { pauseLesson--; return; }
            if(p.CountInv("DFFlurryActive") || p.CountInv("DFGunActive") || p.CountInv("cantAttack") ||
                cam.spinAge || cam.sword || cam.hookOwner || cam.dashing) return;
        }
        if(!lesson || pauseLesson==1)
        {
            lesson++;
            clearRing();
            strikes=pauseLesson=0;
            if(lesson==5) return;
            p.SetOrigin((0,-75,0),false);
            p.vel=(0,0,0);
            cam.angle=p.angle=cam.facing=90;
            cam.pitch=13;
            if(lesson==4)
            {
                p.TakeInventory("DFChoice",99);
                p.GiveInventory("DFChoice",6);
                p.GiveInventory("DFPower",150);
            }
        }
        if(lesson==3 && p.CountInv("DFCharge")<60) p.GiveInventory("DFCharge",60);
        if(lesson==4 && p.CountInv("DFGunActive")) { practiceHit(4); return; }
        if(lesson==4 && !pauseLesson && p.CountInv("DFPower")<150)
        {
            p.GiveInventory("DFPower",150);
            p.GiveInventory("DFChoice",6);
        }
        int count=lesson==2 || lesson==4 ? 3 : 1;
        for(int i=0;i<count;i++)
        {
            Actor m=dummy[i];
            if(!m || m.health<=0)
            {
                Vector3 spot=(i==0 ? 0 : i==1 ? -49 : 49,lesson==4 ? 70 : i==0 ? -24 : -19,0);
                if((p.pos.xy-spot.xy).Length()<38) continue;
                m=Actor.Spawn("NewDoomImp",spot);
                if(!m) continue;
                dummy[i]=m;
                m.angle=270;
                m.health=lesson==3 ? 15 : 90;
                m.bNoPain=true;
                m.bDontThrust=true;
                m.tics=1000;
                Actor.Spawn("TeleportFog",spot);
            }
            if(!cam.hookOwner && !p.CountInv("DFFlurryActive"))
            {
                m.vel.xy=(0,0);
                m.tics=1000;
                m.angle=m.AngleTo(p);
            }
        }
    }
