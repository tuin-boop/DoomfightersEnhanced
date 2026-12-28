
// Menu-only cast. Use the fighter's model states and Doom sprite frames without
// running damage actions, monster AI or the squad's gameplay controllers.
class DFStageDemon : Actor
{
    Default { +NOINTERACTION +NOBLOCKMAP +NOGRAVITY +INVULNERABLE }
    States { Spawn: TNT1 A -1; Stop; }
}
class DFInferno : DFStageDemon
{
    Actor fighter[4], rival[4];
    int beat;
    void castScene()
    {
        static const string skins[]={"BOSS","TROO","BOS2","SKEL"};
        for(int i=0;i<4;i++)
        {
            Actor f=Spawn("FriendlyMarine",(0,0,0));
            fighter[i]=f;
            f.bInvulnerable=true;
            f.bShootable=false;
            f.bSolid=false;
            f.bNoGravity=true;
            if(!i) f.translation=0;
            if(i==1) f.translation=GetDefaultByType("DFBlueArmor").translation;
            if(i==3) f.translation=GetDefaultByType("DFGoldArmor").translation;
            Actor m=Spawn("DFStageDemon",(0,0,0));
            rival[i]=m;
            m.sprite=GetSpriteIndex(skins[i]);
        }
        for(int i=-1;i<=1;i+=2)
        {
            Spawn("RedTorch",(i*112,222,44));
            Spawn("RedTorch",(i*256,222,60));
            Spawn("EvilEye",(i*198,96,0));
        }
    }
    void flash(Vector3 at,int type)
    {
        Actor fx=Spawn("DFInkBurst",at);
        if(!fx) return;
        if(type==1) fx.SetStateLabel("Green");
        if(type==2) fx.SetStateLabel("Blue");
        if(type==3) fx.SetStateLabel("Red");
        fx.scale=(.33,.33);
        fx.roll=beat*53;
        for(int j=0;j<14;j++)
            DFElite.spark(at,(AngleToVector(j*137.,1+j%4),j%7-2.),j%3 ? 0xff7532 : 0xffef99,4,10);
    }
    void duel(int i)
    {
        Actor f=fighter[i], m=rival[i];
        if(!f || !m) return;
        int t=(beat+i*47)%180;
        Vector2 center=i==0 ? (84,-79) : i==1 ? (4,63) : i==2 ? (117,73) : (-91,-65);
        center+=AngleToVector(beat*1.5+90*i,10.);
        double yaw=(i%2 ? 166. : 9.)+23.*sin(beat*2.+90*i);
        Vector2 axis=AngleToVector(yaw,1.);
        double advance=t<15 ? 34.*(1-t/15.) : t>=158 ? 34.*(t-158)/22. : 0.;
        double recoil=t>=77 && t<108 ? 40.*sin((t-77)*180./31.) : 0.;
        double knock=t>=126 && t<158 ? 50.*sin((t-126)*180./32.) : 0.;
        Vector2 left=center-axis*(23.+advance+recoil);
        Vector2 right=center+axis*(23.+knock);
        f.SetOrigin((left,0),beat>0);
        f.angle=yaw;
        m.SetOrigin((right,knock*.24),beat>0);
        m.angle=yaw+180;
        int walk=(t/5)%4;
        bool hurt=(t>=17 && t<23) || (t>=29 && t<36) || (t>=47 && t<55) || (t>=126 && t<142);
        bool striking=t>=63 && t<=83;
        m.frame=hurt ? (i==3 ? 11 : 7) :
            striking ? (i==3 ? 6 : 4)+min(2,(t-63)/6) : walk;
        if(t==0 || t==93) f.SetStateLabel("DFRun");
        if(t==15) f.SetStateLabel("DFJab");
        if(t==27) f.SetStateLabel("DFCross");
        if(t==38) f.SetStateLabel("DFKickOpen");
        if(t==60 || t==78 || t==138) f.SetStateLabel("See");
        if(t==106) f.SetStateLabel("DFKickSecond");
        if(t==121) f.SetStateLabel("DFKickEnd");
        if(t==17 || t==29 || t==47 || t==126)
        {
            flash((right-axis*15.,t==47 ? 30 : 41),t==126 ? 3 : 0);
            if(t==126)
            {
                Actor sweep=Spawn("DFHurricaneTrail",(left,26));
                if(sweep) sweep.scale=(.16,.16);
            }
        }
        if(t==75)
        {
            Actor claw=Spawn("DFBaronSwing",(center,38));
            if(claw) claw.angle=yaw+180;
        }
        if(t==77) flash((left+axis*10.,34),i==1 ? 2 : 1);
    }
    override void Tick()
    {
        Super.Tick();
        if(gamestate!=GS_TITLELEVEL) { Destroy(); return; }
        if(!beat) castScene();
        for(int i=0;i<4;i++) duel(i);
        double phase=beat*360./1080.;
        Vector2 focus=(8.+13.*sin(phase),-38.);
        double radius=186.+29.*cos(phase*2.);
        double az=270.+14.*sin(phase);
        double h=78.+17.*cos(phase*2.);
        SetOrigin((focus+AngleToVector(az,radius),h),beat>0);
        angle=az+180;
        pitch=atan2(h-40.,radius);
        if(beat%2==0)
            for(int j=0;j<5;j++)
            {
                double x=sin(beat*37.+j*73.)*270.;
                DFElite.spark((x,175.+j*15.,0.),(.42,0,1.9+j*.35),j%2 ? 0xff420b : 0xffac20,3.,50);
            }
        beat++;
    }
}
