"""Build the standalone Hell arena from UDMF geometry."""
import struct

def build(training=False):
    out=['namespace="ZDoom";','thing { x=0.; y=-450.; type=1; skill1=true; skill2=true; skill3=true; skill4=true; skill5=true; single=true; coop=true; }']
    if training: out[1]=out[1].replace("y=-450.","y=-75.;angle=90")
    points={}; edges={};sec=0;side=0
    def box(x,y,X,Y,z,light,floor,wall):
     nonlocal sec,side
     out.append(f'sector {{ heightfloor={z}; heightceiling=544; texturefloor="{floor}"; textureceiling="F_SKY1"; lightlevel={light}; }}')
     v=[]
     for pt in [(x,y),(x,Y),(X,Y),(X,y)]:
      if pt not in points:
       points[pt]=len(points)
       out.append('vertex {x=%d.;y=%d.;}'%pt)
      v.append(points[pt])
     for a,b in zip(v,v[1:]+v[:1]):
      edges[a,b]=(side,sec,wall)
      side+=1
     sec+=1
    xs=[-640,-480,-384,-320,-288,-256,-224,-192,-160,-144,-112,-80,-64,-48,0,48,64,80,112,144,160,192,224,256,288,320,384,480,640]
    ys=[-576,-400,-320,-260,-224,-200,-168,-128,-112,96,112,156,192,224,256,288,320,384,448,512]
    for x,X in zip(xs,xs[1:]):
     for y,Y in zip(ys,ys[1:]):
      r=abs((x+X)/2)
      z,l,f,w=-6,255,'LAVA1','FIRELAVA'
      if r>=480 or y>=448 or y< -400:
       z,l,f,w=118,225,'FLAT5_4','SP_HOT1'
      elif y>=320:
       z,l,f,w=16,150,'CEIL5_2','GSTONE1'
       if r<64: z,l,f,w=153,230,'CEIL5_2','MARBFACE'
       if 64<r<80 or 144<r<160 or 256<r<288:z,l,f,w=220,192,'CEIL5_2','SUPPORT3'
       elif 80<r<144 or 192<r<256:z,l,f,w=174,208,'CEIL5_2','MARBLE1'
       elif 160<r<192:z,l,f,w=136,220,'CEIL5_2','FIRELAVA'
      elif 192<=y<256 and (80<r<144 or 224<r<288):
       z,l,f,w=60,174,'CEIL5_2','MARBLE1'
       if 80<r<144:z=44
      elif (r<256 and -168<=y<112) or (r<192 and 112<=y<156):
       z,l,f,w=0,245,'FLAT5_4','MARBLE1'
       if r>224 or y>=112 or y< -128: l,f=218,'CEIL5_2'
       if r>192 and y>=96 or r>224 and y< -112: z,l,f=-30,255,'LAVA1'
      elif 288<r<320 and -128<=y<156:z,l,f,w=88,220,'CEIL5_2','SP_HOT1'
      box(x,y,X,Y,z,l,f,w)
    for (a,b),(s,k,wall) in edges.items():
     rev=edges.get((b,a))
     mat=rev[2] if rev else wall
     middle='-' if rev else wall
     out.append(f'sidedef {{sector={k};texturebottom="{mat}";texturemiddle="{middle}";}}')
     if rev and rev[0]<s:continue
     flags=f'sideback={rev[0]};twosided=true;' if rev else 'blocking=true;'
     out.append(f'linedef {{v1={a};v2={b};sidefront={s};{flags}}}')
    data='\n'.join(out).encode()
    return (struct.pack('<4sii',b'PWAD',3,12+len(data))+data+b''.join(struct.pack('<ii8s',12,n,k) for k,n in [(b'DFTRAIN' if training else b'TITLEMAP',0),(b'TEXTMAP',len(data)),(b'ENDMAP',0)]))
