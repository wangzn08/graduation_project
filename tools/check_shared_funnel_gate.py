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
parser.add_argument('--route-tag', default='')
parser.add_argument('--vector-pipeline', action='store_true',
                    help='Require exact 274-cycle savings for encaps/decaps and unchanged engines')
parser.add_argument('--hash-mul-overlap', action='store_true',
                    help='Require exact 1463-cycle decaps savings and 1462 new overlap cycles')
parser.add_argument('--max-lut-growth', type=int, default=0,
                    help='Explicit performance-first area allowance; default requires a decrease')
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
assert cases0 == cases1 and cycles0.keys() == cycles1.keys(), 'paired profile coverage differs'
assert not (args.vector_pipeline and args.hash_mul_overlap), 'select a single paired experiment'
if args.hash_mul_overlap:
    for key, old in cycles0.items():
        new = cycles1[key]
        if key[1] < 2:
            assert old == new, ('keygen/encaps changed', key)
        elif key[2] == 'total':
            assert old - new == 1463, ('decaps savings', key, old, new)
        elif key[2] == 'engine':
            expected = 1462 if key[3] == 'overlap' else -1 if key[3] == 'none_busy' else 0
            assert new - old == expected, ('engine work/overlap changed', key, old, new)
        elif key[2] == 'transfer':
            assert old == new, ('data transfers changed', key, old, new)
elif args.vector_pipeline:
    for key, old in cycles0.items():
        if key[2] == 'total':
            assert old - cycles1[key] == (0 if key[1] == 0 else 274), (key, old, cycles1[key])
        elif key[1] == 0 or (key[2] == 'engine' and key[3] != 'none_busy'):
            assert old == cycles1[key], ('unchanged engine/keygen counter', key)
else:
    assert cycles0 == cycles1, 'paired cycle/engine/state counters changed'
modules = {}
for group, instance in {'multiplier': 'u_mul', 'codec': 'u_codec', 'sponge': 'u_sponge',
                        'sampler': 'u_sampler', 'memory': 'u_mem', 'sequencer_own': '(u_seq)'}.items():
    modules[group] = {'before': reference[instance], 'after': candidate[instance],
                      'lut_delta': candidate[instance]['lut'] - reference[instance]['lut']}
before, after = reference['hqc_kem_top'], candidate['hqc_kem_top']
assert args.max_lut_growth >= 0
if args.max_lut_growth:
    assert args.vector_pipeline or args.hash_mul_overlap, 'area tradeoff requires a measured performance experiment'
    assert after['lut'] <= before['lut'] + args.max_lut_growth, 'whole LUT growth exceeds allowance'
else:
    assert after['lut'] < before['lut'], 'whole LUT did not decrease'
assert after['dsp'] == 0, 'DSP gate failed'
assert (after['ramb36'], after['ramb18']) == (before['ramb36'], before['ramb18'])
result = {'gate': 'PASS', 'scope': 'paired post-synth OOC area; no routed frequency claim',
          'identical_rtl_source_manifests': True,
          'paired_cases': cases1, 'core_cycle_and_profile_counters_identical': cycles0 == cycles1,
          'vector_pipeline_cycle_gate': args.vector_pipeline,
          'hash_mul_overlap_cycle_gate': args.hash_mul_overlap,
          'performance_first_lut_growth_allowance': args.max_lut_growth,
          'cycle_savings_per_job': {str(job): sorted(set(
              v - cycles1[k] for k, v in cycles0.items()
              if k[1] == job and k[2] == 'total')) for job in range(4)},
          'before': before, 'after': after, 'lut_delta': after['lut'] - before['lut'],
          'modules': modules, 'final_20000_lut_target_met': after['lut'] < 20000,
          'cycle_maxima': {str(job): max(v for k, v in cycles1.items()
                                       if k[1] == job and k[2] == 'total')
                           for job in range(4)}}
if args.route_tag:
    routed = {}
    for name, directory in [('reference', args.reference), ('candidate', args.candidate)]:
        directory = directory / f'route_{args.route_tag}'
        gate = dict(line.split('=', 1) for line in
                    (directory / 'route_gate.txt').read_text(encoding='ascii').splitlines())
        assert gate['TIMING_GATE'] == 'PASS' and int(gate['DSP_COUNT']) == 0
        assert float(gate['WNS_NS']) >= 0 and float(gate['WHS_NS']) >= 0
        timing = (directory / 'timing_route.rpt').read_text(encoding='ascii').splitlines()
        header = next(i for i, line in enumerate(timing) if 'WNS(ns)' in line)
        values = timing[header + 2].split()
        assert float(values[1]) == 0 and float(values[5]) == 0, 'TNS/THS gate failed'
        status = (directory / 'route_status.rpt').read_text(encoding='ascii').splitlines()
        errors = next(line for line in status if '# of nets with routing errors' in line)
        assert int(errors.split(':')[-2].strip()) == 0
        routed[name] = {'area': area(directory / 'hierarchy_route.rpt')['hqc_kem_top'],
                        'period_ns': float(gate['PERIOD_NS']),
                        'wns_ns': float(gate['WNS_NS']), 'whs_ns': float(gate['WHS_NS']),
                        'tns_ns': float(values[1]), 'ths_ns': float(values[5])}
    assert routed['reference']['period_ns'] == routed['candidate']['period_ns']
    if args.max_lut_growth:
        assert routed['candidate']['area']['lut'] <= routed['reference']['area']['lut'] + args.max_lut_growth
    else:
        assert routed['candidate']['area']['lut'] < routed['reference']['area']['lut']
    result['routed_comparison'] = routed
    result['routed_comparison_scope'] = 'OOC reference-clock internal timing only; not board IO signoff'
args.output.parent.mkdir(parents=True, exist_ok=True)
args.output.write_text(json.dumps(result, indent=2) + '\n', encoding='ascii')
print(json.dumps(result, indent=2))
