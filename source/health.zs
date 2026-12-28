    int liveEnemies, squadCap;
    Array<Actor> waitingElites;
    int seenByKind[5], promotedByKind[5];
    Actor eliteRoster[40];
    void assignElites()
    {
        if(!waitingElites.Size()) return;
        Array<Actor> wave;
        for(int id=1;id<=4;id++)
        {
            wave.Clear();
            if(promotedByKind[id]>=8) continue;
            for(int j=0;j<waitingElites.Size();j++)
            {
                Actor m=waitingElites[j];
                if(m && m.health>0 && !m.bFriendly && DFElite.speciesID(m)==id) wave.Push(m);
            }
            int n=wave.Size();
            seenByKind[id]+=n;
            int slots=min(n,min(8,2+seenByKind[id]/10)-promotedByKind[id]);
            // Spread promotions across this species' spawn order within the wave.
            for(int i=0;i<slots;i++)
            {
                Actor pick=wave[(2*i+1)*n/(2*slots)];
                DFElite.attach(pick);
                eliteRoster[id*8+promotedByKind[id]]=pick;
                promotedByKind[id]++;
            }
        }
        waitingElites.Clear();
    }
    void scaleFighter(Actor p)
    {
        if(!p || p.health<=0) return;
        DFHealthScale stats=DFHealthScale(p.FindInventory("DFHealthScale"));
        if(!stats)
        {
            p.GiveInventory("DFHealthScale",1);
            stats=DFHealthScale(p.FindInventory("DFHealthScale"));
        }
        if(stats) stats.adjust(p,squadCap);
    }
    bool enemyKind(Actor m)
    {
        return m && m.bIsMonster && !m.bFriendly && !m.player &&
            m.species!='Player' && m.GetClassName()!='ChaseCam';
    }
    override void WorldThingDied(WorldEvent e)
    {
        if(!enemyKind(e.Thing)) return;
        liveEnemies=max(0,liveEnemies-1);
        Actor killer=e.DamageSource;
        if(!killer) killer=e.Thing.target;
        if(DFElite.getElite(e.Thing) && killer && (killer.player || DFMarinePawn(killer)))
        {
            Actor lead=killer;
            if(!killer.player) lead=players[0].mo;
            if(lead && lead.player && lead.health>0 && lead.Distance3D(e.Thing)<650 && lead.CheckSight(e.Thing))
            {
                let view=DFEView(lead.player.camera);
                if(view && !view.killBeat) view.killBeat=17;
            }
        }
        if(!killer || !killer.player) return;
        DFEView cam=DFEView(killer.player.camera);
        if(cam && cam.spinReady>level.time)
            cam.spinReady=max(level.time,cam.spinReady-35);
    }
    override void WorldThingRevived(WorldEvent e)
    {
        if(enemyKind(e.Thing))
        {
            liveEnemies++;
            // Resurrection preserves the original selection without spending another slot.
            int id=DFElite.speciesID(e.Thing);
            if(id) for(int i=0;i<promotedByKind[id];i++)
                if(eliteRoster[id*8+i]==e.Thing) { DFElite.attach(e.Thing); break; }
        }
    }
    override void WorldThingDestroyed(WorldEvent e)
    {
        if(enemyKind(e.Thing) && e.Thing.health>0) liveEnemies=max(0,liveEnemies-1);
    }
    override void WorldTick()
    {
        if(gamestate==GS_TITLELEVEL) return;
        if(IsTraining()) practiceTick();
        assignElites();
        // Events cover waves and deaths. Occasionally reconcile changes in allegiance.
        if(level.time==1 || (level.time>1 && level.time%350==0))
        {
            liveEnemies=0;
            ThinkerIterator it=ThinkerIterator.Create("Actor");
            Actor m;
            while((m=Actor(it.Next()))) if(enemyKind(m) && m.health>0) liveEnemies++;
        }
        updateBloodLimit();
        squadCap=100+20*(liveEnemies/100);
        for(int i=0;i<MAXPLAYERS;i++)
            if(playeringame[i]) scaleFighter(players[i].mo);
        for(int i=0;i<3;i++)
            if(team[i]) scaleFighter(team[i].marine);
    }
    static int HealFighter(int slot,int points,int multiplier)
    {
        if(slot<0 || slot>=MAXPLAYERS) return 0;
        Actor p=players[slot].mo;
        if(!p || p.health<=0) return 0;
        int cap=multiplier ? p.GetMaxHealth(true)*multiplier : p.GetMaxHealth(true)/2;
        if(p.health>=cap) return 0;
        p.health=min(cap,p.health+points);
        p.player.health=p.health;
        return 1;
    }

