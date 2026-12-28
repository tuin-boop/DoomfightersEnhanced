class DFRetroMenu : OptionMenu
{
    double unit, ox, oy, trim;
    double rowHeight() { if(mDesc.mItems.Size()==11) return 16; return mDesc.mItems.Size()>10 ? 12 : mDesc.mItems.Size()==10 ? 17 : 21; }
    double rowY(int i) { return 49+i*rowHeight()+(mDesc.mItems.Size()==11 && i>=7 ? 7 : 0); }
    void strip(double x,double y,double w,double h,int col)
    {
        Screen.Clear(int(ox+x*unit),int(oy+y*unit),int(ox+(x+w)*unit),int(oy+(y+h)*unit),col);
    }
    void printAt(Font f,String txt,double x,double y,int col,double mag,double maxw,int align=0)
    {
        double w=max(1,f.StringWidth(txt));
        double sx=min(mag,maxw/w);
        Screen.DrawText(f,col,int(ox+(x-align*w*sx*.5)*unit),int(oy+y*unit),txt,
            DTA_ScaleX,sx*unit,DTA_ScaleY,mag*unit);
    }
    override void Drawer()
    {
        unit=min(Screen.GetWidth()/388.,Screen.GetHeight()/290.);
        ox=Screen.GetWidth()*.5-190*unit;
        trim=mDesc.mItems.Size()==2 ? 132 : mDesc.mItems.Size()==5 ? 69 : 0;
        oy=Screen.GetHeight()*.5-(145-trim*.5)*unit;
        strip(4,8,376,280-trim,0xff040304);
        strip(2,5,376,278-trim,0xff716961);
        strip(4,7,372,274-trim,0xff302e30);
        strip(7,10,366,268-trim,0xff0f0d10);
        for(int y=11;y<278-trim;y+=3) strip(7,y,366,1,0xff171517);
        for(int i=0;i<4;i++) {
            double x=i%2 ? 363 : 12;
            double y=i<2 ? 15 : 268-trim;
            strip(x,y,5,5,0xff766d62);
            strip(x,y+2,5,1,0xff1d1816);
        }
        printAt(BigFont,mDesc.mTitle,194,15,Font.CR_UNTRANSLATED,1.35,317,1);
        strip(18,42,344,2,0xff802411);
        strip(18,42,344,1,0xffee8e24);
        int n=mDesc.mItems.Size();
        VisBottom=n-1;
        MaxItems=n;
        if(n==11) strip(27,164,326,1,0xff854121);
        for(int i=0;i<n;i++)
        {
            let item=mDesc.mItems[i];
            bool sel=i==mDesc.mSelectedItem;
            double y=rowY(i);
            double mag=n>10 ? 1.0 : n==10 ? 1.22 : 1.35;
            if(sel) {
                strip(18,y,344,rowHeight()-1,0xff51170e);
                strip(18,y,3,rowHeight()-1,0xffffae30);
                Screen.DrawTexture(TexMan.CheckForTexture("M_SKULL1"),false,ox+(n>10 ? 26 : 23)*unit,oy+(y+1)*unit,
                   DTA_DestWidth,int((n>10 ? 11 : 18)*unit),DTA_DestHeight,int((rowHeight()-3)*unit));
            }
            double ty=y+1.5+(rowHeight()-1-9*mag)*.5;
            printAt(SmallFont,item.mLabel,46,ty,sel ? Font.CR_GOLD : Font.CR_WHITE,mag,n>10 ? 152 : 199);
            String v;
            int tint=Font.CR_GOLD;
            let ctrl=OptionMenuItemControlBase(item);
            let opt=OptionMenuItemOptionBase(item);
            if(ctrl)
            {
                Array<int> keys;
                ctrl.mBindings.GetAllKeysForCommand(keys,ctrl.GetAction());
                v=ctrl.mWaiting ? "PRESS KEY" : keys.Size() ? KeyBindings.NameAllKeys(keys) : "---";
            }
            else if(opt)
            {
                let cv=CVar.FindCVar(opt.GetAction());
                int val=cv ? cv.GetInt() : 0;
                if(opt.GetAction()=='df_marinePartner') v=val==0 ? "OFF" : val==1 ? "1 MARINE" : String.Format("%d MARINES",val);
                else if(opt.GetAction()=='df_maxblood') v=val<0 ? "< AUTO >" : val==0 ? "< OFF >" : String.Format("< %d >",val);
                else if(opt.GetAction()=='df_filter') v=val==1 ? "< PSX >" : val==2 ? "< PS2 >" : val==3 ? "< CRT >" : "< OFF >";
                else if(opt.GetAction()=='df_eliteedge') v=val==1 ? "< RED >" : val==2 ? "< GOLD >" : val==3 ? "< BLACK >" : "< OFF >";
                else if(opt.mValues=='ONOFF') v=val ? "ON" : "OFF";
                else v=String.Format("< %d >",val);
                if(opt.mValues=='ONOFF') tint=val ? Font.CR_GREEN : Font.CR_GRAY;
            }
            else v=">>";
            printAt(SmallFont,v,351,ty,tint,mag,n>10 ? 144 : 102,2);
        }
        strip(18,236-trim,344,1,0xff854121);
        printAt(SmallFont,"< BACK",24,244-trim,Font.CR_GOLD,1.05,55);
        String hint=n==11 ? "SQUAD CHANGES APPLY NEXT MAP" : n>10 ? "ENTER TO BIND    DEL TO CLEAR" : "LEFT / RIGHT TO CHANGE";
        printAt(SmallFont,hint,354,244-trim,Font.CR_GRAY,1.05,260,2);
        printAt(SmallFont,"ORIGINAL MOD BY EDY PAGAZA (ZHEG)",190,262-trim,Font.CR_ORANGE,1.15,325,1);
    }
    override bool MouseEvent(int type,int mx,int my)
    {
        if(unit<=0) return true;
        double x=(mx-ox)/unit,y=(my-oy)/unit;
        if(x<18 || x>362) return true;
        if(y>=238-trim && y<259-trim && x<90 && type==MOUSE_Release) return MenuEvent(MKEY_Back,true);
        for(int i=0;i<mDesc.mItems.Size();i++)
        {
            if(y<rowY(i) || y>=rowY(i)+rowHeight()) continue;
            mDesc.mSelectedItem=i;
            if(type==MOUSE_Release)
            {
                if(OptionMenuItemOptionBase(mDesc.mItems[i])) return MenuEvent(x>245 && x<314 ? MKEY_Left : MKEY_Right,true);
                return MenuEvent(MKEY_Enter,true);
            }
            break;
        }
        return true;
    }
}


