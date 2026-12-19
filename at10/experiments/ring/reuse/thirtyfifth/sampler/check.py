"""零 DSP 采样器。重放公开种子、极端重试和同地址冲突，检查提前启动条件。"""
from pathlib import Path
import argparse
import json
import sys
from hashlib import sha256
from tempfile import TemporaryDirectory
import importlib.util

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT.parent/'thirtyfourth/sampler'
spec=importlib.util.spec_from_file_location('watch',BASE/'fast/check.py')
watch=importlib.util.module_from_spec(spec)
spec.loader.exec_module(watch)


def measure(tag):
    source=ROOT/'candidates'/tag/'hqc_tri_support.sv'
    bench=watch.alpha.TB
    early=BASE/'finish/early.svh'
    data,meta=watch.alpha.vectors()
    watch.require(len(meta)==624,'coverage')
    watch.RTL=source
    with TemporaryDirectory() as tmp:
        tb=Path(tmp)/'bench.sv'
        raw=bench.read_text().replace("wire take, done;", "wire take, done, early;")
        tb.write_text(raw.replace('endmodule',early.read_text()+'\nendmodule'))
        # 在前组 CAPTURE 利用空闲写口预清下一组。每两次单字清除等价一拍双口清除。
        old_watch=watch.WATCH
        if "wire prune =" in source.read_text():
            watch.WATCH=Path(tmp)/'watch.sv'
            watch.WATCH.write_text(old_watch.read_text().replace('if(phase==5) begin',"""
            if(tb_hqc51_sampler.dut.prune) begin
                if(wa[9]===tb_hqc51_sampler.dut.bank || wa[8:0]!==tb_hqc51_sampler.dut.count ||
                   tb_hqc51_sampler.dut.data!==0 || wa===wb) $fatal(1,"preclear mismatch");
                clear_words=clear_words+1;
                if(!wa[0]) clear_cycles=clear_cycles+1;
            end
            if(phase==5) begin"""))
        watch.alpha.TB=tb
        try:
            stats,counts=watch.simulate(data,meta)
        finally:
            watch.alpha.TB=bench
            watch.WATCH=old_watch
    levels={}
    for level in (1,3,5):
        vals=[]
        for enc in (0,1):
            series=[stats[i,enc,level][0] for i in range(100)]
            vals.append(dict(min=min(series),max=max(series),mean=sum(series)/100,
                             late=stats['late',enc,level][0]))
        levels[str(level)]=vals
    return dict(tag=tag,rtl=sha256(source.read_bytes()).hexdigest(),vectors=sha256(data).hexdigest(),
                levels=levels,counts=counts,trials=len(stats),resets=2,
                all_cycles=sha256(json.dumps(list(stats.values())).encode()).hexdigest())


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('tag')
    cli.add_argument('--record',action='store_true')
    a=cli.parse_args()
    r=measure(a.tag)
    out=Path(__file__).with_name(a.tag+'.json')
    if a.record:
        with out.open('x') as f:
            f.write(json.dumps(r,indent=2)+'\n')
    watch.require(r==json.loads(out.read_bytes()),'sampler mismatch')
    print('PASS',a.tag,r['trials'],'requests, 2 resets',r['levels'])
