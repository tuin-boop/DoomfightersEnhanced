"""Faceted ice crystals, wind sound and ice-specific monster deaths."""
from chaingun import chunk
import re, io, random, wave, math, struct, zlib

def death(data):
    # Reuse the monster's own scoring and health-bar cleanup on a shatter kill.
    state=re.search(rb'(?m)^[ \t]*Death\.DFFinish:|^[ \t]*Death:',data)
    if not state:return data
    block=data[state.start():state.start()+600]
    lines=[line.strip() for line in block.splitlines() if b'EnemyHPBar' in line or b'ScorePoint' in line][:2]
    special=b'Death.DFIce:\n    TNT1 A 0 A_NoBlocking\n'+b'\n'.join(lines)
    special+=b'\n    TNT1 A 1 A_KillChildren\n'
    if b'A_BossDeath' in data: special+=b'    TNT1 A 0 A_BossDeath\n'
    return data[:state.start()]+special+b'    Stop\n'+data[state.start():]

def crystal(x,y,frame):
    u,v=x-31.5,y-43.5
    if frame:
        u*=1+.32*frame
        u+=v*(.14 if frame==2 else -.13)
    # Three overlapping ice spires, each with a lit bevel and a translucent face.
    col=(0,0,0,0)
    peaks=[(0,-42,27,42,.06),(-18,-19,10,40,.11),(18,-26,11,40,-.12)] if not frame else [(0,-42,27,40,0)]
    for mid,top,w,base,lean in peaks:
        h=(v-top)/(base-top)
        if not 0<h<1:continue
        a=(u-mid-v*lean)/w
        rim=min(1,h*(3.25 if not frame else 2.1),(1-h)*(7 if not frame else 2.))
        if abs(a)>rim:continue
        facet=a-.23*math.sin(5*h)+.16
        alpha=248 if frame else 95 if mid==0 else 178
        col=(35,121,247,alpha) if facet<0 else (72,218,255,alpha)
        if h<.32: col=(110,242,255,219) if facet<0 else (42,159,255,204)
        if h>.80:col=(38,115,228,alpha+min(35,255-alpha))
        if abs(facet)<.056 or abs(h-.32-.13*a)<.013:col=(173,252,255,220)
        if abs(a)>rim-.075 or .65<a<.76 or .35<h+.25*a<.39:col=(231,255,255,247)
    return col

def build(pkg):
    for k,letter in enumerate("ABCD"):
        raw=b''.join(bytes(1)+b''.join(bytes(crystal(x,y,k)) for x in range(64)) for y in range(88))
        png=bytes.fromhex("89504e470d0a1a0a")+chunk(b'IHDR',struct.pack('>IIBBBBB',64,88,8,6,0,0,0))+chunk(b'grAb',struct.pack('>ii',32,44))+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b'')
        pkg.writestr('Sprites/DFIC'+letter+'0.png',png)
    # Turbulent, transparent wisps that turn as they move down the frost cone.
    raw=bytearray()
    for y in range(-64,64):
        raw.append(0)
        for x in range(-64,64):
            d=math.hypot(x,y)
            a=math.atan2(y,x)
            r=d+3*math.sin(5*a+d*.12)+2*math.cos(9*a-d*.09)
            strand=(1+math.cos(a*3+d*.32))*.5
            w=max(0,1-d/63)**1.35
            alpha=w*(.58+.42*strand)+.47*math.exp(-abs(r-39)*.33)*strand
            raw.extend((28,129+int(97*strand),255,min(255,int(alpha*251))))
    pkg.writestr("Sprites/DFWIA0.png",bytes.fromhex("89504e470d0a1a0a")+chunk(b"IHDR",struct.pack(">IIBBBBB",128,128,8,6,0,0,0))+chunk(b"grAb",struct.pack(">ii",64,64))+chunk(b"IDAT",zlib.compress(raw))+chunk(b"IEND",b""))
    rng=random.Random(679)
    buf=io.BytesIO()
    with wave.open(buf,'wb') as out:
        out.setparams((1,2,22050,0,'NONE',''))
        wind=low=0.
        samples=bytearray()
        for i in range(33075):
            t=i/22050
            wind+=.32*(rng.uniform(-1,1)-wind)
            low+=.07*(wind-low)
            v=(wind-low)*1.12+low*.87+.065*math.sin(6.283*(275*t+114*t*t))
            v*=math.sin(t*math.pi/1.5)**.7*(.8+.2*math.sin(t*16))
            samples.extend(struct.pack('<h',int(30000*max(-1,min(1,v)))))
        out.writeframes(samples)
    pkg.writestr('sounds/dfgale.wav',buf.getvalue())
