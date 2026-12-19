"""Rebuild all 576 RS vectors with the unmodified HQC v5.1 C decoder."""
from ctypes import CDLL, c_void_p, create_string_buffer
from hashlib import sha256, shake_256
from pathlib import Path
import argparse
import os
import re
import subprocess
import sys
import tempfile

HERE=Path(__file__).resolve().parent
REF=HERE.parents[6]/'latest/c_ref/model_v51'
TEXT=HERE/'vectors.txt'
PARAMS=((1,46,16,15),(3,56,24,16),(5,90,32,29))
COUNT=192


def need(ok,why):
    if not ok:
        raise ValueError(why)


def library(level,tmp):
    path=Path(tmp)/f'rs-{level}.so'
    includes=['-Isrc/common','-Isrc/ref',f'-Isrc/common/hqc-{level}',f'-Isrc/ref/hqc-{level}']
    subprocess.run([os.environ.get('CC','cc'),'-std=c11','-O2','-DREF_MODE','-fPIC','-shared',
                    *includes,'src/common/crypto_memset.c','src/ref/gf.c','src/ref/reed_solomon.c',
                    '-o',path],cwd=REF,env=dict(os.environ,TMPDIR=tmp),check=True)
    c=CDLL(str(path))
    for fn in (c.reed_solomon_encode,c.reed_solomon_decode):
        fn.argtypes=[c_void_p,c_void_p]
        fn.restype=None
    return c


def generate(params,tmp):
    level,n,k,t=params
    hdr=(REF/f'src/ref/hqc-{level}/parameters.h').read_text()
    for name,val in [('PARAM_N1',n),('PARAM_K',k),('PARAM_T',t)]:
        need(int(re.search(r'#define\s+'+name+r'\s+(\d+)',hdr).group(1))==val,name)
    c=library(level,tmp)
    size=(n+7)//8*8
    words=set()
    failed_above_t=0
    rows=[]
    for i in range(COUNT):
        def random_bytes(tag,length):
            return shake_256(f'HQC-v5.1/RS/round14/{level}/{i}/{tag}'.encode('ascii')).digest(length)

        msg=random_bytes('m',k)
        tx=create_string_buffer(size)
        c.reed_solomon_encode(tx,msg)
        canonical=tx.raw[:n]
        need(canonical[-k:]==msg,'systematic order')
        keys=random_bytes('order',8*n)
        order=sorted(range(n),key=lambda j:keys[8*j:8*j+8])
        distance=None
        if i<=1:
            received=bytes([i*255])*n
        elif i<138:
            if i<10:
                distance=0
            elif i<42:
                distance=1+(i-10)%(t-1)
            elif i<74:
                distance=t
            elif i<106:
                distance=t+1
            else:
                distance=t+2+int.from_bytes(random_bytes('count',4),'little')%(n-t-1)
            if i in (42,74):
                order=list(range(n)) # all altered symbols in the parity region
            elif i in (43,75):
                order=list(reversed(range(n))) # all in the message region
            errors=bytes(v for v in random_bytes('errors',2*n) if v)
            need(len(errors)>=distance,'nonzero error magnitudes')
            raw=bytearray(canonical)
            for j,value in zip(order,errors[:distance]):
                raw[j]^=value
            received=bytes(raw)
            need(sum(a!=b for a,b in zip(canonical,received))==distance,'symbol weight')
        elif i<162:
            received=bytes(canonical[j] for j in order)
            need(received!=canonical,'permuted codeword')
        else:
            received=random_bytes('unstructured',n)
        need(len(received)==n and received not in words,'duplicate received word')
        words.add(received)
        expected=create_string_buffer(k)
        c.reed_solomon_decode(expected,create_string_buffer(received,size))
        if distance is not None and distance<=t:
            need(expected.raw==msg,'C bounded-distance decoding')
        if distance is not None and distance>t:
            failed_above_t+=int(expected.raw!=msg)
        # Always keep the actual decoder output, even on malformed words.
        rows.append(f'{level} {received.hex()} {expected.raw.hex()}\n')
    print(f'HQC-{level} {len(rows)} vectors, {failed_above_t}/64 above t differ from sent message')
    return rows


def main():
    cli=argparse.ArgumentParser()
    cli.add_argument('--write',action='store_true')
    args=cli.parse_args()
    need(sys.byteorder=='little','little-endian host required')
    for line in (REF.parent/'hqc51_sha256.txt').read_text().splitlines():
        digest,name=line.split(maxsplit=1)
        need(sha256((REF/name).read_bytes()).hexdigest()==digest,('C manifest',name))
    with tempfile.TemporaryDirectory(dir=HERE) as tmp:
        sets=[generate(p,tmp) for p in PARAMS]
    data=''.join(line for triplet in zip(*sets) for line in triplet).encode('ascii')
    if args.write:
        TEXT.write_bytes(data)
    else:
        need(TEXT.read_bytes()==data,'vectors differ')
    print('PASS',len(data.splitlines()),sha256(data).hexdigest())


if __name__=='__main__':
    main()
