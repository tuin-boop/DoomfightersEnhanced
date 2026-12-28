"""Crucible dash silhouette and tapered, double-edged slash sprite."""
import math, struct, zlib
from chaingun import chunk

def models():
    return b"""
Model DFBladeEcho {
    Path "Models/Doomguy/"
    Model 0 "crucibleRun2.md3"
    SurfaceSkin 0 0 "echo.png"
    SurfaceSkin 0 1 "echo.png"
    FrameIndex DMGH Q 0 0
    FrameIndex DMGH S 0 2
    FrameIndex DMGH U 0 4
    FrameIndex DMGH W 0 6
    FrameIndex DMGH Y 0 8
}
"""

def pixel(x,y):
    u=(x-127.5)/126
    w=max(0.,1-u*u)
    spine=37+33*u*u+6*u
    v=y-spine
    d=abs(v)
    # A thin hot edge with a comb of trailing, broken red brush strokes.
    edge=w*(5+4*math.sin(3*u+1))
    if d<edge*.31:return (255,247,218,255)
    if d<edge*.62:return (255,91,75,255)
    if d<edge:return (255,5,41,255)
    if abs(v-13*w-3)<w*1.6 or abs(v+10*w+1)<w*.9:return (255,26,47,215)
    if abs(v-24*w)<w*1.35 and math.cos(u*17)>.05:return (244,8,47,205)
    return (255,2,23,int(166*w*math.exp(-d/11)))

def build(pkg):
    for path,w,h,fn in [("Models/Doomguy/echo.png",4,4,lambda x,y:(255,13,39,255)),("Sprites/DFRZA0.png",256,128,pixel)]:
        raw=b"".join(bytes(1)+b"".join(bytes(fn(x,y)) for x in range(w)) for y in range(h))
        pkg.writestr(path,bytes.fromhex("89504e470d0a1a0a")+chunk(b"IHDR",struct.pack(">IIBBBBB",w,h,8,6,0,0,0))+chunk(b"grAb",struct.pack(">ii",w//2,h//2))+chunk(b"IDAT",zlib.compress(raw))+chunk(b"IEND",b""))
