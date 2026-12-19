"""第 36 轮。复核第 0 组有效 Decaps 的事件时间线和不重叠的分段差值。"""
from argparse import ArgumentParser
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory
import csv
import json
import re
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT.parent/'thirtyfourth/verification'))
from common import (BUILD, LEVELS, compile_cmd, digest, dump, identity, reference, require,
                    sha, vendor, verify_compile)
from check import inspect_log

TAGS = ('lead', 'retain')
EVENTS = ('loaded y_ready secret_done public_start public_done h_start s_first s_last s_submit '
          'h_done rs_done g_start reenc_start r1_early r1_half j_start j_done fo_done output').split()
PHASES = ('early_y', 'overlap', 'reenc_wait', 'resident', 'tail')
NAMES = {(2,0):'decrypt', (0,0):'rebuild', (1,0):'u', (1,1):'v'}


def capture(folder, tag, fast, jobs, payloads):
    meta = verify_compile(fast, live=False)
    require(all(digest(vendor()/p)==h for p,h in meta['models'].items()), 'different UNISIM source')
    command = compile_cmd(fast/'snapshot', vendor())
    command.insert(command.index('-top'), 'timeline.sv')
    if tag=='retain':
        command.insert(4, '+define+RETAIN')
    command += ['-top','decaps_timeline']
    folder.mkdir()
    with TemporaryDirectory(dir=folder, prefix='.compile-') as name:
        trial = Path(name)
        (trial/'snapshot').symlink_to(fast/'snapshot', target_is_directory=True)
        shutil.copyfile(HERE/'timeline.sv', trial/'timeline.sv')
        with (folder/'compile.log').open('x') as log:
            subprocess.run(command, cwd=trial, stdout=log, stderr=subprocess.STDOUT, check=True)

        def simulate(level):
            part = trial/f'level{level}'
            part.mkdir()
            (part/'vectors.txt').write_bytes(payloads[level])
            with (folder/f'level{level}.log').open('x') as log:
                subprocess.run([trial/'simv'], cwd=part, stdout=log, stderr=subprocess.STDOUT, check=True)
            print('finished', tag, level, flush=True)
        with ThreadPoolExecutor(max_workers=jobs) as pool:
            list(pool.map(simulate, LEVELS))


def inputs(records):
    selected = {lev:records[6+i] for i,lev in enumerate(LEVELS)}
    for lev,(desc,_,_) in selected.items():
        require(desc[:3]==(lev,0,2) and desc[-1]==0,'valid decapsulation, case 0')
    return selected, {lev:b'1\n'+r[1] for lev,r in selected.items()}


