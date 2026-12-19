"""按清单合成一份独立的无 DSP 候选源码目录。已有目录只可核对。"""
import argparse
from hashlib import sha256
from pathlib import Path
import re

ROOT=Path(__file__).resolve().parents[1]
BUILD=ROOT.parents[3]/'build/reuse/thirtyfifth'
SAMPLER='rtl/shared/sampler/hqc_tri_support.sv'

def files(tag):
    if not re.fullmatch('[a-z][a-z0-9_]*',tag):
        raise ValueError(tag)
    location=ROOT/'candidates'/tag
    layers={
        'fused':('burst','fused'),
        'lut':('burst','fused','lut'),
        'theta':('burst','fused','lut','theta'),
    }.get(tag,(tag,))
    sources=ROOT/'rtl/sources.f'
    entries=sources.read_text().splitlines()
    if entries.count(SAMPLER)!=1 or len(entries)!=len(set(entries)):
        raise ValueError('manifest')
    design={'rtl/sources.f':sources}
    for name in entries:
        # 公共 RTL 直接使用发布版。发生实验替换的四个模块从独立基线恢复。
        original=location.parent/'base'/name
        source=original if original.is_file() else ROOT/name
        for layer in layers:
            path=location.parent/layer/('hqc_tri_support.sv' if name==SAMPLER else name)
            if path.is_file():
                source=path
        design[name]=source
    return design

def materialize(tag,target,check=False):
    inputs={n:f.read_bytes() for n,f in files(tag).items()}
    if any(re.search(rb'(?i)use_dsp\w*\s*=\s*"yes"|\bDSP48\w*\b',data) for data in inputs.values()):
        raise ValueError('DSP requested in RTL')
    sha=''.join(f'{sha256(data).hexdigest()}  {name}\n' for name,data in inputs.items()).encode()
    guide=(ROOT/'candidates'/tag/'guide').read_bytes()
    if not check:
        target.mkdir(parents=True)
        for name,data in {**inputs,'sources.sha':sha,'guide':guide}.items():
            (target/name).parent.mkdir(exist_ok=True,parents=True)
            (target/name).write_bytes(data)
    for n,data in {**inputs,'guide':guide}.items():
        if (target/n).read_bytes()!=data:
            raise ValueError(n)
    return sha256(sha).hexdigest()

if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('tag')
    cli.add_argument('--output',type=Path)
    cli.add_argument('--check',action='store_true')
    a=cli.parse_args()
    print(materialize(a.tag,a.output or BUILD/'designs'/a.tag,a.check))
