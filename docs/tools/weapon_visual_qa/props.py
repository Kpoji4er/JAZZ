"""Bake original decorative item silhouettes for JA3 from their inventory art.

All surfaces are authored here in model space. Reuse the local wood, silver
and brass regions of the Korth material. Never alter the material or textures.
"""
from pathlib import Path
import struct
import argparse
import math

import numpy as np
from orientation import decode, rebuild, vol, islands


PALETTE = {
    'wood': (14, 533, 85, 654), 'grain': (86, 894, 324, 970),
    'silver': (606, 643, 681, 991), 'gold': (699, 156, 782, 216),
    'band': (108, 323, 255, 344), 'linen': (135, 46, 202, 81),
    'bright': (866, 43, 900, 68), 'honey': (356, 48, 424, 69),
}


class Display:
    def __init__(self):
        self.v, self.uv, self.f = [], [], []

    def vertex(self, pos, uv):
        self.v.append(pos)
        self.uv.append(uv)
        return len(self.v)-1

    def loft(self, rows, material, *, profile=None, steps=24, swap=False, offset=0):
        # A row is an axial keyframe of the item silhouette.
        rings=[]
        if profile is None:
            angle=np.arange(steps)*2*math.pi/steps
            profile=list(zip(np.cos(angle), np.sin(angle)))
        n=len(profile)
        u,v,U,V=PALETTE[material]
        for z,x,a,b in rows:
            t=(z-rows[0][0])/(rows[-1][0]-rows[0][0])
            ring=[]
            for rx,ry in profile:
                p=(x+a*rx,offset+b*ry,z)
                if swap:
                    p=(p[0],p[2],-p[1])
                ring.append(self.vertex(p, (u+(U-u)*(.5+.49*rx),v+(V-v)*t)))
            rings.append(ring)
        for a,b in zip(rings,rings[1:]):
            for i in range(n):
                j=(i+1)%n
                self.f.extend([(a[i],a[j],b[i]), (b[i],a[j],b[j])])
        for row,end in ((rings[0],False),(rings[-1],True)):
            center=np.asarray([self.v[i] for i in row]).mean(0)
            m=self.vertex(center,((u+U)*.5,(v+V)*.5))
            ids=[self.vertex(self.v[i],(u+(U-u)*(.5+.48*x),v+(V-v)*(.5+.48*y)))
                 for i,(x,y) in zip(row,profile)]
            for i in range(n):
                a,b=ids[i-1],ids[i]
                self.f.append((m,a,b) if end else (m,b,a))

    def stud(self,z,x,h,r,mat):
        self.loft([(-h,x,r*.71,r*.71),(-h+.9,x,r,r),
                   (h-.9,x,r,r),(h,x,r*.71,r*.71)],mat,steps=14,swap=True,offset=-z)

    def encode(self,header):
        v=np.asarray(self.v)*.001
        faces=np.array(self.f,dtype='<u2')
        bbox=np.r_[v.min(0),v.max(0)]
        mid=(bbox[:3]+bbox[3:])*.5
        radius=np.linalg.norm(v-mid,axis=1).max()
        raw=np.zeros((len(v),20),'u1')
        xyz=np.ndarray((len(v),3),'<i2',raw,0,(20,2))
        xyz[:]=np.rint((v-mid)*32767)
        uv=np.ndarray((len(v),2),'<i2',raw,8,(20,2))
        uv[:]=np.rint(np.array(self.uv)*4)
        assert len(v)<65536 and abs(xyz).max()<32767
        pts=xyz.astype(float)
        triangles=pts[faces]
        area=np.cross(triangles[:,1]-triangles[:,0],triangles[:,2]-triangles[:,0])
        assert (np.linalg.norm(area,axis=1)>0).all()
        assert all(vol(pts,faces[g])>0 for g in islands(pts,faces))
        delta=uv[faces].astype(float)
        a,b=delta[:,1]-delta[:,0],delta[:,2]-delta[:,0]
        raw[faces[(a[:,0]*b[:,1]-a[:,1]*b[:,0])>0].ravel(),19]=255
        rebuild(raw,pts,faces)
        header=bytearray(header)
        struct.pack_into('<6f',header,8,*bbox)
        struct.pack_into('<II',header,48,len(v),faces.size)
        tail=struct.pack('<11fB',*bbox,*mid,radius,1.,0)
        return header+raw.tobytes()+b'\1'+faces.tobytes()+tail, bbox, np.r_[mid,radius]


