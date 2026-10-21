"""Paired whole-KEM gate for exact bitmap membership, including physical results."""
import argparse
import csv
import json
from pathlib import Path


def table(path):
    rows = {}
    for line in path.read_text(encoding='ascii').splitlines():
        cells = [s.strip() for s in line.split('|')]
        if len(cells) == 12 and cells[3].isdigit():
            rows[cells[1]] = dict(zip(
                ('lut', 'logic_lut', 'lutram', 'srl', 'ff', 'ramb36', 'ramb18', 'dsp'),
                map(int, cells[3:11])))
    return rows


def values(path):
    return dict(line.split('=', 1) for line in path.read_text(encoding='ascii').splitlines()
                if '=' in line)


def profiles(path):
    summary = values(path / 'multikem_summary.txt')
    assert summary['STATUS'] == 'PASS' and int(summary['CASES']) >= 100
    rows = {}
    for case in range(int(summary['CASES'])):
        with (path / f'profile_case_{case:02d}.csv').open(encoding='ascii') as handle:
            for row in csv.DictReader(handle):
                rows[(case, int(row['job']), row['kind'], row['id'])] = int(row['cycles'])
    return rows


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--reference', type=Path, required=True)
    parser.add_argument('--candidate', type=Path, required=True)
    parser.add_argument('--reference-profile', type=Path, required=True)
    parser.add_argument('--candidate-profile', type=Path, required=True)
    parser.add_argument('--route-tag', default='')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    assert (args.reference / 'rtl_sha256.txt').read_bytes() == (args.candidate / 'rtl_sha256.txt').read_bytes()
    config0 = values(args.reference / 'configuration.txt')
    config1 = values(args.candidate / 'configuration.txt')
    assert config0.pop('SAMPLER_BITMAP') == '0' and config1.pop('SAMPLER_BITMAP') == '1'
    assert config0 == config1 and config1['HASH_MUL_OVERLAP'] == '0'
    assert config1['DSP_COUNT'] == config1['LATCH_COUNT'] == '0'
    before, after = profiles(args.reference_profile), profiles(args.candidate_profile)
    assert before.keys() == after.keys()
    for key, old in before.items():
        if key[2] == 'total':
            assert after[key] < old, ('cycle regression', key, old, after[key])
        elif key[2] == 'transfer' or (key[2] == 'engine' and key[3] in ('codec', 'multiplier')):
            assert after[key] == old, ('data/algorithm work changed', key, old, after[key])
    area0 = table(args.reference / 'hierarchy.rpt')
    area1 = table(args.candidate / 'hierarchy.rpt')
    top0, top1 = area0['hqc_kem_top'], area1['hqc_kem_top']
    assert top1['lut'] < top0['lut'] and top1['dsp'] == 0
    assert (area0['u_sampler']['ramb36'], area0['u_sampler']['ramb18']) == (0, 14)
    assert (area1['u_sampler']['ramb36'], area1['u_sampler']['ramb18']) == (1, 4)
    assert top1['ramb36'] + top1['ramb18']/2 == top0['ramb36'] + top0['ramb18']/2 - 4
    result = {
        'gate': 'PASS', 'scope': 'bitmap membership only; no clear/scatter fusion yet',
        'identical_rtl_manifests': True, 'paired_seed_cases': len({k[0] for k in before}),
        'post_synth': {'before': top0, 'after': top1,
                       'sampler_before': area0['u_sampler'], 'sampler_after': area1['u_sampler']},
        'cycles': {str(job): {
            'before_max': max(v for k, v in before.items() if k[1] == job and k[2] == 'total'),
            'after_max': max(v for k, v in after.items() if k[1] == job and k[2] == 'total'),
            'paired_savings_min': min(v-after[k] for k, v in before.items() if k[1] == job and k[2] == 'total'),
            'paired_savings_max': max(v-after[k] for k, v in before.items() if k[1] == job and k[2] == 'total')}
            for job in range(4)},
        'transfers_and_multiplier_codec_work_unchanged': True,
        'target_20000_lut_met': top1['lut'] < 20000,
    }
    if args.route_tag:
        route = {}
        for label, base in [('before', args.reference), ('after', args.candidate)]:
            directory = base / f'route_{args.route_tag}'
            gate = values(directory / 'route_gate.txt')
            assert gate['TIMING_GATE'] == 'PASS' and gate['DSP_COUNT'] == '0'
            timing = (directory / 'timing_route.rpt').read_text(encoding='ascii').splitlines()
            header = next(i for i, line in enumerate(timing) if 'WNS(ns)' in line)
            columns = timing[header+2].split()
            assert float(columns[1]) == float(columns[5]) == 0
            status = (directory / 'route_status.rpt').read_text(encoding='ascii').splitlines()
            errors = next(line for line in status if '# of nets with routing errors' in line)
            assert int(errors.split(':')[-2].strip()) == 0
            route[label] = {'area': table(directory / 'hierarchy_route.rpt')['hqc_kem_top'],
                            'period_ns': float(gate['PERIOD_NS']),
                            'wns_ns': float(gate['WNS_NS']), 'whs_ns': float(gate['WHS_NS'])}
        assert route['after']['period_ns'] == route['before']['period_ns']
        assert route['after']['area']['lut'] < route['before']['area']['lut']
        result['post_route'] = route
        result['timing_scope'] = 'OOC internal timing, not board IO signoff'
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2) + '\n', encoding='ascii')
    print(json.dumps(result, indent=2))


if __name__ == '__main__':
    main()
