"""Adapt original actor and throw states while preserving native boss triggers."""
from pathlib import Path

def patch(name, data):
    poses={'Actors/Cyberdemon.dec':('CYBR','E','F'),
           'Actors/SpiderMastermind.dec':('SPID','A','GH'),
           'Actors/Mancubus.dec':('FATT','G','HI'),
           'Actors/BaronOfHell.dec':('BOSS','E','ABCD')}
    if name in poses:
        sprite,wind,fire=poses[name]
        extra=f"""DFBossWind:
        {sprite} {wind} 2
        Goto See
    DFBossStrike:
        {sprite} {fire} 2 Bright
        Goto See
    """
        # Keep shared Melee/Missile entry points together.
        entry=b'Melee:' if b'Melee:' in data else b'Missile:'
        data=data.replace(entry,extra.encode()+entry,1)
    for monster,sprite,pose,frames in [('Cyberdemon','CYBR','G','HIJKLMNO'),('SpiderMastermind','SPID','I','JKLMNOPQR')]:
        if name=='Actors/'+monster+'.dec':
            states=f"""
    DFCaughtThrow:
        TNT1 A 0 A_GiveToTarget("Grappling{monster}",1)
        TNT1 A 0 A_Die("GrappleThrow")
        Stop
    Death.GrappleThrow:
        TNT1 A 0 A_BossDeath
        TNT1 A 1 A_GiveToTarget("ScorePoint",1000)
        Stop
    """
            data=data.replace(b'Death:',states.encode()+b'Death:',1)
            orbit=Path('source/Actors/BaronOfHell.dec').read_text().split('ACTOR OrbitBaronOfHell {')[1]
            data+=f"""
ACTOR Grappling{monster} : Inventory {{ Inventory.MaxAmount 1 }}
ACTOR {monster}GrappleProjectile : BaronOfHellGrappleProjectile {{
    States {{
    Spawn:
        {sprite} {pose} 1
        Loop
    Death:
        TNT1 A 0 A_Explode(32,112,0)
        TNT1 A 0 A_SpawnItemEx("Kaboom3",0,0,24)
        {sprite} {frames} 4
        {sprite} {chr(ord(frames[-1])+1)} -1
        Stop
    }}
}}
ACTOR Orbit{monster} {{""".encode()+orbit.replace('BOSS H',sprite+' '+pose).encode()
        if name in ('FIGHTER.dec','FRIENDLIES.dec'):
            marker=b'GrappleThrowBaronOfHell:'
            block=data[data.index(marker):data.index(b'GrappleThrowLostSoul:')]
            data=data.replace(marker,block.replace(b'BaronOfHell',monster.encode())+marker,1)
            check=b'A_JumpIfInventory("GrapplingBaronOfHell",1,"GrappleThrowBaronOfHell")'
            data=data.replace(check,check.replace(b'BaronOfHell',monster.encode())+b'\n        TNT1 A 0 '+check,1)
    return data

def effects(pkg):
    from math import atan2, cos, sin, hypot, pi, exp
    from chaingun import chunk
    from struct import pack
    from zlib import compress
    def sprite(code,w,h,top,fn):
        raw=b''.join(bytes(1)+b''.join(bytes(fn(x+.5-w/2,h-y-.5)) for x in range(w)) for y in range(h))
        pkg.writestr('Sprites/'+code+'0.png',bytes.fromhex('89504e470d0a1a0a')+
            chunk(b'IHDR',pack('>IIBBBBB',w,h,8,6,0,0,0))+chunk(b'grAb',pack('>ii',w//2,top))+
            chunk(b'IDAT',compress(raw))+chunk(b'IEND',b''))
    for i,c in enumerate([(65,255,36),(255,114,10),(30,174,255),(255,24,44)]):
        def rune(x,y):
            y-=96
            r=hypot(x,y)
            a=atan2(y,x)
            if r>95:return (0,0,0,0)
            edge=abs(r-86)<1.9 or abs(r-73)<1.2 or abs(r-27)<1.2
            line=(76<r<84 and cos(36*a)>.33) or abs(r*cos((a+pi/6)%(pi/3)-pi/6)-59)<1.35
            tip=abs(sin(a*4))<.035*(r-30) and 31<r<46
            hot=(edge and abs(r-86)<.85) or (tip and r>41)
            return (*((255,250,195) if hot else c),245 if edge or line or tip else int(32+102*exp(-abs(r-80)/8)))
        sprite('DFEX'+chr(65+i),192,192,96,rune)
    def claw(x,y):
        t=y/128
        d=abs(x-12*t*t)/(1+14*(1-t)**.7)
        if d<.32:return (241,255,185,255)
        if d<.88:return (92,255,18,252)
        return (26,253,48,int(210*exp(-3*(d-.88))))
    sprite('DFEXE',64,128,128,claw)
    def pillar(x,y):
        d=abs(x)/(7+26*exp(-y/18)+2*cos(y*.36))
        return (255,245,206,255) if d<.54 else (255,36,13,255) if d<1.6 else (255,8,29,int(224*exp(-(d-1.6)*.86)))
    sprite('DFEXF',128,256,256,pillar)

    # Three tapered strokes with an ink edge and a broken trailing highlight.
    def slashes(x,y):
        y-=80
        for k in (-1,0,1):
            t=(x+k*9)/(108-abs(k)*15)
            if abs(t)>=1: continue
            d=y-(k*23+34*(1-t*t)-18*t-17)
            w=(1-t*t)*(9-abs(k)*1.5)
            if abs(d)<w*.36:return (245,255,190,255)
            if abs(d)<w*.85:return (124,255,19,255)
            if abs(d)<w*1.35:return (12,174,49,255)
            if abs(d)<w*1.67:return (3,42,30,235)
            if abs(d+11)<w*.17 and t<.4:return (165,255,40,255)
        return (0,0,0,0)
    sprite('DFEXG',240,160,80,slashes)
    for k,color in enumerate([(255,103,7),(33,146,255),(255,26,38),(46,242,80)]):
        def flare(x,y):
            y-=96
            r=hypot(x,y)
            a=atan2(y,x)
            # Uneven radial impact lines with two crossing white blades.
            blade=abs(cos(2*a))**64
            streak=abs(cos(7*a+.3))**22*(.6+.34*sin(9*a))
            edge=21+66*max(blade,streak)+4*cos(11*a)
            if r<edge*.54:return (255,255,235,255)
            if r<edge*.76:return tuple((v+255)//2 for v in color)+(255,)
            if r<edge or abs(r-39)<1.9 and sin(4*a)>.1:return (*color,255)
            return (*color,int(190*exp(-r*r/1470)))
        sprite('DFEX'+chr(72+k),192,192,96,flare)
