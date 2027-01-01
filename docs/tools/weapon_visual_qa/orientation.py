"""Reproduce the 2027-01 orientation repair on approved HGM v12/v14 originals only.

Run with no arguments to validate installed assets. --output must be a new
staging directory. No vertex splitting, welding, reindexing or material changes.
"""
from pathlib import Path
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

import hashlib, argparse, json, sys
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from _decode_vz58_hgm import decode


def islands(v, f):
    # Weld only for shell classification. Preserve the authored UV/normal splits.
    vv, ii = np.unique(v, return_inverse=True, axis=0)
    ii = ii.reshape(-1)
    t = ii[f]
    e = np.concatenate((t[:,[0,1]],t[:,[1,2]],t[:,[2,0]]))
    ids = np.tile(np.arange(len(f)),3)
    keys = e.min(1)*len(vv)+e.max(1)
    order = np.argsort(keys)
    same = np.diff(keys[order])==0
    a,b=order[:-1][same],order[1:][same]
    n, labels = connected_components(coo_matrix((np.ones(len(a)),(ids[a],ids[b])),shape=(len(f),)*2),directed=False)
    return [np.flatnonzero(labels==i) for i in range(n)]

def vol(v,f):
    t = v[f]
    t = t - t.mean(axis=(0,1))
    return np.einsum('ij,ij->i', t[:,0],np.cross(t[:,1],t[:,2])).sum()/6

def unit(a):
    return a / np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-18)


def rebuild(raw, v, t):
    # RPD uses a damaged tangent frame. Rebuild from the original UVs, preserving
    # seams and hard edges. JA3 encodes -U and -V, with cross(T,B)*sign = N.
    uv = raw[:,8:12].copy().view('<i2').astype(float)
    x,y = v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]
    du,dv = uv[t[:,1]]-uv[t[:,0]],uv[t[:,2]]-uv[t[:,0]]
    handed = np.sign(du[:,0]*dv[:,1]-du[:,1]*dv[:,0])
    normal = unit(np.cross(x,y))
    tangent = unit(y*du[:,1:]-x*dv[:,1:])*handed[:,None]
    vn = np.zeros_like(v)
    vt = np.zeros_like(v)
    for i in range(3):
        u = unit(v[t[:,(i+1)%3]]-v[t[:,i]])
        w = unit(v[t[:,(i+2)%3]]-v[t[:,i]])
        angle = np.arccos(np.clip((u*w).sum(1),-1,1))[:,None]
        np.add.at(vn,t[:,i],angle*normal)
        np.add.at(vt,t[:,i],angle*tangent)
    vn = unit(vn)
    # Degenerate UV triangles still need a stable orthogonal frame.
    missing = np.linalg.norm(vn,axis=1)<.5
    if missing.any():
        from scipy.spatial import cKDTree
        vn[missing] = vn[~missing][cKDTree(v[~missing]).query(v[missing])[1]]
    vt -= (vt*vn).sum(1)[:,None]*vn
    missing = np.linalg.norm(vt,axis=1)<1e-6
    axis = np.eye(3)[np.argmin(abs(vn[missing]),axis=1)]
    vt[missing] = np.cross(axis,vn[missing])
    vt = unit(vt)
    vb = np.cross(vn,vt)*np.where(raw[:,19:]==255,1,-1)
    raw[:,12:15] = np.rint((vb+1)*127.5).clip(0,255)
    raw[:,16:19] = np.rint((vt+1)*127.5).clip(0,255)


def transform(path):
    buf = bytearray(path.read_bytes())
    changed = 0
    for idx, m in enumerate(decode(path,offsets=True)['meshes']):
        fields = {key:offset for key,_,offset,_ in m['fields']}
        assert m['stride']==20 and all(fields[k]==v for k,v in
            dict(pos=0,tc1=8,binormal=12,tangent=16,normal_sign=19).items())
        v = np.array(m['vertices'])
        t = np.ndarray((len(m['faces']),3),'<u2',buf,m['index_offset'])
        raw = np.ndarray((len(v),20),'u1',buf,m['vertex_offset'])
        assert np.array_equal(t,m['faces']) and np.isin(raw[:,19],[0,255]).all()
        flip = np.zeros(len(t),dtype=bool)
        if path.name.startswith('JAZZ_SIG_') or path.name.startswith('RPD_mag_def_'):
            flip[:] = True
        elif path.name=='JAZZ_VKS_Mesh.m.hgm':
            # Only the two exposed, closed trim pieces. Open sheets on this
            # model cannot be classified by signed volume alone.
            groups = islands(v,t)
            for index in (45,48):
                group = groups[index]
                assert len(group)==64 and vol(v,t[group])<0
                flip[group] = True
        else:
            # Only the reviewed, disjoint bipod shells listed in the manifest.
            for group in islands(v,t):
                flip[group] = vol(v,t[group]) < 0
        if path.name=='JAZZ_SIG_Standard_Mesh.m.hgm' and idx==4:
            # Two detached, round trim elements under the SG550 handguard.
            groups = [a for a in islands(v,t) if len(a)==60 and v[t[a],2].min()<-.005]
            assert len(groups)==2
            vertices = np.unique(t[np.concatenate(groups)])
            assert not np.intersect1d(vertices,t[np.setdiff1d(np.arange(len(t)),np.concatenate(groups))]).size
            pos = np.ndarray((len(v),3),'<i2',buf,m['vertex_offset'],(20,2))
            pos[vertices,2] += 213
        vertices = np.unique(t[flip])
        assert not np.intersect1d(vertices,t[~flip]).size
        t[flip] = t[flip][:,[0,2,1]]
        if path.name.startswith('RPD_mag_def_'):
            rebuild(raw,v,t)
        else:
            raw[vertices,19] ^= 255
        changed += int(flip.sum())
    return bytes(buf),changed


def sha(data):
    return hashlib.sha256(data).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source',type=Path,default=Path(__file__).resolve().parents[4]/'jazz_assets/Entities/Meshes')
    parser.add_argument('--output',type=Path)
    args = parser.parse_args()
    manifest = json.loads(Path(__file__).with_name('meshes.json').read_text('utf8'))
    if args.output:
        args.output.mkdir(parents=True,exist_ok=False)
    for name, info in manifest.items():
        f = args.source/name
        data = f.read_bytes()
        if sha(data)!=info['after']:
            if not args.output or sha(data)!=info['before']:
                raise ValueError('Unverified input: '+name)
            data, count = transform(f)
            if count!=info['triangles'] or sha(data)!=info['after']:
                raise ValueError('Unexpected output: '+name)
        if args.output:
            (args.output/name).write_bytes(data)
    print(len(manifest),'meshes verified')


if __name__=='__main__':
    main()
