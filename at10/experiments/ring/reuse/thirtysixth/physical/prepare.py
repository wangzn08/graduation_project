"""按清单合成一份独立的无 DSP 候选源码目录。已有目录只可核对。"""
import argparse
from hashlib import sha256
from pathlib import Path
import re

ROOT=Path(__file__).resolve().parents[1]
BUILD=ROOT.parents[3]/'build/reuse/thirtysixth'

PRIOR = ROOT.parent/'thirtyfifth'
LAYERS = {
    'lead': ('theta','lead'),
    'retain': ('theta','retain'),
    'codec': ('theta','retain','codec'),
    'ring': ('theta','retain','codec','ring'),
    'pack': ('theta','retain','codec','ring','hash'),
    'ahead': ('theta','retain','codec','ring','hash','ahead'),
    'quarter': ('theta','retain','codec','ring','hash','ahead','quarter'),
}


def files(tag):
    inputs = PRIOR/'rtl/sources.f'
    sources = inputs.read_text().splitlines()
    if len(set(sources)) != len(sources) or not all(x.startswith('rtl/') and '..' not in x for x in sources):
        raise ValueError('manifest')
    design = {name:PRIOR/name for name in ('rtl/sources.f', *sources)}
    for layer in LAYERS[tag]:
        where = (PRIOR if layer=='theta' else ROOT)/'candidates'/layer/'rtl'
        overlay = {p.relative_to(where.parent).as_posix():p for p in where.rglob('*') if p.is_file()}
        if not overlay or not set(overlay) <= set(sources):
            raise ValueError(layer)
        design.update(overlay)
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