def blade(name):
    obj=Display()
    edge=[(-1,-.38),(-.91,-1),(.40,-1),(.92,-.31),(1,0),(.92,.31),
          (.40,1),(-.91,1),(-1,.38)]
    if name=='idle':
        obj.loft([(-101,18,5,5),(-97,15,12,9),(-83,10,15,12),(-59,4,15,13),
                  (-28,0,14,12),(-8,0,11,9),(4,0,12,10)],'wood')
        obj.loft([(-9,0,12,10),(-6,0,14,11),(3,0,14,11),(7,0,12,9)],'gold')
        obj.loft([(4,0,11,3.6),(14,2,14,4),(28,4,19,4),(61,5,22,4),
                  (88,4,20,3.5),(111,-2,14,3),(125,-11,6,2),(129,-16,.6,.5)],'silver',profile=edge)
        for z,x in [(-82,11),(-28,1)]:
            obj.stud(z,x,13.3,3,'gold')
    elif name=='pierre':
        obj.loft([(-110,8,8,6),(-107,8,13,8),(-99,6,15,10),(-58,3,13,10),
                  (-18,0,14,11),(0,0,13,11)],'grain')
        obj.loft([(-112,8,10,8),(-110,8,13,9),(-103,7,15,11),(-100,6,15,10)],'gold')
        obj.loft([(-13,0,14,11),(-8,0,17,12),(-3,0,22,13),(2,0,23,13),
                  (7,0,19,10),(12,0,16,8)],'gold')
        obj.loft([(7,0,14,4),(26,0,20,4),(94,1,23,4),(232,0,26,4),
                  (318,-5,26,4),(372,-13,23,3.6),(411,-26,16,3),
                  (441,-44,8,2),(462,-62,.8,.5)],'silver',profile=edge)
        for i in range(7):
            z=60+43*i
            x=-6-max(0,i-4)*2
            obj.loft([(z-14,x,.5,4.3),(z-4,x,4,4.5),(z,x,6,4.6),
                      (z+4,x,4,4.5),(z+14,x,.5,4.3)],'gold',steps=12)
            obj.stud(z,x,4.95,2.8,'band')
        for z,x in [(-78,5),(-32,2)]:
            obj.stud(z,x,11.6,2.2,'gold')
    else:
        obj.loft([(-104,9,8,5),(-100,9,19,11),(-88,7,21,13),(-63,3,17,13),
                  (-31,0,16,12),(-14,0,17,12),(-6,0,21,13),(4,0,16,10)],'honey')
        obj.loft([(-5,0,19,13),(1,0,20,14),(8,0,17,12)],'band')
        obj.loft([(4,0,14,4),(30,0,20,4),(97,2,22,4),(302,3,27,4),
                  (420,4,32,4),(458,1,31,4),(486,-9,23,3.6),
                  (507,-22,11,2.5),(515,-31,1.7,.8)],'silver',profile=edge)
        for z,x in [(-86,8),(-34,0)]:
            obj.stud(z,x,13.6,3.2,'silver')
    return obj


def bottle():
    obj=Display()
    obj.loft([(0,0,33,33),(3,0,38,38),(9,0,40,40),(164,0,40,40),
              (177,0,39,39),(189,0,34,34),(205,0,20,20),(213,0,16,16),
              (246,0,16,16),(249,0,18,18),(258,0,18,18)],'gold',steps=36)
    obj.loft([(158,0,40.4,40.4),(160,0,40.5,40.5),(165,0,40.4,40.4)],'honey',steps=36)
    obj.loft([(241,0,16,16),(256,0,21,22),(269,0,25,20),
              (276,0,20,16),(280,0,9,8)],'linen')
    for i,d in enumerate([-13,-4,5,13]):
        obj.loft([(111+i*7,65-i*2,1.4,2),(132+i*6,61-i*2,3+i%2,5),
                  (162,54-i*2,5,6),(201,47-i*2,6,7),(244,32-i*2,7,7),
                  (262,19-i,8,8),(269,12,6,6)],'bright' if i%2 else 'linen',offset=d,steps=10)
    return obj

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source',type=Path,default=Path(__file__).resolve().parents[4]/'jazz_assets/Entities')
    parser.add_argument('--output',type=Path,required=True)
    args=parser.parse_args()
    template=args.source/'Meshes/KorthRev_KorthRev.m.hgm'
    base=decode(template,offsets=True)
    assert base['version']==14 and len(base['meshes'])==1
    m=base['meshes'][0]
    assert m['stride']==20 and m['vertex_offset']==355
    header=template.read_bytes()[:m['vertex_offset']]
    out=args.output
    out.mkdir(parents=True,exist_ok=False)
    (out/'Meshes').mkdir()
    entity='JAZZ_DisplayProps'
    states,meshes=[],[]
    for name in ['idle','field','pierre','bottle']:
        item=bottle() if name=='bottle' else blade(name)
        data,bbox,sphere=item.encode(header)
        p=out/'Meshes'/(entity+'_'+name+'.m.hgm')
        p.write_bytes(data)
        check=decode(p)
        assert len(check['meshes'][0]['faces'])==len(item.f)
        print(name,len(item.v),len(item.f))
        def vec(x):
            return ','.join(f'{a*100:.5f}' for a in x)
        states.append(f'\t<state id="{name}"><mesh_ref ref="{name}"/></state>')
        meshes.append(f'''\t<mesh_description id="{name}">
\t\t<lod idx="0" distance="0">
\t\t\t<mesh file="Meshes/{p.name}"/>
\t\t\t<material file="Materials/KorthRev_KorthRev.mtl"/>
\t\t\t<bsphere value="{vec(sphere)}"/>
\t\t\t<box min="{vec(bbox[:3])}" max="{vec(bbox[3:])}"/>
\t\t</lod>
\t</mesh_description>''')
    xml=['<?xml version="1.0" encoding="UTF-8"?>',f'<entity path="" name="{entity}">']
    (out/(entity+'.ent')).write_bytes(('\n'.join(xml+states+meshes+['</entity>',''])).encode())


if __name__=='__main__':
    main()
