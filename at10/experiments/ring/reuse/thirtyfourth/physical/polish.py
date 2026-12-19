"""从同一份 zeta 布线出发，核对额外物理优化的前后测量。"""
import argparse
import json
from pathlib import Path
import re

from report import require, digest, timing, dump
from prepare import BUILD, ROOT


def analyze(base):
    directory=base/'physical/polish'
    zeta=json.loads((ROOT/'physical/zeta.json').read_bytes())
    hashes={name:h for h,name in [s.split() for s in (directory/'inputs.sha').read_text().splitlines()]}
    names=['polish.tcl','../zeta/routed.dcp','../zeta/physical.v','../zeta/sources.sha']
    require(set(names)==set(hashes),'inputs')
    for name in names:
        path=directory/name
        if name.endswith('.dcp') and not path.exists():
            continue
        require(hashes[name]==digest(path),name)
    require(hashes['polish.tcl']==digest(ROOT/'physical/polish.tcl'),'Tcl')
    logs=(directory/'polish.log').read_text()
    require('POLISH_COMPLETE' in logs.splitlines() and 'Directive used for phys_opt_design is: AggressiveExplore' in logs
            and not re.search(r'^ERROR:',logs,re.M),'physical optimization')
    data=dict(inputs=hashes,log=digest(directory/'polish.log'),target_ps=4775)
    original=(directory/'../zeta/physical.v').read_bytes().split(b'`timescale',1)[1]
    for stage in ('initial','final'):
        files=[directory/(stage+suffix) for suffix in ('_timing.rpt','_area.rpt','_route.rpt','.v')]
        terms=timing(files[0])
        flat=files[1].read_text()
        def used(label):
            n,=set(re.findall(r'^\|\s*'+label+r'\*?\s*\|\s*([.\d]+)\s*\|',flat,re.M))
            return float(n)
        units={k:used(v) for k,v in [('LUT','Slice LUTs'),('FF','Slice Registers'),
               ('BRAM36','Block RAM Tile'),('DSP','DSPs'),('Slice','Slice')]}
        routing=files[2].read_text()
        def count(label):
            n,=re.findall(r'# of '+label+r'\.+\s*:\s*(\d+)',routing)
            return int(n)
        require(count('routable nets')==count('fully routed nets')>0 and count('nets with routing errors')==0,stage)
        require(terms['period_ps']==5000 and min(terms['whs_ps'],terms['wpws_ps'])>=0,stage)
        exact=files[3].read_bytes().split(b'`timescale',1)[1]==original
        data[stage]=dict(timing=terms,area=units,identical=exact,files={p.name:digest(p) for p in files})
    before=data['initial']
    require(before['identical'] and before['timing']==zeta['initial'],'checkpoint identity')
    require(all(zeta['units']['hqc_tri_kem'][k]==v for k,v in before['area'].items()),'initial resources')
    return data


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--build',type=Path,default=BUILD)
    cli.add_argument('--record',action='store_true')
    args=cli.parse_args()
    report=analyze(args.build)
    out=Path(__file__).with_suffix('.json')
    if args.record:
        with out.open('x') as f:
            f.write(dump(report))
    require(json.loads(out.read_bytes())==report,'polish receipt')
    for phase in ['initial','final']:
        r=report[phase]
        print('PASS',phase,r['timing']['wns_ps'],r['area'],'identical netlist',r['identical'])
