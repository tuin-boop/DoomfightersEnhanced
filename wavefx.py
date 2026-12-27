"""Energy sprites and a two-handed windup built on the supplied fighter mesh."""
from chaingun import P,U,chunk
from pathlib import Path
import math,zlib

def model():
    return ("""Model DoomguyPlayer {
    Path "Models/Doomguy/"
    Model 0 "dfwave.md3"
    SurfaceSkin 0 0 "doomguyTexture.png"
    INTERPOLATEDOUBLEDFRAMES
"""+''.join(f'    FrameIndex DFKM {chr(65+i)} 0 {i}\n' for i in range(12))+'}\n').encode()

def build(base,out):
    b=base.read('Models/Doomguy/idle.md3')
    off=U('<i',b,100)[0]
    a=U('<10i',b,off+68)
    assert a[3]==843
    frames=[]
    for f in range(12):
        charge=min(1.,f/4)
        thrust=max(0.,(f-5)/6)
        pose=[]
        for i in range(843):
            x,y,z,n=U('<hhhH',b,off+a[8]+8*i)
            x/=64;y/=64;z/=64
            def sat(d): return min(1.,max(0.,d))
            # Shoulder, elbow and glove weights. Pull the orb to the right hip,
            # then extend both arms together and brace over the front leg.
            if 206<=i<=283 and y<-2:
                w=sat((x+1)/10)
                if i in (230,231,232,233,246,247,254,255):w=.34
                x+=w*charge*(4+16*thrust)
                y+=w*charge*(-8+10*thrust)
                z+=w*charge*(-14+10*thrust)
            elif 439<=i<=519:
                w=sat((x-6)/13)
                x+=w*charge*(-1+10*thrust)
                y+=w*charge*(-8+11*thrust)
                z+=w*charge*(-7+2*thrust)
            lower=sat((36-z)/30)
            y+=lower*charge*(-6 if y<0 else 5)
            z-=charge*(1-lower)*(4-2*thrust)
            x+=charge*sat((z-34)/24)*(-2+5*thrust)
            pose.append(P('<hhhH',round(x*64),round(y*64),round(z*64),n))
        frames.append(b''.join(pose))
        out.writestr('Sprites/DFKM'+chr(65+f)+'0',base.read('Sprites/SFX/DMG1A0'))
    surf=P('<4s64s10i',b'IDP3',b'fighter',0,12,*a[2:9],a[8]+12*843*8)+b[off+108:off+a[8]]+b''.join(frames)
    so=108+56*12
    hdr=P('<4si64s9i',b'IDP3',15,b'dfwave',0,12,0,1,0,108,so,so,so+len(surf))
    out.writestr('Models/Doomguy/dfwave.md3',hdr+P('<10f16s',-28,-32,-5,50,32,80,10,0,36,85,b'wave')*12+surf)
    out.write('source/kame.wav','sounds/dfkame.wav')
    for kind in range(3):
        data=bytearray()
        for y in range(128):
            data.append(0)
            for x in range(128):
                u,v=(x-63.5)/64,(y-63.5)/64
                r=math.hypot(u,v)
                theta=math.atan2(v,u)
                if kind==2:
                    d=abs(r-.79-.01*math.sin(11*theta))
                    rgba=(100,220,255,255*math.exp(-d*43))
                else:
                    d=r*(1+.035*math.sin(theta*9)+.02*math.sin(17*theta)) if kind==0 else r
                    core=sat((.5-d)*9)
                    hot=sat((.69-d)*6)
                    rgba=(9+246*core,60+182*hot,255,255*sat((1-d)**2*5) if d<1 else 0)
                data.extend(round(c) for c in rgba)
        out.writestr('Sprites/DFK'+('O','L','R')[kind]+'A0.png',b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',P('>IIBBBBB',128,128,8,6,0,0,0))+chunk(b'grAb',P('>ii',64,64))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b''))