def inspect(log, record, measurements, observed, tag):
    row = inspect_log(log, [record])[0]
    level = row['level']
    want = [r for r in measurements if (r['level'],r['case'],r['op'])==(str(level),'0','decaps')]
    require(len(want)==1 and all(str(v)==want[0][k] for k,v in row.items() if k!='seq'),
            ('not original decapsulation',tag,level))
    lines = log.read_text().splitlines()
    events = [line.split() for line in lines if line.startswith('EVENT ')]
    require(sorted(mark[1] for mark in events)==sorted(EVENTS), 'event coverage')
    e = {name:int(t) for _,name,t in events}
    require(e['loaded']==0 and e['output']==row['first_output']-row['last_load']==row['core']+1,
            'core boundary')
    spans = [line.split()[1:] for line in lines if line.startswith('SPAN ')]
    products = {}
    for data,old in zip(spans, observed, strict=True):
        func, reuse, resident, start, issue, first, end, words, last, count = map(int,data)
        name = NAMES[func,reuse]
        require(old['level']==level and old['request']==2 and (old['pke'],old['reuse'])==(func,reuse),
                'product order')
        relative = (words, last-start if words else last, count, first-start, end-start, resident)
        require(relative==(old['words'],old['last_input'],old['issues'],old['first_output'],
                           old['last_output'],old.get('resident',0)), 'original product timing')
        require(0<start<issue<first<end<row['core'] and issue+count-1<=end, 'product interval')
        require(resident==int(name=='u' and tag=='retain') and
                (start<last<issue if words else resident and last==0), 'reload')
        products[name] = dict(start=start,issue=issue,first=first,end=end,words=words,resident=bool(resident))
    front = ['rebuild','decrypt'] if tag=='lead' else ['decrypt','rebuild']
    require(list(products)==front+['u','v'], 'product coverage')
    a,b,u,v = products.values()
    d,s = products['decrypt'],products['rebuild']
    require(e['public_start']==s['start']<e['public_done']<s['first']<e['s_first'] and
            e['s_first']<s['end']<e['s_last']<e['g_start'] and
            d['end']<e['rs_done']<e['g_start'] and e['h_start']<e['s_submit']<e['h_done']<e['g_start'],
            'reconstruction and decoder schedule')
    if tag=='lead':
        require(a['start']==e['secret_done']+2 and e['s_last']<e['h_start']==d['start'] and
                e['h_done']<e['rs_done'] and u['start']==e['r1_early']+2, 'lead schedule')
    else:
        require(a['start']==e['y_ready']+1<e['secret_done'] and
                s['start']<e['rs_done']<s['end'] and
                e['h_start']<e['s_first']<e['s_submit']<e['s_last'] and
                u['start']==e['r1_half']+2, 'retain schedule')
    require(a['end']<b['start'] and e['g_start']<e['reenc_start']<e['r1_early']<e['r1_half'] and
            e['j_start']==u['start']<e['j_done']<e['output'] and
            u['end']+1==v['start'] and v['end']<e['fo_done']<e['output'], 'tail schedule')
    boundaries = [1,a['start'],e['g_start'],u['start'],u['end']+1,e['output']]
    phase = {key:y-x for key,x,y in zip(PHASES,boundaries[:-1],boundaries[1:],strict=True)}
    require(min(phase.values())>0 and sum(phase.values())==row['core'], 'phase partition')
    return dict(core=row['core'],elapsed=row['elapsed'],last_load=row['last_load'],
                first_output=row['first_output'],events=e,products=products,phases=phase)


def results(build, folder, records, payloads):
    levels = {str(lev):{} for lev in LEVELS}
    sources = {}
    for tag in TAGS:
        base = build/'verification'/tag
        fast = base/'fast'
        work = folder/tag
        meta = verify_compile(fast, live=False)
        receipt = json.loads((fast/'receipt.json').read_text())
        table = base/'smoke/measurements.csv'
        smoke = json.loads((base/'smoke/summary.json').read_text())
        trace = json.loads((base/'trace/trace.json').read_text())
        require(receipt['tag']==tag and receipt['simulation_copy']==meta['snapshot']['rtl_sha256'] and
                receipt['rtl']==trace['rtl']==smoke['rtl_sha256']==identity(base/'snapshot')['rtl_sha256'] and
                receipt['suites']['smoke']==digest(base/'smoke/summary.json') and
                smoke['measurements']==digest(table), 'verification bindings')
        with table.open() as f:
            measurements = list(csv.DictReader(f))
        text = (work/'compile.log').read_text()
        require('CPU time:' in text and 'timeline.sv' in text and 'decaps_timeline' in text and
                not re.search(r'^(?:Error|Fatal)',text,re.M|re.I) and
                all((Path(p).name if Path(p).is_absolute() else p) in text for p in meta['command'][4:-6]),
                'compile evidence')
        logs = {}
        for i,lev in enumerate(LEVELS):
            old = [p for p in trace['levels'][i]['products'] if p['request']==2]
            log = work/f'level{lev}.log'
            levels[str(lev)][tag] = inspect(log, records[lev], measurements, old, tag)
            logs[str(lev)] = digest(log)
        sources[tag] = dict(rtl=receipt['rtl'],fast=digest(fast/'receipt.json'),
                            trace=digest(base/'trace/trace.json'),compile=digest(work/'compile.log'),logs=logs)
    for lev,pair in levels.items():
        lead,retain = pair['lead'],pair['retain']
        saved = lead['core']-retain['core']
        gain = {p:lead['phases'][p]-retain['phases'][p] for p in PHASES}
        require(sum(gain.values())==saved==lead['elapsed']-retain['elapsed'], 'unexplained cycles')
        require(lead['events']['y_ready']==retain['events']['y_ready'] and
                lead['events']['secret_done']==retain['events']['secret_done'], 'secret sampler changed')
        explain(lead,retain,gain)
        pair.update(saved=saved,gain=gain)
        print(f'HQC-{lev}: {lead["core"]} - {retain["core"]} = {saved}', gain)
    return dict(case=0,levels=levels,bench=digest(HERE/'timeline.sv'),
                vectors={str(lev):sha(payloads[lev]) for lev in LEVELS},sources=sources)


