"""第 34 轮。绑定同一份 RTL、VCS 原语、官方测试向量和第 33 轮 C 参考回执。"""
from hashlib import sha256
from pathlib import Path
import importlib.util
import json
import os
import re
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
BUILD = (ROOT/'../../../../build/reuse/thirtyfourth/verification').resolve()
BENCH = 'tb/tb_tri_kem.sv'
LIST = 'rtl/sources.f'
PRIMITIVES = ('LUT6_2','LUT6','RAM128X1S','CARRY4','FDRE','RAM32M','RAM64M','RAMB18E1')
SUITES = {'smoke': 2, 'full': 100}
LEVELS = (1,3,5)
OPS = ('keygen','encaps','decaps','invalid_u','invalid_v','invalid_salt','invalid_padding')


def require(ok, message):
    if not ok:
        raise ValueError(message)


def sha(data):
    return sha256(data).hexdigest()


def digest(path):
    return sha(path.read_bytes())


def dump(obj):
    return json.dumps(obj, indent=2, ensure_ascii=False)+'\n'


def arguments(parser):
    parser.add_argument('tag',help='独立构建名，同名必须匹配 RTL 摘要')
    parser.add_argument('--suite', choices=SUITES, default='smoke')
    parser.add_argument('--build', type=Path, default=BUILD, help='包含各 TAG 的构建目录')
    parser.add_argument('--source33',type=Path,default=ROOT.parent/'thirtythird',
                        help='第 33 轮源码或解压后的 hqc33 目录')
    parser.add_argument('--data33',type=Path,help='外部向量与对照日志根目录，默认随第 33 轮工程定位')
    args = parser.parse_args()
    require(re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9._-]*',args.tag), 'invalid build tag')
    args.trial = args.build.resolve()/args.tag
    return args


def rtl_files(root):
    names=(root/LIST).read_text().splitlines()
    require(names and len(set(names))==len(names), 'empty or duplicate RTL list')
    for s in names:
        p=Path(s)
        require(p.parts and p.parts[0]=='rtl' and '..' not in p.parts and str(p)==s and
                p.suffix in ('.sv','.v'), f'invalid RTL entry {s}')
    return names


def identity(root):
    names=rtl_files(root)
    files={s:digest(root/s) for s in [LIST,*names]}
    manifest=''.join(f'{h}  {name}\n' for name,h in files.items())
    if (root/'sources.sha').is_file():
        require((root/'sources.sha').read_bytes()==manifest.encode(),'source manifest does not match RTL')
    return dict(rtl_sha256=sha(manifest.encode()),rtl=files)


def models(root):
    body='\n'.join((root/s).read_text() for s in rtl_files(root))
    body=re.sub(r'/\*.*?\*/|//[^\n]*','',body,flags=re.S)
    return ['glbl.v',*(f'unisims/{name}.v' for name in PRIMITIVES
                        if re.search(rf'\b{name}\s*(?:#\s*\(|\w+\s*\()',body))]


def vendor():
    return Path(os.environ['VIVADO_HOME'])/'data/verilog/src'


def compile_cmd(root, library):
    return ['vcs','-full64','-timescale=1ns/1ps','-sverilog',
            *['snapshot/'+s for s in rtl_files(root)],'snapshot/'+BENCH,
            *[str(library/s) for s in models(root)],'-top','tb_tri_kem','-top','glbl','-o','simv']


def verify_compile(trial, live):
    root=trial/'snapshot'
    meta=json.loads((trial/'compile.json').read_text())
    require(meta['snapshot']==identity(root), 'RTL snapshot mismatch')
    require(digest(root/BENCH)==meta['bench']==digest(ROOT/BENCH), 'bench mismatch')
    require(list(meta['models'])==models(root), 'UNISIM list')
    cmd=meta['command']
    require(cmd==compile_cmd(root,Path(cmd[5+len(rtl_files(root))]).parent), 'VCS command')
    log=trial/'compile.log'
    text=log.read_text()
    require(digest(log)==meta['log'] and 'CPU time:' in text and
            not re.search(r'^(?:Error|Fatal)',text,re.M|re.I), 'VCS compile log')
    require(all(p in text for p in cmd[4:-6]), 'VCS parsed source list')
    require(re.fullmatch('[0-9a-f]{64}',meta['executable']), 'binary receipt')
    if live:
        require(meta['executable']==digest(trial/'simv'), 'changed simv')
        require(meta['models']=={s:digest(vendor()/s) for s in models(root)}, 'UNISIM changed')
    return meta


