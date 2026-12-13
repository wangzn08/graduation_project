"""Check the exact HQC-1 master-seed derivation, candidate stream and bounded obligations."""
import argparse
from hashlib import sha256, sha3_512, shake_256
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
from time import monotonic

ROOT = Path(__file__).resolve().parents[2]
REV = '213ae282d184beaad2c51f23987f438934e9e39e'
N, WEIGHT, THRESHOLD = 17669, 67, 16767881
LIMIT = 202


def seed_pair(master):
    pke = shake_256(master+b'\x10').digest(32)
    pair = sha3_512(pke+b'\x02').digest()
    return pke, pair[:32], pair[32:]


def sample(raw, offset):
    positions = set()
    while len(positions) < WEIGHT:
        if offset+3 > len(raw):
            raise RuntimeError('Verification prefix exhausted')
        word = int.from_bytes(raw[offset:offset+3], 'little')
        offset += 3
        if word < THRESHOLD:
            positions.add(word % N)
    return positions, offset


def supports(dk):
    raw = shake_256(dk).digest(6*LIMIT)
    y, split = sample(raw, 0)
    x, end = sample(raw, split)
    return y, x, split, end-split


def concrete(design):
    vectors = ROOT/'tb/vectors_v51'
    def vector(case, suffix):
        return bytes.fromhex((vectors/f'case_{case:03}_{suffix}.mem').read_text())
    log = design/'build/tb_hqc51_keygen_keygen.log'
    trace = {int(i):(int(ny),int(nx)) for i,ny,nx in re.findall(
        r'^# KG_SUPPORT1 case=(\d+) Y_edge=\d+ Y_bytes=(\d+) X_edge=\d+ X_bytes=(\d+)',log.read_text(), re.M)}
    assert len(trace) == 100 and '# HQC51 KEYGEN PASS: cases=100 ' in log.read_text()
    mask = (1<<N)-1
    for i in range(100):
        pke, dk, ek = seed_pair(vector(i,'dk')[:32])
        assert (pke, dk, ek) == tuple(vector(i, name) for name in ['seed_pke','seed_dk','seed_ek'])
        y, x, ny, nx = supports(dk)
        assert (ny,nx) == trace[i]
        h = int.from_bytes(shake_256(ek).digest((N+7)//8),'little') & mask
        public = sum(1<<bit for bit in x)
        for bit in y:
            public ^= ((h<<bit)&mask) | (h>>(N-bit))
        assert ek+public.to_bytes((N+7)//8,'little') == vector(i,'ek')
    # An exhaustively covered subset: the low 16 bits range over every value.
    maxima = [0,0,0]
    for seed in range(1<<16):
        _, dk, _ = seed_pair(seed.to_bytes(32,'little'))
        _, _, ny, nx = supports(dk)
        for i, length in enumerate((ny,nx,ny+nx)):
            maxima[i] = max(maxima[i], length//3)
    return dict(kat_pke_and_keygen_trace_matches=100, rtl_log_sha256=sha256(log.read_bytes()).hexdigest(),
                enumerated_domain='upper 240 bits zero; all low 16 bits', seeds=1<<16,
                max_attempts=dict(zip(('Y','X','Y_plus_X'),maxima)),
                scope='maxima on this finite subset only; no universal RTL cycle bound')


def symbolic(timeout):
    import z3
    # Only definitions from the pinned in-repository model are used. The
    # service budget is supplied here for the present architecture.
    with tempfile.TemporaryDirectory() as tmp:
        for name in ['check_hqc51_support1_prefix','prove_hqc51_support1_y']:
            ref = f'{REV}:project_v1/scripts/{name}.py'
            (Path(tmp)/(name+'.py')).write_bytes(subprocess.check_output(['git','show',ref],cwd=ROOT))
        sys.path.insert(0,tmp)
        try:
            import prove_hqc51_support1_y as model
        finally:
            sys.path.pop(0)
    model.Y_BUDGET = model.X_BUDGET = LIMIT
    # Independent bit/byte-order check of all 24 Keccak rounds before solving.
    example = bytes(range(32))
    constants = [z3.BitVecVal(int.from_bytes(example[i:i+8],'little'),64) for i in range(0,32,8)]
    dk = model.derive_seed_lanes(constants, z3.simplify)
    expected = shake_256(seed_pair(example)[1]).digest(6*LIMIT)
    assert bytes(z3.simplify(b).as_long() for b in model.shake_prefix(dk,len(expected),z3.simplify)) == expected
    solver = z3.Solver()
    solver.set(timeout=timeout)
    def bind(value):
        name = z3.FreshConst(value.sort(),'wire')
        solver.add(name == value)
        return name
    seed = [z3.BitVec(f'master{i}',64) for i in range(4)]
    prefix = model.shake_prefix(model.derive_seed_lanes(seed,bind),6*LIMIT,bind)
    solver.add(model.joint_miss(prefix,model.barrett_remainder,bind))
    start = monotonic()
    status = solver.check()
    return dict(domain='all 256-bit master seeds', model_commit=REV, attempts_per_support=LIMIT,
                X_start='immediately after 67th accepted Y', prefix_bytes=6*LIMIT,
                reference_byte_match=len(expected), assertions=len(solver.assertions()),
                solver=z3.get_version_string(), timeout_ms=timeout, check_seconds=round(monotonic()-start,3),
                negated_property=str(status), unknown_reason=solver.reason_unknown() if status==z3.unknown else None,
                universal_prefix_proved=status==z3.unsat,
                scope='candidate budget only; requires separate RTL service bound')


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('mode', choices=['concrete','symbolic'])
    cli.add_argument('--design', type=Path, help='Complete trial with matching 100-case KeyGen log')
    cli.add_argument('--timeout-ms', type=int, default=60000)
    args = cli.parse_args()
    if args.mode=='concrete' and not args.design:
        cli.error('concrete mode requires --design')
    result = symbolic(args.timeout_ms) if args.mode=='symbolic' else concrete(args.design)
    print(json.dumps(result,indent=2))
