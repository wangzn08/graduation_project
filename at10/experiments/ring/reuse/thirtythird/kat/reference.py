"""复算 v5.1.0 官方 KAT，生成只用于测试的确定性输入，并核对便携 C 的输出。"""
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256, sha3_256, shake_256
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import json
import subprocess

HERE = Path(__file__).resolve().parent
SRC = HERE.parent
ARCHIVE = (SRC/'evidence').is_dir()
if ARCHIVE:
    WORK = SRC/'evidence/kat'
    REF = SRC/'reference/model_v51'
else:
    WORK = SRC.parents[3]/'build/reuse/thirtythird/external'
    REF = SRC.parents[4]/'latest/c_ref/model_v51'
UPSTREAM = WORK/'upstream'
STEMS = {
    1: 'c3f6ce304a00685e3aa356ef7cd81dbb35d985a1ff7123610bed9582e3638c1e',
    3: '7dcb2b670d1e108c0d7dc0c88b466c63c121de5ac4f96fd2e868c7040065a4ff',
    5: 'e5066df4ec3dbe012d60a4a66ce5e0c2f1996d11af8a8eb66333f15b51095edb',
}
BASE = 'https://gitlab.com/pqc-hqc/hqc/-/raw/v5.1.0/kats/ref'
PARAMS = {1: (17669, 16), 3: (35851, 24), 5: (57637, 32)}
SOURCE = SRC/'tb/reference.c'
RECEIPT = HERE/'reference.json'


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(p):
    return sha256(p.read_bytes()).hexdigest()


def load(level, fetch=False):
    file = UPSTREAM/f'hqc-{level}.rsp'
    if fetch and not file.exists():
        file.parent.mkdir(parents=True, exist_ok=True)
        url = f'{BASE}/hqc-{level}/PQCkemKAT_32.rsp'
        data = subprocess.check_output(['curl','-fsSL','--max-time','360','--retry','2',url])
        require(sha256(data).hexdigest()==STEMS[level], 'download digest')
        with file.open('xb') as out:
            out.write(data)
    require(digest(file)==STEMS[level], f'{file} checksum')
    title, *rows = file.read_text().strip().split('\n\n')
    require(title==f'# HQC-{level}' and len(rows)==100, file)
    cases = []
    for i,row in enumerate(rows):
        record = dict(line.split(' = ') for line in row.splitlines())
        require(record.pop('count')==str(i) and set(record)=={'seed','pk','sk','ct','ss'}, i)
        cases.append({k:bytes.fromhex(v) for k,v in record.items()})
    return cases


def material(seed,k):
    """按参考库 lib/nist-rng/rng.c 的请求边界还原测试输入。仅用于公开向量。"""
    def blocks(state,n):
        v = int.from_bytes(state[32:],'big')
        values = b''.join(((v+i+1) % 2**128).to_bytes(16,'big') for i in range(n))
        return subprocess.check_output(['openssl','enc','-aes-256-ecb','-K',state[:32].hex(),
                                        '-nopad','-nosalt'],input=values)
    state = bytes(a^b for a,b in zip(seed,blocks(bytes(48),3),strict=True))
    fields = []
    for size in (32,k,16):
        data = blocks(state,(size+15)//16 + 3)
        fields.append(data[:size])
        state = data[-48:]
    return b''.join(fields)


def inputs(level, records):
    payload = (WORK/f'input-{level}.bin').read_bytes()
    size = 48+PARAMS[level][1]
    require(len(payload)==100*size, 'KAT input length')
    require(sha256(payload).hexdigest()==records[str(level)]['input_sha256'],f'HQC-{level} inputs')
    return [payload[i:i+size] for i in range(0,len(payload),size)]


def fallback(level, case, index):
    """在原始密文字节上构造单比特变体，独立检查隐式拒绝输出。"""
    n,k = PARAMS[level]
    altered = bytearray(case['ct'])
    pos,bit = [(0,1),(-17,128),(-1,1),((n+7)//8-1,128)][index]
    altered[pos] ^= bit
    sigma = shake_256(case['sk']+bytes([k])).digest(32+k)[32:]
    prefix = sha3_256(case['pk']+b'\x01').digest()+sigma
    key = sha3_256(prefix+altered+b'\x03').digest()
    require(key!=case['ss'],'unexpected valid key for rejection case')
    return bytes(altered),key


def validate(level, directory, fetch, record):
    cases = load(level,fetch)
    n,k = PARAMS[level]
    sources = sorted(p for d in ('src/common','src/ref') for p in (REF/d).glob('*.c'))
    sources += [REF/'lib/fips202/fips202.c']
    folders = ['src/common','src/ref','lib/fips202',f'src/common/hqc-{level}', f'src/ref/hqc-{level}']
    deps = [*sources, *(p for d in folders for p in (REF/d).glob('*.h'))]
    compiler = directory/f'ref-{level}'
    subprocess.run(['gcc','-O2','-std=c11','-DREF_MODE',f'-DLEVEL={level}',
                    *['-I'+str(REF/d) for d in folders],SOURCE,*sources,'-o',compiler], check=True)
    payload = bytearray()
    answers = sha256()
    for i,case in enumerate(cases):
        data = material(case['seed'],k)
        require(data[:32]==case['sk'] and data[-16:]==case['ct'][-16:], (level,i,'RNG'))
        payload.extend(data)
        raw = subprocess.check_output([compiler],input=data)
        expected = case['pk']+case['sk']+case['ct']+case['ss']*2
        expected += b''.join(fallback(level,case,variant)[1] for variant in range(4))
        require(raw==expected,(level,i,'C vs official KAT and J'))
        answers.update(raw)
    for bad in (data[:-1],data+b'\0'):
        proc = subprocess.run([compiler],input=bad,stdout=subprocess.PIPE)
        require(proc.returncode==1 and not proc.stdout,'input length negative control')
    file = WORK/f'input-{level}.bin'
    if record and not file.exists():
        with file.open('xb') as out:
            out.write(payload)
    require(file.read_bytes()==payload, 'changed KAT input')
    return dict(official=STEMS[level],cases=len(cases),rejections=4*len(cases),bits=n,
                input_sha256=digest(file),answer_sha256=answers.hexdigest(),driver=digest(SOURCE),
                reference={str(p.relative_to(REF)):digest(p) for p in sorted(deps)})


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--fetch',action='store_true')
    cli.add_argument('--record',action='store_true')
    args = cli.parse_args()
    require(not ARCHIVE or not (args.record or args.fetch), 'read-only archive')
    with TemporaryDirectory() as tmp, ThreadPoolExecutor(max_workers=3) as pool:
        jobs = {str(l):pool.submit(validate,l,Path(tmp),args.fetch,args.record) for l in PARAMS}
        results = {l:job.result() for l,job in jobs.items()}
    if args.record and not RECEIPT.exists():
        with RECEIPT.open('x') as out:
            out.write(json.dumps(results,indent=2)+'\n')
    require(json.loads(RECEIPT.read_bytes())==results, 'reference receipt')
    print('PASS C vs v5.1.0 KAT × 300, rejection vs J × 1200, malformed lengths × 6')


if __name__ == '__main__':
    main()