def explain(lead, retain, gain):
    """以实际切换沿复核归因。将并行工作只放进覆盖它的主路径区间。"""
    a, b = lead['events'], retain['events']
    p, q = lead['products'], retain['products']
    require(gain['early_y']==a['secret_done']-a['y_ready']+1, 'y launch')
    for name in ('decrypt','rebuild','v'):
        for edge in ('issue','first','end'):
            require(p[name][edge]-p[name]['start']==q[name][edge]-q[name]['start'], 'product changed')
    require(p['decrypt']['start']-p['rebuild']['end']==q['rebuild']['start']-q['decrypt']['end'],
            'handover gap')
    require(a['g_start']==a['rs_done']+2 and b['g_start']==b['h_done']+2 and
            b['rs_done']<b['public_done'] and b['s_submit']==b['s_first']+2, 'join critical path')
    rs_tail = a['rs_done']-p['decrypt']['end']
    h_tail = b['h_done']-q['rebuild']['end']
    require(gain['overlap']==rs_tail-h_tail, 'reordering')
    require(a['r1_early']-a['g_start']==b['r1_early']-b['g_start'] and
            gain['reenc_wait']==b['r1_early']-b['r1_half'], 'r1 precondition')
    require(gain['resident']==(p['u']['issue']-p['u']['start'])-(q['u']['issue']-q['u']['start']),
            'resident input interval')
    require(a['j_done']<a['fo_done'] and b['j_done']<b['fo_done'] and gain['tail']==0,
            'unaccounted tail')


def run(args):
    records, payloads = inputs(reference(args.source33, args.data33)[0])
    folder = args.output or args.build/'timeline'
    if args.run:
        folder.mkdir(parents=True)
        for tag in TAGS:
            capture(folder/tag, tag, args.build/'verification'/tag/'fast', args.jobs, payloads)
    report = results(args.build, folder, records, payloads)
    output = folder/'timeline.json'
    if args.run:
        with output.open('x') as f:
            f.write(dump(report))
    require(json.loads(output.read_text())==report, 'timeline mismatch')
    print('PASS six decapsulations, 24 product intervals, all core cycles accounted for')


if __name__=='__main__':
    cli = ArgumentParser(description=__doc__)
    cli.add_argument('--run', action='store_true', help='用 VCS 重新采集到新目录')
    cli.add_argument('--build', type=Path, default=BUILD.parents[1]/'thirtysixth')
    cli.add_argument('--output', type=Path, help='默认 BUILD/timeline')
    cli.add_argument('--source33', type=Path, default=ROOT.parent/'thirtythird')
    cli.add_argument('--data33', type=Path)
    cli.add_argument('--jobs', type=int, choices=(1,2,3), default=3)
    options = cli.parse_args()
    options.build = options.build.resolve()
    if options.output:
        options.output = options.output.resolve()
    run(options)
