    // One ballistic solution drives both the carry guide and the released projectile.
    Array<Actor> arcDots;
    Vector3 barrelHit;
    int lastBarrelAim;
    double barrelYaw, barrelSpeed, barrelRise, barrelStart, barrelGravity, carryView;
    void clearArc()
    {
        for(int i=0;i<arcDots.Size();i++) if(arcDots[i]) arcDots[i].Destroy();
        arcDots.Clear();
    }
    void arcMark(int index,Vector3 where,double size,bool endPoint)
    {
        if(index>=arcDots.Size()) arcDots.Push(null);
        Actor dotActor=arcDots[index];
        if(!dotActor) { dotActor=Spawn("DFArcGuide",where); arcDots[index]=dotActor; }
        if(!dotActor) return;
        dotActor.SetOrigin(where,false);
        dotActor.frame=endPoint ? 1 : 0;
        dotActor.scale=(size,size);
        dotActor.tics=3;
    }
    void aimBarrel(Actor p)
    {
        lastBarrelAim=level.time;
        barrelYaw=p.angle;
        barrelStart=clamp(p.ceilingz-p.pos.z-27,6.,28.);
        barrelSpeed=48.;
        double distance=clamp(1440.-pitch*(pitch>0 ? 53. : 32.),120.,2016.);
        double endZ=-.5;
        FLineTraceData focus;
        Actor enemy=null;
        if(!enemy && assist(p,'df_meleeaim') && abs(pitch)<6 &&
            p.LineTrace(barrelYaw,1650,0,0,22,0,0,focus)) enemy=focus.HitActor;
        if(enemy && enemy.bIsMonster && !enemy.bFriendly && enemy.health>0)
        {
            distance=max(70.,p.Distance2D(enemy)-enemy.radius);
            endZ=enemy.pos.z-p.pos.z+min(12.,enemy.height*.25);
        }
        // Flatten the arc under a low ceiling without shortening the intended throw.
        double ticks=distance/barrelSpeed;
        double room=max(1.,p.ceilingz-p.pos.z-26-max(barrelStart,endZ));
        barrelGravity=clamp(7.*room/(ticks*ticks),.045,.6);
        barrelRise=clamp((endZ-barrelStart)/ticks+barrelGravity*(ticks-1)*.5,-18.,22.);
        Vector2 axis=AngleToVector(barrelYaw,1.);
        double z=barrelStart;
        double vz=barrelRise;
        double reach=0.;
        int count=0;
        for(int i=0;i<56;i++)
        {
            double length=sqrt(barrelSpeed*barrelSpeed+vz*vz);
            double slope=-atan2(vz,barrelSpeed);
            double frac=1.;
            bool blocked=false;
            for(int j=0;j<2;j++)
            {
                FLineTraceData hit;
                if(!p.LineTrace(barrelYaw,length,slope,0,z+(j ? 23.8 : .2),reach,0,hit)) continue;
                if(hit.HitActor && hit.HitActor.species=='Player') continue;
                double f=(hit.Distance-(hit.HitActor || hit.HitType==TRACE_HitWall ? 24. : 0.))/length;
                if(f<=frac) { frac=f; blocked=true; }
            }
            reach=max(1.,reach+barrelSpeed*frac);
            z+=vz*frac;
            vz-=barrelGravity;
            if(blocked) break;
            Vector3 spot=p.pos+(axis*reach,z+10);
            arcMark(count++,spot,clamp((reach+90)*.00048,.16,.85),false);
        }
        barrelHit=p.pos+(axis*reach,z);
        double size=clamp((reach+90)*.00155,.52,3.2);
        arcMark(count++,barrelHit-(axis*3,0)+(0,0,15*size+1),size,true);
        while(arcDots.Size()>count)
        {
            Actor tail=arcDots[arcDots.Size()-1];
            if(tail) tail.Destroy();
            arcDots.Pop();
        }
    }
