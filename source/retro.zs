class DFRetroMenu : OptionMenu
{
    double unit, ox, oy, trim;
    double rowHeight() { return mDesc.mItems.Size()>10 ? 12 : mDesc.mItems.Size()==10 ? 17 : 21; }
    double rowY(int i) { return 49+i*rowHeight()+(mDesc.mItems.Size()==10 && i>=7 ? 13 : 0); }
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
        if(n==10) strip(27,174,326,1,0xff854121);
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
                else if(opt.mValues=='ONOFF') v=val ? "ON" : "OFF";
                else v=String.Format("< %d >",val);
                if(opt.mValues=='ONOFF') tint=val ? Font.CR_GREEN : Font.CR_GRAY;
            }
            else v=">>";
            printAt(SmallFont,v,351,ty,tint,mag,n>10 ? 144 : 102,2);
        }
        strip(18,236-trim,344,1,0xff854121);
        printAt(SmallFont,"< BACK",24,244-trim,Font.CR_GOLD,1.05,55);
        String hint=n==10 ? "SQUAD CHANGES APPLY NEXT MAP" : n>10 ? "ENTER TO BIND    DEL TO CLEAR" : "LEFT / RIGHT TO CHANGE";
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


