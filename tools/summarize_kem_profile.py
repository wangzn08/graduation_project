"""Aggregate simulation-only independent engine and sequencer-state counters."""
import argparse
import collections
import csv
import json
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('directory', type=Path)
args = parser.parse_args()
totals = collections.defaultdict(list)
jobs = 0
summary_lines = (args.directory / 'multikem_summary.txt').read_text(encoding='ascii').splitlines()
assert 'STATUS=PASS' in summary_lines
cases = int(next(line.split('=')[1] for line in summary_lines if line.startswith('CASES=')))
paths = [args.directory / f'profile_case_{i:02d}.csv' for i in range(cases)]
for path in paths:
    records = list(csv.DictReader(path.open(encoding='ascii')))
    assert records, f'empty profile: {path}'
    for row in records:
        key = (int(row['job']), int(row['mode']), row['kind'], row['id'])
        totals[key].append(int(row['cycles']))
        if row['kind'] == 'total':
            jobs += 1
    for job in range(4):
        rows = [row for row in records if int(row['job']) == job]
        core = next(int(r['cycles']) for r in rows if r['kind'] == 'total')
        assert sum(int(r['cycles']) for r in rows if r['kind'] == 'state') == core
summary = {'profile_files': len(paths),
           'operations': jobs, 'definition': 'start_accept to pre-NBA done; excludes preload/output drain',
           'counters': [{'job': k[0], 'mode': k[1], 'kind': k[2], 'id': k[3],
                         'min': min(v), 'max': max(v), 'mean': sum(v) / len(v)}
                        for k, v in sorted(totals.items())]}
assert jobs > 0
output = args.directory / 'profile_summary.json'
output.write_text(json.dumps(summary, indent=2) + '\n', encoding='ascii')
for row in summary['counters']:
    if row['kind'] in ('total', 'engine'):
        print(row)
print(f'PASS: {jobs} operations; state counts partition core interval; {output}')
