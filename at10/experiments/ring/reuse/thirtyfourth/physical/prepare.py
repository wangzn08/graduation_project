"""冻结第 34 轮候选，或逐文件核对现有的构建与源码。拒绝覆盖。"""
from pathlib import Path
from hashlib import sha256
import argparse
import shutil

ROOT=Path(__file__).resolve().parents[1]
BUILD=ROOT.parents[3]/'build/reuse/thirtyfourth'
VARIANTS={'ring':(), 'ring2':('ring2',), 'alpha':(), 'beta':('ring2','beta'),
          'gamma':('ring2','beta','gamma'), 'delta':('ring2','beta','gamma','delta')}
VARIANTS['epsilon']=VARIANTS['delta']
VARIANTS['zeta']=VARIANTS['epsilon']
VARIANTS['decoder']=()
SAMPLERS={'zeta':'prefetch','epsilon':'prefetch','beta':'fast','gamma':'pipe','delta':'finish'}


def files(tag):
    source=ROOT/('codec/standalone/sources.f' if tag=='decoder' else 'ring/sources.f' if tag.startswith('ring') else 'rtl/sources.f')
    result={'rtl/sources.f':source}
    for name in source.read_text().splitlines():
        path=ROOT/name
        for layer in VARIANTS[tag]:
            candidate=ROOT/'variants'/layer/name
            if candidate.is_file():
                path=candidate
        if tag in SAMPLERS and path.name=='hqc_tri_support.sv':
            path=ROOT/'sampler'/SAMPLERS[tag]/path.name
        if tag=='zeta' and path.name=='hqc_keccak_round.v':
            path=ROOT/'hash'/name
        if tag=='decoder' and path.name=='hqc_tri_decode.sv':
            path=ROOT/'codec/standalone'/name
        if (tag in SAMPLERS or tag=='decoder') and path.name=='hqc_rs_forward.sv':
            path=ROOT/'codec'/('fold' if tag=='beta' else 'compact')/path.name
        if not name.startswith('rtl/') or name in result or not path.is_file():
            raise ValueError(name)
        result[name]=path
    return result


def materialize(tag,target,check=False):
    design=files(tag)
    if not check:
        target.mkdir(parents=True)
    manifest=''
    for name,path in design.items():
        staged=target/name
        if not check:
            staged.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(path,staged)
        data=path.read_bytes()
        if staged.read_bytes()!=data:
            raise ValueError(f'changed {name} in {target}')
        manifest+=f'{sha256(data).hexdigest()}  {name}\n'
    if not check:
        (target/'sources.sha').write_text(manifest)
    return sha256(manifest.encode()).hexdigest()


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('tag',choices=VARIANTS)
    p.add_argument('--output',type=Path)
    p.add_argument('--check',action='store_true')
    a=p.parse_args()
    target=a.output or BUILD/'designs'/a.tag
    print(materialize(a.tag,target,a.check),target)
