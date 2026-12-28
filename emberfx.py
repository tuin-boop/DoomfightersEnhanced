"""Original pixel-art fireball and impact animation for the barrage."""
from math import atan2, hypot, sin, cos, pi
from struct import pack
from zlib import compress
from chaingun import chunk

def pixel(x,y,k):
    x,y=x-23.5,y-23.5
    a,r=atan2(y,x),hypot(x,y)
    t=k*pi/2
    if k<4:
        swirl=a+r*.105-t*.5
        ridge=sin(5*swirl+t*.5)+.6*sin(8*a+t)+.35*cos(13*a-t)
        edge=15+ridge*2.7
        heat=13-hypot(x-1,y-2)+2*sin(3*swirl-t*.5)+sin(7*a+t)
        if r>edge:
            if r<edge+1.2: return (101,12,30,255)
            if r<22 and cos(9*a+r*.26+t)>.955 and r>17: return (255,157,22,255)
            return (255,39,4,max(0,int(92-(r-edge)*18)))
        if r>edge-1.6: return (208,28,15,255)
    else:
        f=k-4
        spoke=max(abs(cos(a*4+.4)),abs(cos(a*7-.2))*.98)**24
        edge=10+f*2+spoke*(13-2*f)+sin(13*a+t)
        if r>edge or r<f*f*1.72: return (0,0,0,0)
        heat=max(11-r-f*2,edge-r-2*f,5-abs(r-6-f*4)*3)
    palette=[(246,50,5),(255,114,3),(255,191,15),(255,237,79),(255,255,199),(255,255,255)]
    return (*palette[max(0,min(5,int((heat+2)/2.3)))],255)

def build(pkg):
    for k,letter in enumerate("ABCDEFGH"):
        data=b"".join(bytes(1)+b"".join(bytes(pixel(x,y,k)) for x in range(48)) for y in range(48))
        png=bytes.fromhex("89504e470d0a1a0a")+chunk(b"IHDR",pack(">IIBBBBB",48,48,8,6,0,0,0))+chunk(b"grAb",pack(">ii",24,24))+chunk(b"IDAT",compress(data))+chunk(b"IEND",b"")
        pkg.writestr("Sprites/DFEB"+letter+"0.png",png)

    # A short electrical crack with an irregular, decaying low-frequency tail.
    import io, math, random, wave
    rng=random.Random(301)
    sound=io.BytesIO()
    with wave.open(sound,'wb') as wav:
        wav.setparams((1,2,22050,0,'NONE',''))
        low=0.
        samples=bytearray()
        for i in range(11025):
            t=i/22050
            noise=rng.uniform(-1,1)
            low+=.065*(noise-low)
            click=sum(math.exp(-130*(t-k)) for k in (0,.021,.048,.095,.154) if t>=k)
            v=(noise*.57*click+low*1.6+sin(2*pi*(135*t+7*(1-math.exp(-45*t))))*.23)*math.exp(-9*t)
            samples.extend(pack('<h',int(30000*max(-1,min(1,v)))))
        wav.writeframes(samples)
    pkg.writestr('sounds/dfzap.wav',sound.getvalue())
