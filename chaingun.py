"""Build the held, animated version of Cheello's Voxel Doom 2.4 arsenal."""
from struct import pack as P,unpack_from as U
import math,zipfile,zlib,os
from pathlib import Path
def chunk(tag,b):
    return P('>I',len(b))+tag+b+P('>I',zlib.crc32(tag+b)&0xffffffff)
# KVX, state prefix, name, orientation, X mount, height, scale, bore, recoil, period, selection weight
GEAR=[
 ("PISTA","DFPI","Pistol",0,16,52,.73,3,1.9,9,22),
 ("CSAWA","DFSA","Chainsaw",1,10,47,.80,14,.9,3,15),
 ("SHOTA","DFSG","Shotgun",0,3,52,.81,2,3.8,32,20),
 ("SGN2A","DFSS","Super Shotgun",0,4,52,.89,2,5.0,52,13),
 ("MGUNA","DFGN","Chaingun",0,13.5,52,.82,6,.9,3,14),
 ("LAUNA","DFRL","Rocket Launcher",2,4,54,.88,6,3.4,43,8),
 ("PLASA","DFPL","Plasma Rifle",0,13,52,.83,6,1.1,4,6),
 ("BFUGA","DFBG","BFG 9000",2,13,48,.75,22,4,48,2),
]
def build(base,out):
    with zipfile.ZipFile(os.environ.get('VOXEL_DOOM',str(Path.home()/'Downloads/VoxelDoom_v2.4.pk3'))) as v:
        out.writestr('licenses/VoxelDoom.txt',v.read('LICENSE'))
        for spec in GEAR:
            name=next(n for n in v.namelist() if n.endswith('/'+spec[0]+'.kvx'))
            weapon(base,out,v.read(name),*spec)
