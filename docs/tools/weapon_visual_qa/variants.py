"""Bake alternate display states from the checked-in static JAZZ models.

Use --output for an empty staging folder. Only the four source entities below
are read. No global state names, asset IDs, weapon data or textures are added.
"""
import argparse
import hashlib
from pathlib import Path
import re
import struct
import numpy as np
from orientation import decode, islands, rebuild


SOURCE_HASH = {
    "JAZZ_HK69A1": "2fd2077110dbe4ee8c0c4c3dd019b567bb738f5d048eda25bcbf2013057c38e6",
    "JAZZ_R870Tactical": "12c059c31aa767f82245e38b9d19010a5e03620c90237df2216190e54703f3f6",
    "KorthRev": "0d6e79adf6e7dbdb3c42e3d8e7ab9e81bd8725bec187531265d6642338226ffe",
    "MK14EBR": "a8789f6128a41201c226d8c4e0c5527a362071279aadd02b5224f17e4b540eba"
}
TRIMMED = "48d494bcb45f2eb4c2e7d6da6bea43e76ccecee62ebffd44756787a042c1cd04"


def derive(file, state):
    decoded = decode(file, offsets=True)
    mesh, = decoded['meshes']
    buf = file.read_bytes()
    nv, ni = struct.unpack_from('<II',buf,48)
    assert decoded['version']==14 and mesh['stride']==20 and ni==3*len(mesh['faces'])
    start = mesh['vertex_offset']
    raw = np.ndarray((nv,20),'u1',buf,start).copy()
    faces = np.asarray(mesh['faces'])
    xyz = np.ndarray((nv,3),'<i2',raw,0,(20,2))
    center = np.array(decoded['bbox']).reshape(2,3).mean(0)
    assert max(abs(center))<1 and np.ptp(np.asarray(mesh['vertices']),axis=0).max()<2
    v = (np.array(mesh['vertices'])+center)*1000
    x,y,z = v.T
    old = v.copy()
    keep = np.ones(len(faces),dtype=bool)
    for group in islands(v,faces):
        ids = np.unique(faces[group])
        if state=='trim' and y[ids].max()<-70:
            # Orphaned duplicate ring, completely outside the item on the reverse view.
            keep[group]=False
        if state=='shortmag' and len(group)==988 and z[ids].min()<0 and x[ids].min()>130:
            z[ids] += np.clip((25-z[ids])/47,0,1)*32
        if 'pistol' in state and x[ids].max()<-40:
            keep[group]=False
        if 'ergo' in state and z[ids].min()<-50:
            t=np.clip((-z[ids]-8)/68,0,1)
            x[ids]+=12*t*t
            y[ids]*=1-.15*t
    if state.startswith('standard'):
        x -= 42*np.clip((x-131)/91,0,1)
    if state.startswith('compact'):
        x -= 92*np.clip((x-218)/233,0,1)
    if state=='trim':
        assert (~keep).sum()==600
    if 'pistol' in state:
        assert (~keep).sum()==5966
    changed = np.any(v!=old,axis=1)
    if changed.any():
        # Conservative authored bounds keep the same origin for every state.
        q = np.rint((v[changed]/1000-center)*32767)
        assert abs(q).max()<32767
        xyz[changed]=q
        # The affected islands retain their hard edges and existing UV seams.
        temp=raw.copy()
        rebuild(temp,v,faces)
        adjacent=np.unique(faces[changed[faces].any(1)])
        raw[adjacent,12:]=temp[adjacent,12:]
    assert changed.any() or not keep.all()
    used,remap=np.unique(faces[keep],return_inverse=True)
    prefix=bytearray(buf[:start])
    struct.pack_into('<II',prefix,48,len(used),remap.size)
    tail=buf[mesh['index_offset']+ni*2:]
    return bytes(prefix)+raw[used].tobytes()+b'\x01'+remap.astype('<u2').tobytes()+tail


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source',type=Path,default=Path(__file__).resolve().parents[4]/'jazz_assets/Entities')
    parser.add_argument('--output',type=Path,required=True)
    args=parser.parse_args()
    dst=args.output
    dst.mkdir(parents=True,exist_ok=False)
    (dst/'Meshes').mkdir()
    sets={'MK14EBR':['shortmag'], 'KorthRev':['standard','ergo','standard_ergo'],
          'JAZZ_R870Tactical':['compact','pistol','compact_pistol'], 'JAZZ_HK69A1':['trim']}
    for name, variants in sets.items():
        ent=args.source/(name+'.ent')
        text=ent.read_text('utf8')
        block=re.search(r'\t<mesh_description id="[^"]+">.*?</mesh_description>',text,re.S)[0]
        filename=re.search(r'<mesh file="Meshes/([^"]+)"',block)[1]
        src=args.source/'Meshes'/filename
        if name=='JAZZ_HK69A1' and hashlib.sha256(src.read_bytes()).hexdigest()==TRIMMED:
            continue
        if hashlib.sha256(src.read_bytes()).hexdigest()!=SOURCE_HASH[name]:
            raise ValueError('Unrecognised input '+filename)
        for state in variants:
            is_trim=state=='trim'
            newfile=filename if is_trim else filename.replace('.m.hgm','_'+state+'.m.hgm')
            path=dst/'Meshes'/newfile
            path.write_bytes(derive(src,state))
            decode(path)
            if is_trim or 'id="jazz_'+state+'"' in text:
                continue
            ref='jazz_'+state
            body=re.sub(r'<mesh_description id="[^"]+">','<mesh_description id="'+ref+'">',block)
            body=body.replace(filename,newfile)
            body=re.sub(r'\n\s*<src file="[^"]+"\s*/>', '',body)
            # The new state is decorative only and retains the original sockets.
            decl=f'\t<state id="{ref}">\n\t\t<mesh_ref ref="{ref}"/>\n\t</state>\n'
            text=text.replace(block,decl+block,1).replace('</entity>',body+'\n</entity>')
        if name!='JAZZ_HK69A1':
            (dst/ent.name).write_bytes(text.replace('\n','\r\n' if b'\r\n'in ent.read_bytes() else '\n').encode())


if __name__=='__main__':
    main()