def module(name,path):
    spec=importlib.util.spec_from_file_location(name,path)
    loaded=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(loaded)
    return loaded


def reference(source, data=None):
    """调用第 33 轮既有 oracle，按 SHA 对照原始 C 输出及并行版 VCS 记录。"""
    source=source.resolve()
    ref=module('reference',source/'kat/reference.py')
    previous=sys.modules.get('reference')
    sys.modules['reference']=ref
    try:
        campaign=module('campaign',source/'kat/campaign.py')
    finally:
        if previous is None:
            del sys.modules['reference']
        else:
            sys.modules['reference']=previous
    require(campaign.OPS==OPS and tuple(ref.PARAMS)==LEVELS, 'operation order')
    if data is not None:
        ref.WORK=data.resolve()
        ref.UPSTREAM=ref.WORK/'upstream'
    names=['kat/reference.py','kat/campaign.py','kat/reference.json','kat/parallel.json',LIST]
    receipts={name:digest(source/name) for name in names}
    c=json.loads(ref.RECEIPT.read_text())
    prior=json.loads((source/'kat/parallel.json').read_text())
    require(prior['reference']==receipts['kat/reference.json'] and prior['total']==2100, 'C binding')
    for level in LEVELS:
        cases=ref.load(level)
        words=ref.inputs(level,c)
        answers=sha256()
        for case,seed in zip(cases,words,strict=True):
            require(seed[:32]==case['sk'] and seed[-16:]==case['ct'][-16:], 'RNG boundary')
            answers.update(case['pk']+case['sk']+case['ct']+case['ss']*2)
            for kind in range(4):
                answers.update(ref.fallback(level,case,kind)[1])
        witness=c[str(level)]
        require(answers.hexdigest()==witness['answer_sha256'] and witness['official']==ref.STEMS[level],
                f'HQC-{level} C reference')
    records=[]
    for shard,(raw,meta) in enumerate(campaign.prepare()):
        part=f'part{shard:02d}'
        log=ref.WORK/'overlap'/part/'run.log'
        require(prior['shards'][part]==dict(commands=len(meta),log=digest(log),vectors=sha(raw)),
                f'{part} input or baseline checksum')
        rows=[s.split() for s in log.read_text().splitlines() if s.startswith(('TIMING ','PASS '))]
        lines=raw.splitlines(keepends=True)
        require(len(rows)==2*len(meta) and int(lines[0])==len(meta),part)
        offset=1
        for i,desc in enumerate(meta):
            level,case,op,ni,no,stall=desc
            require((case,op,level//2,stall)==(len(records)//21,len(records)//3%7,len(records)%3,case%2),
                    'benchmark sequence')
            end=offset+ni+no+1
            require(rows[2*i][:2]==['TIMING',str(i)] and rows[2*i+1][:2]==['PASS',str(i)],part)
            base=tuple(map(int,rows[2*i][2:]+rows[2*i+1][2:]))
            records.append((desc,b''.join(lines[offset:end]),base))
            offset=end
        require(offset==len(lines), 'unconsumed input')
    require(len(records)==2100,'incomplete KAT')
    return records,receipts


def split(records,suite,parts):
    """保持档位交错。完整默认分片与第 33 轮相同，快速组按命令均分。"""
    count=SUITES[suite]
    width=21 if suite=='full' else 1
    n=count*21//width
    require(1<=parts<=n, 'part count')
    blocks=[]
    for i in range(parts):
        rows=records[i*n//parts*width:(i+1)*n//parts*width]
        payload=f'{len(rows)}\n'.encode()+b''.join(row[1] for row in rows)
        blocks.append((payload,rows))
    return blocks


def plan(tag,suite,ref,trial,blocks):
    return dict(tag=tag,suite=suite,compile_sha256=digest(trial/'compile.json'),reference=ref,
                shards={f'part{i:02d}':dict(vectors=sha(data),commands=len(rows))
                        for i,(data,rows) in enumerate(blocks)})
