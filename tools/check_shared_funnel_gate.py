"""Whole-design gate: paired functional profiles and total (not logic-only) LUT."""
import argparse
import csv
import json
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('--reference', type=Path, required=True)
parser.add_argument('--candidate', type=Path, required=True)
parser.add_argument('--reference-profile', type=Path, required=True)
parser.add_argument('--candidate-profile', type=Path, required=True)
parser.add_argument('--output', type=Path, required=True)
args = parser.parse_args()


def area(path):
    rows = {}
    for line in path.read_text(encoding='ascii').splitlines():
        cells = [cell.strip() for cell in line.split('|')]
        if len(cells) == 12 and cells[3].isdigit():
            rows[cells[1]] = dict(zip(
                ['lut', 'logic_lut', 'lutram', 'srl', 'ff', 'ramb36', 'ramb18', 'dsp'],
                map(int, cells[3:11])))
    assert 'hqc_kem_top' in rows and 'u_mul' in rows
    return rows


def profile(path):
    lines = (path / 'multikem_summary.txt').read_text(encoding='ascii').splitlines()
    assert 'STATUS=PASS' in lines
    cases = int(next(line.split('=')[1] for line in lines if line.startswith('CASES=')))
    rows = {}
    for i in range(cases):
        with (path / f'profile_case_{i:02d}.csv').open(encoding='ascii') as file:
            for r in csv.DictReader(file):
                rows[(i, int(r['job']), r['kind'], r['id'])] = int(r['cycles'])
    assert len([key for key in rows if key[2] == 'total']) == cases * 4
    return cases, rows


reference = area(args.reference / 'hierarchy.rpt')
candidate = area(args.candidate / 'hierarchy.rpt')
assert (args.reference / 'rtl_sha256.txt').read_text(encoding='ascii') == \
       (args.candidate / 'rtl_sha256.txt').read_text(encoding='ascii'), 'RTL source manifests differ'
cases0, cycles0 = profile(args.reference_profile)
cases1, cycles1 = profile(args.candidate_profile)
assert cases0 == cases1 and cycles0 == cycles1, 'paired cycle/engine/state counters changed'
modules = {}
for group, instance in {'multiplier': 'u_mul', 'codec': 'u_codec', 'sponge': 'u_sponge',
                        'sampler': 'u_sampler', 'memory': 'u_mem', 'sequencer_own': '(u_seq)'}.items():
    modules[group] = {'before': reference[instance], 'after': candidate[instance],
                      'lut_delta': candidate[instance]['lut'] - reference[instance]['lut']}
before, after = reference['hqc_kem_top'], candidate['hqc_kem_top']
assert after['lut'] < before['lut'], 'whole LUT did not decrease'
assert after['dsp'] == 0, 'DSP gate failed'
assert (after['ramb36'], after['ramb18']) == (before['ramb36'], before['ramb18'])
result = {'gate': 'PASS', 'scope': 'paired post-synth OOC area; no routed frequency claim',
          'identical_rtl_source_manifests': True,
          'paired_cases': cases1, 'core_cycle_and_profile_counters_identical': True,
          'before': before, 'after': after, 'lut_delta': after['lut'] - before['lut'],
          'modules': modules, 'final_20000_lut_target_met': after['lut'] < 20000,
          'cycle_maxima': {str(job): max(v for k, v in cycles1.items()
                                       if k[1] == job and k[2] == 'total')
                           for job in range(4)}}
args.output.parent.mkdir(parents=True, exist_ok=True)
args.output.write_text(json.dumps(result, indent=2) + '\n', encoding='ascii')
print(json.dumps(result, indent=2))