def weapon(base,out,d,code,prefix,name,orientation,mount_x,mount_z,scale,bore,kick,period,weighting):
    rotating=code=='MGUNA'
    mount_y=-1.5
    _,nx,ny,nz=U('<4i',d)

    vox={}; flags={}
    for x in range(nx):
        for y in range(ny):
            i,j=U('<HH',d,28+(nx+1)*4+(x*(ny+1)+y)*2)
            baseoff=28+U('<i',d,28+x*4)[0]
            while i<j:
                z,c,f=d[baseoff+i:baseoff+i+3]
                for k in range(c): vox[x,y,z+k]=d[baseoff+i+3+k]; flags[x,y,z+k]=f
                i+=3+c
    # Solid palette tiles with padded edges for hardware filtering.
    pal=d[-768:]
    # Bake per-voxel colors into face patches so coplanar voxels share vertices.
    size=1024
    pixels=bytearray(size*size*3)
    ox=oy=row=0
    pad=2
    unit=3
    # Store only exposed KVX faces, sealing the receiver at the moving joint.
    faces={}
    for xyz,col in vox.items():
        for axis in range(3):
            for sign in (-1,1):
                q=list(xyz);q[axis]+=sign
                if tuple(q) in vox and (not rotating or (xyz[0]>=35)==(q[0]>=35)):continue
                if not (flags[xyz] & (1<<(axis*2+int(sign>0)))) and not (rotating and axis==0 and min(q[0],xyz[0])==34):continue
                a,b=(axis+1)%3,(axis+2)%3
                key=(axis,sign,xyz[axis]+int(sign>0),rotating and xyz[0]>=35)
                faces.setdefault(key,{})[xyz[a],xyz[b]]=col
    verts=[];tris=[];uv=[]
    for (axis,sign,pos,spin),colors in faces.items():
        cells=set(colors)
        while cells:
            u,v=min(cells);w=h=1
            while (u+w,v) in cells:w+=1
            while all((u+t,v+h) in cells for t in range(w)):h+=1
            cells.difference_update((u+i,v+j) for i in range(w) for j in range(h))
            width=w*unit+pad*2; height=h*unit+pad*2
            if ox+width>size:
                ox=0;oy+=row;row=0
            row=max(row,height)
            assert oy+height<=size
            for yy in range(height):
                for xx in range(width):
                    i=colors[u+min(w-1,max(0,(xx-pad)//unit)),v+min(h-1,max(0,(yy-pad)//unit))]
                    start=3*((oy+yy)*size+ox+xx)
                    pixels[start:start+3]=bytes(round(c*255/63) for c in pal[i*3:i*3+3])
            idx=len(verts)
            for x1,y1 in [(0,0),(w,0),(w,h),(0,h)]:
                q=[0]*3;q[axis]=pos;q[(axis+1)%3]=u+x1;q[(axis+2)%3]=v+y1
                normal=[0.]*3;normal[axis]=sign
                verts.append((q,normal,spin))
                uv.append(P('<2f',(ox+pad+x1*unit)/size,(oy+pad+y1*unit)/size))
            ox+=width
            for tri in [(0,2,1),(2,0,3)]:
                tris.append(P('<3i',*(idx+i for i in (tri if sign>0 else tri[::-1]))))
    rows=b''.join(b'\0'+pixels[y*size*3:(y+1)*size*3] for y in range(size))
    png=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',P('>IIBBBBB',size,size,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(rows))+chunk(b'IEND',b'')
    out.writestr('Models/Doomguy/'+code+'.png',png)
    idle=base.read('Models/Doomguy/idle.md3')
    off=U('<i',idle,100)[0]
    a=U('<10i',idle,off+68)
    assert U('<i',idle,80)[0]==0
    # Local weapon mount in player model units, independent of the skin.

    frames=20 if rotating else 12
    armed=[];gun=[];bounds=[]
    for f in range(frames):
        # Four frames to raise, twelve firing frames, four to lower.
        rise=max(0,4-f,f-(frames-5))/4
        recoil=kick*(float(f%3==1) if rotating else [1,.62,.20,0][(f-4)%4]) if not rise else 0
        if code=="CSAWA": recoil=math.sin(f*math.pi/2)*1.3
        low=(52-mount_z)*.65
        short=code=="PISTA"
        rot=math.radians(30*(f-4))
        co,si=math.cos(rot),math.sin(rot)
        for i in range(a[3]):
            x,y,z,n=U('<hhhH',idle,off+a[8]+8*i)
            x/=64;y/=64;z/=64
            # Separate wrist groups of the supplied idle mesh. Blend from elbow to grip.
            if 229<=i<=283 and x>0:
                # Rotate forearm and glove as one piece about the elbow.
                joint=(i in (230,231,232,233,246,247,254,255))
                bend=math.radians(26+rise*34)
                xx,zz=x-3,z-46
                x=5+(2 if short else 0)+xx*math.cos(bend)+zz*math.sin(bend)-recoil*.68-rise*3
                z=41-low+zz*math.cos(bend)-xx*math.sin(bend)-rise*6
                y+=2 if joint else 4
            elif 439<=i<=519:
                w=min(1,max(0,(x-10)/8))
                x+=w*((2 if short else 9)-recoil-4*rise)
                y-=w*(4 if short else 2)
                z-=w*(9+low+12*rise)
            armed.append(P('<hhhH',round(x*64),round(y*64),round(z*64),n))
        for (x,y,z),(dx,dy,dz),spin in verts:
            if orientation==0:
                y=ny/2-y;dy=-dy
            elif orientation==1:
                x,y,dx,dy=y,x-nx/2,dy,dx
            else:
                x,y,dx,dy=ny-y,nx/2-x,-dy,-dx
            z=bore-z;dz=-dz
            if spin:
                y,z=y*co-z*si,y*si+z*co
                dy,dz=dy*co-dz*si,dy*si+dz*co
            norm=(round(math.atan2(dy,dx)*128/math.pi)&255)<<8 | (round(math.acos(dz)*128/math.pi)&255)
            gun.append(P('<hhhH',round((mount_x+scale*x-recoil-4*rise)*64),round((mount_y+scale*y)*64),round((mount_z+scale*z-14*rise)*64),norm))
        bounds.append(P('<10f16s',-24,-26,-4,60,26,78,15,0,37,75,b'chain'))
    def surface(name,nt,nv,tri,uv,xyz):
        shader=108+len(tri); st=shader+68; vs=st+len(uv)
        return P('<4s64s10i',b'IDP3',name,0,frames,1,nv,nt,108,shader,st,vs,vs+len(xyz))+tri+P("<64si",name,0)+uv+xyz
    body=surface(b'fighter',a[4],a[3],idle[off+a[5]:off+a[5]+12*a[4]],idle[off+a[7]:off+a[7]+8*a[3]],b''.join(armed))
    steel=surface(b'cheello_mgun',len(tris),len(verts),b''.join(tris),b''.join(uv),b''.join(gun))
    so=108+56*frames
    hdr=P('<4si64s9i',b'IDP3',15,b'chaingun',0,frames,0,2,0,108,so,so,so+len(body)+len(steel))
    out.writestr('Models/Doomguy/'+code+'.md3',hdr+b''.join(bounds)+body+steel)
    for i in range(frames):
        out.writestr('Sprites/'+prefix+chr(65+i)+'0',base.read('Sprites/SFX/DMG1A0'))
    print(name,len(verts),'vertices',len(tris),'triangles')

def models():
    text=''
    for code,prefix,*_ in GEAR:
        text+=f"""
Model DoomguyPlayer {{
    Path "Models/Doomguy/"
    Model 0 "{code}.md3"
    SurfaceSkin 0 0 "doomguyTexture.png"
    SurfaceSkin 0 1 "{code}.png"
    INTERPOLATEDOUBLEDFRAMES
"""
        for i in range(20 if code=='MGUNA' else 12):
            text+=f"    FrameIndex {prefix} {chr(65+i)} 0 {i}\n"
        text+="}\n"
    return text.encode()

def flash(base,out):
    """Three-dimensional muzzle plume. Local X runs out of the bore."""
    verts=[];tri=[];uv=[]
    def spike(start,tip,radius,tile):
        index=len(verts)
        for k in range(6):
            a=k*math.pi/3
            verts.append((start[0],start[1]+radius*math.cos(a),start[2]+radius*math.sin(a)))
        verts.append(tip)
        verts.append((start[0]-radius,start[1],start[2]))
        for k in range(6):
            i=index+k;j=index+(k+1)%6
            tri.extend([(i,j,index+6),(j,i,index+7)])
        for k in range(8):
            uv.append(((tile+.5+.12*math.cos(k))/3,.5+.13*math.sin(k)))
    spike((3,0,0),(23,0,0),3.7,1)
    spike((3,0,0),(14,0,0),4.3,0)
    for k in range(9):
        a=k*math.pi*2/9
        r=[6,10,7,9,5,8,7,10,6][k]
        spike((3,2*math.cos(a),2*math.sin(a)),(8+(k*5)%11,r*math.cos(a),r*math.sin(a)),1.9,1 if k%2 else 2)
    raw=b''.join(b'\0'+b''.join(bytes(c)*16 for c in [(255,254,182),(255,158,28),(255,69,5)]) for y in range(16))
    out.writestr('Models/Doomguy/heat.png',b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',P('>IIBBBBB',48,16,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b''))
    for label,colors in [('ion',[(205,255,255),(35,174,255),(20,38,255)]),('nova',[(228,255,181),(90,254,45),(4,174,8)])]:
        raw=b''.join(b'\0'+b''.join(bytes(c)*16 for c in colors) for y in range(16))
        out.writestr('Models/Doomguy/'+label+'.png',b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',P('>IIBBBBB',48,16,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b''))
    data=b''.join(P('<3i' ,c,b,a) for a,b,c in tri)+P('<64si',b'heat',0)+b''.join(P('<2f',*v) for v in uv)+b''.join(P('<3hH',*(round(x*64) for x in v),0) for v in verts)
    st=108+12*len(tri)
    surf=P('<4s64s10i',b'IDP3',b'heat',0,1,1,len(verts),len(tri),108,st,st+68,st+68+8*len(verts),108+len(data))+data
    hdr=P('<4si64s9i',b'IDP3',15,b'heat',0,1,0,1,0,108,164,164,164+len(surf))
    out.writestr('Models/Doomguy/heat.md3',hdr+P('<10f16s',-6,-12,-12,25,12,12,8,0,0,30,b'flash')+surf)
    out.writestr('Sprites/DFMZA0',base.read('Sprites/SFX/DMG1A0'))

def meters(pkg):
    """Match the stock metal frame and reserve a fixed dark track for each meter."""
    def panel(name,w,h,pixel):
        data=b''.join(b'\0'+b''.join(bytes(pixel(x,y)) for x in range(w)) for y in range(h))
        pkg.writestr('Graphics/HUD/'+name+'.png',b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',P('>IIBBBBB',w,h,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b''))
    def casing(w,h,accent):
        def pixel(x,y):
            edge=min(x,y,w-1-x,h-1-y,x+y-3,w+h-5-x-y)
            if edge<0:return (0,0,0,0)
            if edge==0:return (9,10,12,255)
            if edge==1:return (118,113,102,255) if y<2 or x<2 else (59,55,49,255)
            if y==2 and x in range(6,w-6):return (*accent,255)
            if y==h-3 and x>w-23 and (x+y)%5<3:return (*accent,255)
            c=16+int((h-y)*.34)
            return (c,c+1,c+2,235)
        return pixel
    panel('DFDECK',172,44,casing(172,44,(174,126,56)))
    panel('DFTARGET',172,37,casing(172,37,(151,49,29)))
    # Manga-style ink slash, speed lines and hand-drawn slanted multipliers.
    def stack(n):
        ink=(16,8,26,255)
        scarlet=(245,37,48,255)
        gold=(255,194,41,255)
        white=(255,251,222,255)
        dots={}
        def polygon(points,c):
            for y in range(min(v for _,v in points),max(v for _,v in points)):
                cuts=sorted(round(x+(y-v)*(b-x)/(w-v)) for (x,v),(b,w) in zip(points,points[1:]+points[:1]) if min(v,w)<=y<max(v,w))
                for a,b in zip(cuts[::2],cuts[1::2]):
                    for x in range(a,b): dots[x,y]=c
        polygon([(1,49),(54,33),(28,32),(132,22),(119,8),(165,19),(209,1),(190,28),(213,29),(191,46),(209,64),(159,60),(164,80),(134,69),(21,84),(55,68),(4,70),(33,58)],ink)
        polygon([(9,52),(135,25),(129,15),(165,25),(204,6),(176,45),(201,59),(161,53),(161,74),(138,64),(39,79),(66,65),(14,67),(56,55)],scarlet)
        polygon([(1,55),(184,27),(148,59),(15,74),(41,64),(5,63),(35,57)],ink)
        polygon([(28,42),(143,20),(90,33)],gold)
        polygon([(46,76),(146,58),(141,66)],gold)
        polygon([(39,82),(123,74),(18,87)],scarlet)
        for y in (22,28,34):
            polygon([(2,y+7),(88-y,y-1),(66-y,y+4)],scarlet)
        letters={'F':(31,16,16,30,16,16,16),'I':(7,2,2,2,2,2,7),'N':(17,25,25,21,19,19,17),'S':(31,16,16,31,1,1,31),'H':(17,17,17,31,17,17,17)}
        x=25
        for char in 'FINISH':
            width=3 if char=='I' else 5
            for j,row in enumerate(letters[char]):
                for k in range(width):
                    if row&(1<<(width-k-1)):
                        for a in range(3):
                            for b in range(3):
                                xx=x+3*k+a+5-j
                                dots[xx,53+3*j+b-xx//7]=white if j<4 else gold
            x+=3*width+2
        bg=dots
        dots={}
        polygon([(121,33),(132,32),(139,42),(150,29),(162,28),(145,49),(153,63),(141,65),(135,56),(124,68),(111,69),(129,49)],white)
        digit=[[(164,22),(181,12),(196,10),(183,68),(164,71),(174,32),(161,38)],
               [(164,22),(176,13),(199,10),(206,18),(202,36),(175,55),(198,51),(195,65),(152,72),(156,53),(187,31),(188,25),(179,26),(176,33),(161,35)],
               [(164,17),(200,10),(206,17),(202,32),(193,38),(199,43),(195,61),(185,68),(152,73),(156,58),(179,54),(181,46),(166,49),(169,37),(185,34),(187,26),(161,30)]][n-1]
        polygon(digit,gold)
        fg=dots
        dots=bg
        for radius,dy,col in [(6,4,ink),(5,0,ink),(2,0,white)]:
            for x,y in fg:
                for i in range(-radius,radius+1):
                    for j in range(-radius,radius+1):
                        if i*i+j*j<=radius*radius:dots[x+i,y+j+dy]=col
        for (x,y),c in fg.items():
            dots[x,y]=white if y<30 else gold if y<47 else (255,111,12,255) if y<57 else scarlet
        for x,y,r in [(155,17,11),(202,47,8),(104,70,6)]:
            polygon([(x,y-r),(x+2,y-2),(x+r,y),(x+2,y+2),(x,y+r),(x-2,y+2),(x-r,y),(x-2,y-2)],white)
        panel('DFSTK'+str(n),214,88,lambda x,y:dots.get((x,y),(0,0,0,0)))
    for n in range(1,4):stack(n)

    # Bottom-right cooldowns use the same metal border and palette as the score deck.
    def powerdeck(x,y):
        if 5<=x<=21 and 5<=y<=120 and (y-5)%20<16:
            v=(y-5)%20
            u=x-5
            if min(u,16-u,v,15-v)==0:return (60,58,51,255)
            if 65<=y<85:
                if abs(v-8)<=5 and u+abs(v-8) in (8,9,13,14): return (255,216,54,255)
                if v in (6,8,10) and u<6:return (255,142,8,255)
            elif y>=105:
                d=math.hypot(u-8,v-8)
                if d<=3: return (244,255,255,255)
                if d<=4.2 or (d<=6.5 and (u==8 or v==8 or abs(u-8)==abs(v-8))):return (43,192,255,255)
                if d<=5.4:return (32,85,231,255)
            elif y>=65:
                if 2<=v<=10 and abs(u+v-16)<=1 and u<=14:
                    return (255,236,202,255) if u+v<=16 else (255,42,46,255)
                if 4<=u<=9 and v==u+4: return (255,162,45,255)
                if 11<=v<=14 and u+v in (16,17): return (201,46,56,255)
                if 3<=v<=9 and u+v==14: return (202,14,39,255)
            elif y>=45:
                if 2<=v<=12 and (abs(u-8)==v-2 or abs(u-8)==v-7):
                    return (212,245,255,255)
                if 3<=v<=13 and (abs(u-8)==v-3 or abs(u-8)==v-8):
                    return (68,112,255,255)
            elif y<22:
                # Chain with a curved hook and an inward-pointing barb.
                if (u,v) in ((7,1),(8,1),(9,1),(6,2),(10,2),(6,3),(10,3),(7,4),(9,4),(8,5),(8,6),(8,7),(8,8),(8,9),(8,10),(9,11),(10,12),(11,12),(12,11),(13,10),(13,9),(13,8),(13,7),(12,8),(11,9)):
                    return (190,252,255,255)
                if (u==7 and 5<=v<=10) or (v==13 and 9<=u<=12) or (u==14 and 8<=v<=11) or (u==8 and v==11):
                    return (24,161,210,255)
            else:
                for j,(cx,cy,w) in enumerate(((8,4,7),(8,7,5),(8,10,3),(7,13,1))):
                    if abs(u-cx)<=w and v==cy-(u-cx)//5:
                        return (255,234-32*j,98-21*j,255)
                    if abs(u-cx)<w and v==cy+1-(u-cx)//5:
                        return (236,72,16,255)
            return (12,12,15,255)
        if 25<=x<=117 and (14<=y<=21 or 34<=y<=41 or 54<=y<=61 or 74<=y<=81 or 94<=y<=101 or 114<=y<=121):
            return (7,8,10,255) if x in (25,117) or y in (14,34,54,74,94,114) else (67,62,54,255) if y in (21,41,61,81,101,121) else (33,32,31,255)
        return deck(x,y)
    deck=casing(124,126,(174,126,56))
    panel('DFPOWERS',124,126,powerdeck)
    for k,prefix in enumerate(('DFWA','DFWB','DFWC','DFWD','DFWE','DFWF')):
        for frame in range(32):
            phase=math.tau*frame/32
            def fluid(x,y):
                a=math.tau*x/182
                wave=1.6+.8*math.sin(3*a-phase)+.48*math.sin(5*a+phase)
                if y<wave-.6:return (0,0,0,0)
                c=(.95-.64*y/11+.13*math.cos(4*a-2*phase+y*.48)
                   +.08*math.sin(6*a-phase-y*.6))
                if y<wave+1.15:c=1
                if y>=10:c*=.66
                palette=((4,45,91),(6,143,194),(48,231,247),(221,255,255)) if not k else ((116,17,5),(233,58,8),(255,158,12),(255,245,141))
                if k==5: palette=((103,46,3),(225,138,4),(255,218,49),(255,254,217))
                if k==4: palette=((15,26,125),(20,110,246),(22,217,255),(246,255,255))
                if k==3: palette=((87,5,21),(201,12,37),(255,62,63),(255,227,209))
                if k==2: palette=((17,27,104),(52,82,220),(135,186,255),(255,255,255))
                f=min(2.999,max(0,c*3))
                i=int(f)
                return tuple(round(lo+(hi-lo)*(f-i)) for lo,hi in zip(palette[i],palette[i+1]))+(255,)
            panel(prefix+str(frame),182,12,fluid)
    panel('DFGLINT',20,12,lambda x,y:(255,255,210,int(230*max(0,1-abs(x+y*.4-12)/8)**2)))
    def face(x,y):
        if min(x,y,33-x,33-y)==0:return (99,96,79,255)
        return (26,36,23,255)
    panel('DFRIM',34,34,face)
    for prefix,w,h in [('DF',75,6),('DC',46,3)]:
        for tag,col in [('OFF',(55,51,48)),('WPN',(44,183,231))]:
            def pixel(x,y):
                light=(1.25,1.08,.96,.80,.62)[int(y*4/(h-1))]
                if (x+1)%5==0 and x<w-1:light*=.65
                return tuple(min(255,round(c*light)) for c in col)+(255,)
            panel(prefix+tag,w,h,pixel)

def kvx_data(size,vox):
    offsets=[];columns=[];slabs=bytearray()
    for x in range(size):
        start=len(slabs)
        offsets.append(start+(size+1)*4+size*(size+1)*2)
        for y in range(size):
            columns.append(len(slabs)-start)
            for z in range(size):
                if (x,y,z) not in vox:continue
                mask=sum(1<<j for j,(a,b,c) in enumerate([(-1,0,0),(1,0,0),(0,-1,0),(0,1,0),(0,0,-1),(0,0,1)]) if (x+a,y+b,z+c) not in vox)
                if mask: slabs.extend((z,1,mask,vox[x,y,z]))
        columns.append(len(slabs)-start)
    offsets.append(offsets[0]+len(slabs))
    data=P('<6i',*([size]*3+[size*128]*3))+P(f'<{len(offsets)}I',*offsets)+P(f'<{len(columns)}H',*columns)+slabs
    return data

def effect_sprite(size,vox,palette,scale):
    """Project the generated effects onto a centered sprite for non-voxel rendering."""
    width=2*math.ceil(size*scale/2)
    plane={}
    for (x,y,z),shade in sorted(vox.items()):
        plane[x,z]=bytes(round(c*255/63) for c in palette[shade*3:shade*3+3])+b'\xff'
    axis=[int((x+.5-width/2)/scale+size/2) for x in range(width)]
    data=b''.join(b'\0'+b''.join(plane.get((x,z),bytes(4)) for x in axis) for z in axis)
    return (b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',P('>IIBBBBB',width,width,8,6,0,0,0))+
            chunk(b'grAb',P('>ii',width//2,width//2))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b''))

def nova(base,out):
    """Three native KVX frames: hot core, expanding shell and cooling fragments."""
    import random
    definitions=''
    for phase,letter in enumerate('ABC'):
        rng=random.Random(72)
        vox={}
        size=41
        for i in range(90):
            a=i*2.399963
            z=(i+.5)/45-1
            r=math.sqrt(1-z*z)
            d=(r*math.cos(a),r*math.sin(a),z)
            dist=(4,10,16)[phase]*rng.uniform(.63,1.15)
            radius=rng.uniform(1.4,3.8)*(1,1.03,.47)[phase]
            center=[round(20+v*dist) for v in d]
            for x in range(-3,4):
                for y in range(-3,4):
                    for h in range(-3,4):
                        k=math.sqrt(x*x+y*y+h*h)
                        if k>radius:continue
                        key=tuple(c+v for c,v in zip(center,(x,y,h)))
                        vox[key]=min(4,1+phase+int(k/radius*1.6)+int(dist>11))
        data=kvx_data(size,vox)
        palette=bytes([0,0,0,60,63,46,36,63,14,9,59,6,2,38,12]).ljust(768,b'\0')
        name='DFVX'+letter
        out.writestr('voxels/'+name+'.kvx',P('<I',len(data))+data+palette)
        out.writestr('Sprites/'+name+'0',effect_sprite(size,vox,palette,1.55))
        definitions+=f'{name} = "{name}" {{ Scale = 1.55 }}\n'
    # Alternate the link planes and bake five inclinations for ledge pulls.
    palette=bytes([0,0,0, 9,10,13, 23,25,30, 33,37,41, 47,52,56, 63,29,4, 63,54,18]).ljust(768,b'\0')
    for frame,letter in enumerate("ABCDEFGHIJ"):
        vox={}
        theta=math.radians(18*(frame//2))
        for x in range(-9,10):
            for y in range(-9,10):
                for z in range(-9,10):
                    u=x*math.cos(theta)-z*math.sin(theta)
                    v=x*math.sin(theta)+z*math.cos(theta)
                    r,h=(y,v) if frame%2 else (v,y)
                    rim=math.hypot(max(0,abs(u)-3),r)-4
                    if rim*rim+h*h>2.6: continue
                    shade=4 if z<-2 else 1 if z>2 else 2 if y<0 else 3
                    if abs(u)<1.2: shade=6 if z<=0 else 5
                    vox[x+9,y+9,z+9]=shade
        data=kvx_data(19,vox)
        name='DFCH'+letter
        out.writestr('voxels/'+name+'.kvx',P('<I',len(data))+data+palette)
        out.writestr('Sprites/'+name+'0',effect_sprite(19,vox,palette,.62))
        definitions+=f'{name} = "{name}" {{ Scale = 0.62 }}\n'
    out.writestr('VOXELDEF',definitions)

def credit(pkg):
    """Standalone, inclined pixel lettering for the main-menu byline."""
    letters={
        'b':[16,16,30,17,17,17,30,0,0],
        'y':[0,0,17,17,17,17,15,1,14],
        't':[0,8,31,8,8,9,6,0,0],
        'u':[0,0,17,17,17,17,15,0,0],
        'i':[4,0,12,4,4,4,14,0,0],
        'n':[0,0,30,17,17,17,17,0,0]}
    ink={}
    for y in range(96):
        for x in range(192):
            u=round(((x-11)*.951-(y-55)*.309)/4)
            v=round(((x-11)*.309+(y-55)*.951)/4)
            j,k=divmod(u,6)
            if 0<=j<7 and 0<=v<9 and k<5 and letters.get('by tuin'[j],[0]*9)[v]&(16>>k):
                ink[x,y]=(255, max(119,255-v*16),max(12,172-v*31),255)
    pixels={}
    for dy,r,col in [(6,3,(20,7,5,255)),(3,3,(85,22,6,255)),(0,2,(30,10,6,255))]:
        for x,y in ink:
            for a in range(-r,r+1):
                for b in range(-r,r+1):pixels[x+a,y+b+dy]=col
    pixels.update(ink)
    data=b''.join(b'\0'+b''.join(bytes(pixels.get((x,y),(0,0,0,0))) for x in range(192)) for y in range(96))
    pkg.writestr('Graphics/Menu/DFTUIN.png',b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',P('>IIBBBBB',192,96,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(data))+chunk(b'IEND',b''))

def arc_guide(pkg):
    """Retro high-contrast dots and an open impact reticle with a downward pointer."""
    for frame in 'AB':
        raw=bytearray()
        for row in range(32):
            raw.append(0)
            for col in range(32):
                x,y=abs(col-15.5),row-15.5
                dist=math.hypot(x,y)
                rgba=(0,0,0,0)
                if frame=='A':
                    if dist<10: rgba=(39,15,0,230)
                    if dist<7.8: rgba=(255,165,18,255)
                    if dist<4.8: rgba=(255,249,153,255)
                else:
                    def ink(x,y,extra):
                        return (8-extra<=dist<=10+extra and min(x,abs(y))>=2-extra) or (x<1.6+extra and abs(y)<13+extra) or (abs(y)<1.6+extra and x<14+extra) or (x<6+extra and abs(y+x-14)<1.5+extra)
                    if ink(x,y,1.4): rgba=(45,6,0,255)
                    if ink(x,y,0): rgba=(255,86,8,255) if dist>5 else (255,245,140,255)
                raw.extend(rgba)
        pkg.writestr('Sprites/DFAG'+frame+'0.png',b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',P('>IIBBBBB',32,32,8,6,0,0,0))+chunk(b'grAb',P('>ii',16,16))+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b''))

def hurricane(pkg, sky=False):
    """Three tapered brush strokes for the orbiting kick ribbons."""
    n=256
    raw=bytearray()
    for y in range(n):
        raw.append(0)
        for x in range(n):
            u,v=(x-127.5)/128,(y-127.5)/128
            r=math.hypot(u,v)
            a=math.atan2(v,u)
            t=(a*3/(2*math.pi))%1
            color=(0,0,0,0)
            for k,center in enumerate((.66,.78,.9)):
                phase=(t+.17*k)%1
                if phase>.91: continue
                width=(.082,.041,.016)[k]*math.sqrt(phase)*min(1,(.91-phase)*13)
                d=r-center-.10*(phase-.5)-.007*math.sin(50*a+k)
                if width>0 and abs(d)<width+.007:
                    color=(128,9,0,219)
                    if abs(d)<width: color=(255,65,4,255)
                    if abs(d+.12*width)<.62*width: color=(255,173,9,255)
                    if abs(d+.26*width)<.30*width: color=(255,255,194,255)
            if sky and color[3]:
                color={128:(18,66,201,220),255:(47,162,255,255) if color[1]==65 else (112,242,255,255) if color[1]==173 else (249,255,255,255)}[color[0]]
            raw.extend(color)
    pkg.writestr('Sprites/DFSKA0.png' if sky else 'Sprites/DFHKA0.png',b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',P('>IIBBBBB',n,n,8,6,0,0,0))+chunk(b'grAb',P('>ii',128,128))+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b''))
