"""第 34 轮。级联译码器独立回放与离线复核。"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
BUILD = ROOT/'evidence' if (ROOT/'evidence').is_dir() else (ROOT/'../../../../build/reuse/thirtyfourth').resolve()
PARAMS = ((46, 16, 3, 499), (56, 24, 5, 694), (90, 32, 5, 1379))
STREAMS = '31e27654124d35b22d0b97083238c68800ae3501744f5da74cb73fc6282bf8ce'
VECTORS = ('45c9ed850fc1e3b5d854b2ab8aa68e552a6ddd5cb2c1d889873552b03b5b2e05',
           '81b750b221f8e5d88b2ffa044a06aa186d4fbbdcca0611671a8634806055f6cf',
           '09b57a18962d2a0a82a34d27c8bcf8ad7ae638adcbae851b5617766975228261')
GAMMA = 'c0347e9d3606c7dadb53dcd8e5118298be2987c2fcb5b2bc34ecf28090983f71'
DECODER = 'e449b24a28dc03cca4ae2358defea6781347a4393d6c0ccd6f76b5b6aa53d60d'


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def save(path, value):
    with path.open('x') as f:
        json.dump(value, f, indent=2)
        f.write('\n')


def vendor():
    return Path(os.environ['VIVADO_HOME'])/'data/verilog/src'


def invoke(cmd, work, log):
    with log.open('x') as f:
        subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT, check=True, cwd=work, timeout=900)
    print('completed', log, flush=True)


def design(source, expected):
    names = ['rtl/sources.f', *(source/'rtl/sources.f').read_text().splitlines()]
    manifest = ''.join(f'{digest(source/name)}  {name}\n' for name in names).encode()
    require(sha256(manifest).hexdigest() == expected == digest(source/'sources.sha'), source)
    return [source/name for name in names[1:]]


def capture(build, group):
    group.mkdir(parents=True)
    files = design(build/'designs/gamma', GAMMA)
    models = [vendor()/'glbl.v', *(vendor()/'unisims'/f'{p}.v' for p in ('LUT6_2','LUT6','CARRY4'))]
    bench = ROOT/'tb/tb_tri_kem.sv'
    cmd = ['vcs', '-full64', '-timescale=1ns/1ps', '-sverilog', *files, bench, HERE/'observe.sv',
           *models, '-top', 'tb_tri_kem', '-top', 'observe', '-top', 'glbl', '-o', 'simv']
    with TemporaryDirectory(dir=group) as name:
        work = Path(name)
        invoke(cmd, work, group/'compile.log')
        def run(m):
            tag = f'level{2*m+1}'
            vectors = build/f'verification/gamma/trace/{tag}/vectors.txt'
            require(digest(vectors) == VECTORS[m], vectors)
            (work/tag).mkdir()
            (work/tag/'vectors.txt').write_bytes(vectors.read_bytes())
            invoke([work/'simv'], work/tag, group/f'{tag}.log')
        with ThreadPoolExecutor(max_workers=3) as pool:
            list(pool.map(run, range(3)))
        save(group/'commands.json', dict(command=list(map(str, cmd)), simv=digest(work/'simv'),
             models={p.name:digest(p) for p in models}, inputs=VECTORS, gamma=GAMMA,
             bench=digest(bench), observe=digest(HERE/'observe.sv'),
             logs={p.name:digest(p) for p in sorted(group.glob('*.log'))}))


def verify_log(group, logs):
    info = json.loads((group/'commands.json').read_bytes())
    require(info['logs'] == {name: digest(group/name) for name in logs}, group)
    require(re.fullmatch('[a-f0-9]{64}', info['simv']), 'binary receipt')
    require('glbl.v' in info['models'] and all(re.fullmatch('[a-f0-9]{64}', val)
            for val in info['models'].values()), 'UNISIM receipts')
    for name in logs:
        body = (group/name).read_text()
        require(not re.search(r'^(Error|Fatal|\$fatal)', body, re.M|re.I), name)
        if name == 'run.log' or name.startswith('level'):
            require(body.count('$finish at simulation time') == 1, name)
    return info


def observed(group):
    info = verify_log(group, ['compile.log','level1.log','level3.log','level5.log'])
    require(info['gamma']==GAMMA and info['inputs']==list(VECTORS)
            and info['bench']==digest(ROOT/'tb/tb_tri_kem.sv')
            and info['observe']==digest(HERE/'observe.sv')
            and info['command'][-8:]==['-top','tb_tri_kem','-top','observe','-top','glbl','-o','simv'],
            'gamma capture')
    # 固定逐拍样本。重新采集时只允许工具时间戳及其他非事件信息改变。
    hashes = ('bf463fff5ece8fceb5098faaee96a04557f2d65e4031ae0a3e9b4bb4efcf4536',
              '0134ea316506695692f861207dce1abc11582b5a717b0dff2e2c0a05bddd8f8b',
              'd2167ff6cc439b9d0d8cf7d98e5538b427da3b2dc53bbf7b298ef36a2e3929ac')
    samples = []
    for m, (n, k, c, _) in enumerate(PARAMS):
        text = (group/f'level{2*m+1}.log').read_text()
        require('TRI KEM PASS commands=3 invalid_commands=2 reset=1' in text.splitlines(), m)
        events = re.findall(r'^(?:BEGIN|IN|OUT) .*\n', text, re.M)
        require(sha256(''.join(events).encode()).hexdigest()==hashes[m], f'gamma {m}')
        rows = [line.split() for line in events[1:]]
        ticks = [int(r[1]) for r in rows[:n*c]]
        words = [r[3] for r in rows[:n*c]]
        decoded = ''.join(r[3] for r in rows[n*c:])
        bursts = ((197,36), (356,53), (542,68))
        first, spacing = bursts[m]
        cadence = [first + spacing*b+i for b in range(n*c//5+1) for i in range(6-(b%4==0))]
        require(ticks==cadence[:n*c] and [int(r[2]) for r in rows[:n*c]]==list(range(n*c)), m)
        moment = timing(m,ticks)
        outputs = [(int(r[1]), int(r[2]), int(r[4])) for r in rows[n*c:]]
        require(outputs==[(moment['last_output']-j,j,int(j==0)) for j in reversed(range(k))], m)
        samples.append((ticks,words,decoded))
    return samples


def timing(m, ticks):
    n, k, c, rs = PARAMS[m]
    require(len(ticks)==n*c and ticks[0]>=1, 'input count')
    require(all(b>a for a,b in zip(ticks,ticks[1:])) and
            all(b>=a+24 for a,b in zip(ticks,ticks[6:])), 'stream contract')
    # RM 等一组完整写入后在下一拍开始读，连续两组间隔至少 16 拍。
    begin = -16
    for t in ticks[c-1::c]:
        begin = max(begin+16, t+1)
    end = begin+c+42+1+rs
    return dict(first_input=ticks[0], last_input=ticks[-1], first_output=end-k+1,
                last_output=end, latency=end-ticks[0], tail=end-ticks[-1])


def references(build):
    path = build/'codec/compact/streams.txt'
    require(digest(path)==STREAMS, '108 C reference vectors')
    source = iter(path.read_text().splitlines())
    require(next(source)=='108', path)
    cases = []
    for idx in range(108):
        m = idx%3
        n, k, copies, rs = PARAMS[m]
        header = next(source).split()
        require([int(header[i]) for i in (0,1,2,3,6)]==[m,n,k,n*copies,rs], idx)
        data = [next(source).split()[1] for _ in range(n*copies)]
        if idx//3 in (2,5,6,8,9):
            cases.append((idx,data,header[-1]))
    require(next(source,None) is None and len(cases)==15, 'C samples')
    return cases


def replay(build):
    trace = observed(build/'codec/standalone/capture')
    cases = references(build)
    clocks = {'gamma':[t for t,_,_ in trace],
              'tight':[[1+24*(i//6)+i%6 for i in range(n*c)] for n,_,c,_ in PARAMS]}
    moments = {name:{str(2*m+1):timing(m,t) for m,t in enumerate(values)}
               for name,values in clocks.items()}
    frames = [(m,t,rx,out,-1) for m,(t,rx,out) in enumerate(trace)]
    for profile, times in clocks.items():
        for idx,rx,out in cases:
            case, m = divmod(idx,3)
            t = times[m]
            cut = -1
            if profile=='gamma' and case==2:
                cut = t[4]                         # 首组刚结束
            if profile=='gamma' and case==5:
                cut = t[-1]+120                    # 最后一个输入后的 RS 运算
            if profile=='tight' and case==9:
                cut = timing(m,t)['first_output']  # 已交付一个消息字节
            frames.append((m,t,rx,out,cut))
    vectors = [str(len(frames))]
    expected = ['STARTUP gsr=1_to_0 reset=4']
    checks = resets = 0
    for f,(m,t,rx,out,cut) in enumerate(frames):
        k = PARAMS[m][1]
        first, end = (timing(m,t)[key] for key in ('first_output','last_output'))
        require(len(out)==2*k and len(t)==len(rx), f)
        vectors.append(f'{m} {len(t)} {k} {end} {cut} {out}')
        vectors.extend(f'{a} {word}' for a,word in zip(t,rx,strict=True))
        for attempt in ([0,1] if cut>=0 else [1]):
            stop = end if attempt else cut
            delivered = max(0,stop-first+1)
            for i in range(delivered):
                addr = k-1-i
                expected.append(f'BYTE {f} {attempt} {first+i} {addr} {out[i*2:i*2+2]} {int(addr==0)}')
            if not attempt:
                expected.append(f'RESET {f} {cut} {sum(a<=cut for a in t)} {delivered}')
                resets += 1
        checks += k
        expected.append(f'FRAME {f} {m} {len(t)} {k} {t[0]} {t[-1]} {first} {end}')
    expected.append(f'PASS frames={len(frames)} resets={resets} idle=32')
    meta = dict(frames=len(frames), resets=resets, bytes=checks, timing=moments,
                source_frames=[i for i,_,_ in cases], streams_sha256=STREAMS)
    return ('\n'.join(vectors)+'\n').encode(), expected, meta


def routed(build, live):
    physical = build/'physical/decoder'
    require('ROUTE_COMPLETE' in (physical/'route.log').read_text().splitlines(), 'route incomplete')
    lines = (physical/'sources.sha').read_text().splitlines()
    manifest = ''.join(f'{s}\n' for s in lines if s.split()[1].startswith('rtl/')).encode()
    require(sha256(manifest).hexdigest()==DECODER, 'routed RTL')
    net = physical/'physical.v'
    if live or net.is_file():
        require('module hqc_tri_decode' in net.read_text(), 'netlist top')
        return digest(net)
    return None


def simulate(build, gate, payload):
    group = build/'codec/standalone'/('gate' if gate else 'rtl')
    net = routed(build, True) if gate else None
    files = design(build/'designs/decoder', DECODER)
    tb = HERE/'tb_decode.sv'
    models = [vendor()/'glbl.v']
    if gate:
        path = build/'physical/decoder/physical.v'
        names = sorted(set(re.findall(r'^  ([A-Z][A-Z0-9_]+) ',path.read_text(),re.M)))
        models += [vendor()/f'unisims/{p}.v' for p in names]
        require('FDRE' in names and all(p.is_file() for p in models), names)
        cmds = dict(unisim=['vlogan','-full64','+v2k','-timescale=1ns/1ps',*models,path],
                    bench=['vlogan','-full64','-sverilog','-timescale=1ns/1ps',tb],
                    compile=['vcs','-full64','-timescale=1ns/1ps','tb_decode','glbl','-o','simv'])
    else:
        cmds = dict(compile=['vcs','-full64','-timescale=1ns/1ps','-sverilog',*files,tb,*models,
                             '-top','tb_decode','-top','glbl','-o','simv'])
    group.mkdir()
    with TemporaryDirectory(dir=group) as name:
        work = Path(name)
        for step,cmd in cmds.items():
            invoke(cmd,work,group/f'{step}.log')
        (work/'vectors.txt').write_bytes(payload)
        invoke(['./simv'],work,group/'run.log')
        if gate:
            require(routed(build,True)==net, 'netlist changed during replay')
        save(group/'commands.json',dict(commands={k:list(map(str,v)) for k,v in cmds.items()},
             models={p.name:digest(p) for p in models}, simv=digest(work/'simv'),
             rtl_sha256=DECODER, bench=digest(tb), vectors=sha256(payload).hexdigest(), netlist=net,
             logs={p.name:digest(p) for p in sorted(group.glob('*.log'))}))


def source_manifest(build):
    names = ['rtl/sources.f', *(HERE/'sources.f').read_text().splitlines()]
    sources = [HERE/'sources.f', ROOT/names[1], HERE.parent/'compact/hqc_rs_forward.sv',
               ROOT/names[3], HERE/names[4]]
    raw = ''.join(f'{digest(p)}  {name}\n' for p,name in zip(sources,names,strict=True))
    require(sha256(raw.encode()).hexdigest()==DECODER, 'decoder source files')
    staged = build/'designs/decoder'
    if (staged/'rtl/sources.f').is_file():
        design(staged,DECODER)
    return names[1:]


def inspect_group(build, gate, payload, expected):
    group = build/'codec/standalone'/('gate' if gate else 'rtl')
    info = verify_log(group,['compile.log','run.log'] + (['unisim.log','bench.log'] if gate else []))
    require(info['rtl_sha256']==DECODER and info['bench']==digest(HERE/'tb_decode.sv')
            and info['vectors']==sha256(payload).hexdigest(), 'bench or input identity')
    cmds = info['commands']
    files = source_manifest(build)
    if gate:
        net = routed(build,False)
        require(re.fullmatch('[a-f0-9]{64}', info['netlist']) and
                (net is None or net==info['netlist']), 'gate SHA256')
        require(cmds['compile']==['vcs','-full64','-timescale=1ns/1ps','tb_decode','glbl','-o','simv']
                and cmds['unisim'][:4]==['vlogan','-full64','+v2k','-timescale=1ns/1ps']
                and cmds['bench'][:-1]==['vlogan','-full64','-sverilog','-timescale=1ns/1ps']
                and cmds['bench'][-1].endswith('/standalone/tb_decode.sv')
                and cmds['unisim'][-1].endswith('/physical/decoder/physical.v')
                and [Path(p).name for p in cmds['unisim'][4:-1]]==list(info['models'])
                and 'FDRE.v' in info['models'], 'gate command')
        parsed = {'unisim':cmds['unisim'][4:], 'bench':cmds['bench'][-1:]}
    else:
        cmd = cmds['compile']
        require(info['netlist'] is None and cmd[:4]==['vcs','-full64','-timescale=1ns/1ps','-sverilog']
                and cmd[-6:]==['-top','tb_decode','-top','glbl','-o','simv']
                and all(p.endswith('/designs/decoder/'+s) for p,s in zip(cmd[4:-8],files,strict=True))
                and cmd[-8].endswith('/standalone/tb_decode.sv')
                and cmd[-7].endswith('/glbl.v'), 'RTL command')
        parsed = {'compile':cmd[4:-6]}
    for step,sources in parsed.items():
        log = (group/f'{step}.log').read_text()
        require(all(f"Parsing design file '{p}'" in log for p in sources), f'{step} file list')
    body = (group/'run.log').read_text().splitlines()
    actual = [s for s in body if s.startswith(('STARTUP ', 'BYTE ', 'RESET ', 'FRAME ', 'PASS '))]
    require(actual==expected, f'{group}: output event mismatch')
    return info


def summarize(build, gate):
    payload, expected, data = replay(build)
    rtl = inspect_group(build,False,payload,expected)
    net = None
    if gate:
        physical = inspect_group(build,True,payload,expected)
        require(physical['models']['glbl.v']==rtl['models']['glbl.v'], 'global reset model')
        net = physical['netlist']
    groups = ['capture','rtl']+(['gate'] if gate else [])
    data.update(netlist=net, rtl_sha256=DECODER, equivalent=gate, sdf=False,
                vectors=rtl['vectors'], bench=rtl['bench'], gamma=GAMMA,
                receipts={s:digest(build/f'codec/standalone/{s}/commands.json') for s in groups})
    return data


def verify(build, gate=True):
    """离线入口，返回复核过的计时和通过帧数。"""
    build = Path(build)
    base = build/'codec/standalone'
    data = summarize(build,False)
    require(data==json.loads((base/'rtl.json').read_bytes()), 'RTL summary')
    if gate:
        data = summarize(build,True)
        require(data==json.loads((base/'results.json').read_bytes()), 'gate summary')
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--build',type=Path,default=BUILD,help='本轮构建或证据根目录')
    action = parser.add_mutually_exclusive_group()
    action.add_argument('--rtl',action='store_true',help='观察 gamma 并回放 RTL')
    action.add_argument('--gate',action='store_true',help='使用同一测试台回放布线后功能网表')
    action.add_argument('--rtl-only',action='store_true',help='只读复核 RTL')
    args = parser.parse_args()
    build = args.build.resolve()
    base = build/'codec/standalone'
    gate = not (args.rtl or args.rtl_only)
    if args.rtl or args.gate:
        if args.rtl and not (base/'capture').exists():
            capture(build,base/'capture')
        if args.gate:
            verify(build,False)
        if not (base/('gate' if gate else 'rtl')).exists():
            simulate(build,gate,replay(build)[0])
        path = base/('results.json' if gate else 'rtl.json')
        if not path.exists():
            save(path,summarize(build,gate))
    data = verify(build,gate)
    print('PASS', 'RTL + gate' if gate else 'RTL', data['frames'], 'frames,', data['resets'], 'resets')
    for name,levels in data['timing'].items():
        print(name,'latency / tail',*(f"{r['latency']}/{r['tail']}" for r in levels.values()))


if __name__=='__main__':
    main()
