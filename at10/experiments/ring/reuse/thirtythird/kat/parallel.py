"""在 J 并行实验顶层上复用主回归的全部命令，逐条核对拍数变化。"""
import argparse
import json
import campaign as base
import summarize as report

TRIAL = base.WORK/'overlap'
RESULT = base.HERE/'parallel.json'
SOURCES = base.SRC/'overlap/rtl/sources.f'
FILES = [base.SRC/s for s in SOURCES.read_text().splitlines()]


def configure():
    # 仅改变本次进程的输入清单与输出目录。主测试台及所有向量仍来自原回归。
    base.require(FILES[:-1]==base.RTL[:-1] and FILES[-1]==base.SRC/'overlap/rtl/kem/hqc_tri_kem.sv',
                 'only replace the KEM top')
    base.LIST = report.LIST = SOURCES
    base.RTL = report.RTL = FILES
    base.TRIAL = report.TRIAL = TRIAL


def compare():
    result=report.summarize()
    changes={str(l):set() for l in base.PARAMS}
    for idx,(data,meta) in enumerate(base.prepare()):
        name=f'part{idx:02d}'
        ref=report.inspect(base.WORK/'hardware'/name,data,meta)
        alt=report.inspect(TRIAL/name,data,meta)
        for a,b in zip(ref,alt,strict=True):
            for key in ('level','case','op','collisions','retries','patches'):
                base.require(a[key]==b[key],(key,a,b))
            diff=a['core']-b['core']
            if a['op'] in base.OPS[:2]:
                base.require(diff==0,'KG/ENC timing')
            else:
                changes[str(a['level'])].add(diff)
    savings={l:sorted(v) for l,v in changes.items()}
    result['saved_by_decaps']=savings
    result['baseline']=base.digest(base.RESULT)
    return result


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    group=parser.add_mutually_exclusive_group()
    group.add_argument('--run',action='store_true')
    group.add_argument('--record',action='store_true')
    parser.add_argument('--jobs',type=int,default=base.SHARDS,choices=range(1,base.SHARDS+1))
    args=parser.parse_args()
    configure()
    if args.run:
        base.run(args.jobs)
    result=compare()
    if (args.run or args.record) and not base.ARCHIVE and not RESULT.exists():
        with RESULT.open('x') as f:
            f.write(json.dumps(result,indent=2)+'\n')
    base.require(json.loads(RESULT.read_bytes())==result,'parallel receipt')
    print('PASS VCS overlap',result['total'],'commands, saved',result['saved_by_decaps'])


if __name__=='__main__':
    main()
