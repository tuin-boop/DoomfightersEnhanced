    // Only decorative effects enter this queue. Never remove corpses or damaging projectiles.
    Actor bloodPool[1024];
    int bloodLimit, bloodSlot, bloodBurst;
    bool bloodEffect(Actor a)
    {
        return a is "NewFlyingBlood" || a is "NewFlyingBloodTrail" ||
               a is "NewBloodSpot" || a is "NewBloodSpotCeiling" ||
               a is "BloodDrop" || a is "RedBloodSmoke" || a is "NewBlood" ||
               a is "ZombiemanGibsGenerator" || a is "ZombiemanGibbedLegs";
    }
    void updateBloodLimit()
    {
        int setting=CVar.GetCVar("df_maxblood").GetInt();
        int cap=setting<0 ? (liveEnemies>=1000 ? 64 : liveEnemies>=500 ? 128 : 256) : min(1024,setting);
        bloodBurst=0;
        if(cap==bloodLimit) return;
        for(int i=cap;i<bloodLimit;i++)
        {
            if(bloodPool[i]) bloodPool[i].Destroy();
            bloodPool[i]=null;
        }
        bloodLimit=cap;
        bloodSlot=0;
    }
    void trackBlood(Actor a)
    {
        // Limit burst work too. Trails are expendable when many hits land together.
        if(!bloodLimit || bloodBurst>=max(8,bloodLimit/4) ||
           (a is "NewFlyingBloodTrail" && bloodBurst>=max(4,bloodLimit/8)))
        {
            a.Destroy();
            return;
        }
        bloodBurst++;
        Actor oldest=bloodPool[bloodSlot];
        bloodPool[bloodSlot]=a;
        bloodSlot=(bloodSlot+1)%bloodLimit;
        if(oldest) oldest.Destroy();
    }
