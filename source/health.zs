    int liveEnemies, squadCap;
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
        if(!killer || !killer.player) return;
        DFEView cam=DFEView(killer.player.camera);
        if(cam && cam.spinReady>level.time)
            cam.spinReady=max(level.time,cam.spinReady-35);
    }
    override void WorldThingRevived(WorldEvent e)
    {
        if(enemyKind(e.Thing)) liveEnemies++;
    }
    override void WorldThingDestroyed(WorldEvent e)
    {
        if(enemyKind(e.Thing) && e.Thing.health>0) liveEnemies=max(0,liveEnemies-1);
    }
    override void WorldTick()
    {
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