class DFGuideMenu : DFRetroMenu
{
    int sheet;
    bool seen;
    override void Drawer()
    {
        if(!seen)
        {
            seen=true;
            CVar.FindCVar("df_tutorialseen").SetBool(true);
        }
        static const String headings[]={"FIRST FIGHT","FINISHERS","CROWD CONTROL","ULTIMATE MOVES"};
        static const String tips[]={
            "Hold to close in and punch one enemy fast.",
            "Hold to sweep a group with a kick combo.",
            "Hold to aim. Look down for a shorter dash.",
            "Hurl an enemy into the crowd. Aim low with forward.",
            "Unleash rapid punches on one enemy, even a boss.",
            "Grab a nearby barrel. Use Flurry to throw it.",
            "Pull a distant enemy off a ledge. Recharges in 5s.",
            "Draw enemies in, then send them flying.",
            "Hold to aim at a monster or ledge. Release to slam.",
            "Get 10 Throw or Flurry kills to unlock dash slashes.",
            "Use the sword 3 times. Press once, then aim the beam.",
            "15 melee hits roll fire, lightning or ice."
        };
        static const String hint[]={
            "Try holding Punch until the first enemy falls.",
            "Keep holding Throw or Flurry to chain saved finishers.",
            "Every kill cuts a second off the kick timer.",
            "The final beam explosion blasts through walls."
        };
        static const String notes[]={
            "Adjust melee assists in Fighter Options.",
            "Six melee hits earn a finisher. Save up to three.",
            "Watch the bars at bottom right for ready moves.",
            "Replay this guide in Fighter Options > Tutorial."
        };
        unit=min(Screen.GetWidth()/394.,Screen.GetHeight()/292.);
        ox=Screen.GetWidth()*.5-192*unit;
        oy=Screen.GetHeight()*.5-145*unit;
        strip(4,8,376,274,0xff060508);
        strip(6,10,372,270,0xff85735b);
        strip(7,11,370,268,0xff151316);
        for(int j=13;j<276;j+=3) strip(8,j,368,1,0xff100e10);
        printAt(SmallFont,"FIGHTER TRAINING",21,20,Font.CR_GOLD,1.08,222);
        printAt(SmallFont,String.Format("0%d / 04",sheet+1),361,20,Font.CR_WHITE,1.08,70,2);
        for(int k=0;k<4;k++) strip(21+k*86,34,82,2,k<=sheet ? 0xffff9824 : 0xff44383a);
        printAt(BigFont,headings[sheet],21,43,Font.CR_UNTRANSLATED,1.25,340);
        for(int i=0;i<3;i++)
        {
            int idx=sheet*3+i;
            int y=71+42*i;
            let ctrl=OptionMenuItemControlBase(mDesc.mItems[idx]);
            Array<int> keys;
            ctrl.mBindings.GetAllKeysForCommand(keys,ctrl.GetAction());
            String label=keys.Size() ? KeyBindings.NameAllKeys(keys,false) : "UNBOUND";
            strip(20,y,343,39,0xff242125);
            strip(20,y,2,39,0xffb53416);
            printAt(SmallFont,ctrl.mLabel,29,y+6,Font.CR_GOLD,1.25,158);
            printAt(SmallFont,label,354,y+6,keys.Size() ? Font.CR_LIGHTBLUE : Font.CR_RED,1.06,161,2);
            printAt(SmallFont,tips[idx],29,y+23,Font.CR_WHITE,1.02,325);
        }
        printAt(SmallFont,notes[sheet],22,204,Font.CR_GRAY,1.03,340);
        printAt(SmallFont,hint[sheet],22,220,Font.CR_ORANGE,1.06,340);
        strip(20,238,343,1,0xff8a4c24);
        printAt(SmallFont,"ESC  CLOSE",23,253,Font.CR_GRAY,1.08,95);
        if(sheet) printAt(SmallFont,"< PREV",188,253,Font.CR_WHITE,1.08,78,1);
        strip(249,244,114,25,0xff6a1a0e);
        printAt(SmallFont,sheet==3 ? "ENTER  DONE" : "ENTER  NEXT >",306,253,Font.CR_GOLD,1.08,106,1);
    }
    override bool MenuEvent(int key,bool controller)
    {
        if(key==MKEY_Back || key==MKEY_Abort) { Close(); return true; }
        if(key==MKEY_Left || key==MKEY_Up) sheet=max(0,sheet-1);
        if(key==MKEY_Right || key==MKEY_Down || key==MKEY_Enter)
        {
            if(sheet==3) Close();
            else sheet++;
        }
        return true;
    }
    override bool MouseEvent(int type,int mx,int my)
    {
        if(type!=MOUSE_Release || unit<=0) return true;
        double x=(mx-ox)/unit,y=(my-oy)/unit;
        if(y>=240 && y<=274 && x>=20 && x<=363)
            return MenuEvent(x<125 ? MKEY_Back : x>=249 ? MKEY_Enter : MKEY_Left,false);
        return true;
    }
}

class DFMainMenu : ListMenu
{
    override void Init(Menu parent, ListMenuDescriptor desc)
    {
        Super.Init(parent,desc);
        if(gamestate==GS_TITLELEVEL)
        {
            DontDim=true;
            DontBlur=true;
            mDesc.mSelectedItem=CVar.FindCVar("df_practiced").GetBool() ? 2 : 3;
        }
    }
    override void Drawer()
    {
        if(gamestate==GS_TITLELEVEL)
        {
            int w=Screen.GetWidth(),h=Screen.GetHeight();
            int edge=int(w*.42);
            Screen.Dim(0x0c0203,.78,0,0,edge,h);
            for(int j=0;j<20;j++)
                Screen.Dim(0x0c0203,.78*(20-j)/20.,edge+j*(w/200),0,w/200,h);
        }
        Super.Drawer();
    }
}
