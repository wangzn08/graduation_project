"""Read TC eSlice and post-route timing from one complete HQC implementation."""
import argparse
from datetime import datetime
import hashlib
import json
import math
from pathlib import Path
import re

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('design', type=Path, help='Directory containing rtl/, constraints/ and build/')
args = parser.parse_args()
design = args.design.resolve()
build = design / 'build'

def read(name):
    return (build / name).read_text(encoding='utf8', errors='strict')

route = read('ooc_route.rpt')
def nets(label):
    return int(re.search(r'# of ' + label + r'\.+\s*:\s*(\d+)', route)[1])

if nets('routable nets') != nets('fully routed nets') or nets('nets with routing errors'):
    raise SystemExit('Routing is incomplete')
row = next(line for line in read('ooc_area_hier.rpt').splitlines()
           if re.match(r'\|\s*hqc_kem_top\s*\|\s*\(top\)', line))
lut, _, _, _, ff, bram36, bram18, dsp = map(int, row.strip('|').split('|')[2:])
bram = bram36 + bram18 / 2
area = max(math.ceil((lut + 848 * bram + 538 * dsp) / 4),
           math.ceil((ff + 548 * bram + 232 * dsp) / 8))
source_list = (design / 'rtl/sources.f').read_text().splitlines()
inputs = ['rtl/sources.f', *map(str.strip, source_list), 'constraints/hqc_kem_top.xdc']
inputs += [p.relative_to(design).as_posix() for p in sorted((design / 'rtl/data').glob('*.mem'))]
digests = {name: hashlib.sha256((design/name).read_bytes()).hexdigest() for name in inputs}
sequencer = (design/'rtl/kem/hqc_kem_seq_fast.v').read_text(encoding='utf8')
deadlines = {op:int(re.search(rf'\b{op}_RELEASE_CLOCKS\s*=\s*(\d+)', sequencer)[1])
             for op in ['KG','ENC','DEC']}
kat = {}
for op, tag in [('keygen','KG'), ('encaps','ENC'), ('decaps','DEC')]:
    log = build / f'tb_hqc51_{op}_{op}.log'
    if not log.exists():
        continue
    content = log.read_text(errors='replace')
    groups = list(re.finditer(rf'^# {tag}_DEADLINE_TEST (?:case|reject)=(\d+) commit=(\d+) release=(\d+)', content, re.M))
    passed = f'# HQC51 {op.upper()} PASS: cases=100 ' in content and '# Errors: 0,' in content
    for rejected in ([False,True] if op=='decaps' else [False]):
        entries = [m for m in groups if op!='decaps' or (m[1]=='1')==rejected]
        if not entries:
            continue
        commits = [int(m[2]) for m in entries]
        release = [int(m[3]) for m in entries]
        kat[op+('_reject' if rejected else '')] = dict(
            samples=len(entries), commit_min=min(commits), commit_max=max(commits),
            release_min=min(release), release_max=max(release),
            pass100=passed and len(entries)==100 and min(release)==max(release)==deadlines[tag],
            log=log.name, sha256=hashlib.sha256(log.read_bytes()).hexdigest())
results = []
for name in ['ooc_timing.rpt', *(p.name for p in sorted(build.glob('routed_*ps_timing.rpt')))]:
    timing = read(name)
    clock_table = timing.split('Frequency(MHz)', 1)[1].strip().split('\n\n', 1)[0].splitlines()[1:]
    if len(clock_table) != 1 or clock_table[0].split()[0] != 'clk':
        raise SystemExit(f'{name}: expected only clk')
    for check in ('no_clock', 'unconstrained_internal_endpoints'):
        if not re.search(r'checking ' + check + r' \(0\)', timing):
            raise SystemExit(f'{name}: {check} requires review')
    period = float(clock_table[0].split()[-2])
    fields = timing.split('TPWS Total Endpoints', 1)[1].strip().splitlines()[1].split()
    if len(fields) != 12:
        raise SystemExit(f'{name}: unrecognized timing summary')
    setup, hold, pulse = (float(fields[i]) for i in (0, 4, 8))
    closed = min(setup, hold, pulse) >= 0 and all(int(fields[i]) == 0 for i in (2, 6, 10))
    results.append(dict(report=name, period_ns=period, WNS=setup, WHS=hold, WPWS=pulse,
                        AT_at_configured_cycles=area*sum(deadlines.values())*period/1e6 if closed else None))
passed = [point for point in results if point['AT_at_configured_cycles'] is not None]
best = min(passed, key=lambda point: point['period_ns']) if passed else None
operation_at = {op:area*cycles*best['period_ns']/1e6 for op, cycles in deadlines.items()} if best else None
reports = ['ooc_area_hier.rpt','ooc_route.rpt']
if best:
    reports.append(best['report'])
report_hashes = {name:hashlib.sha256((build/name).read_bytes()).hexdigest() for name in reports}
if (build/'routed.dcp').exists():
    report_hashes['routed.dcp'] = hashlib.sha256((build/'routed.dcp').read_bytes()).hexdigest()
wall = {}
log, journal = design/'route.txt', design/'vivado.jou'
if log.exists() and journal.exists():
    synthesis = re.search(r'^synth_design:.*?elapsed = (\d+:\d+:\d+)', log.read_text(errors='replace'), re.M)
    if synthesis:
        wall['synth_design_hms'] = synthesis[1]
    started = re.search(r'^# Start of session at: (.+)$', journal.read_text(errors='replace'), re.M)
    finished = re.search(r'^\| Date\s+: (.+)$', read('ooc_area_hier.rpt'), re.M)
    if started and finished:
        fmt = '%a %b %d %H:%M:%S %Y'
        wall['launch_to_routed_area_seconds'] = int((datetime.strptime(finished[1].strip(),fmt)
                                                    - datetime.strptime(started[1].strip(),fmt)).total_seconds())
print(json.dumps(dict(LUT=lut, FF=ff, BRAM36=bram36, BRAM18=bram18, DSP=dsp,
                      eSlice=int(area), release_cycles=deadlines, kat=kat, timing=results,
                      best_verified_OOC=best, AT_by_operation_eSlice_ms=operation_at,
                      wall_time=wall, report_sha256=report_hashes, sources=digests), indent=2))
