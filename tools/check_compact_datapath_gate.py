"""Compare the audited baseline with fixed-bank/rotating-window datapaths."""
import argparse
import json
from pathlib import Path

from check_sampler_bitmap_gate import profiles, table, values


def manifest(path):
    result = {}
    for line in (path / 'rtl_sha256.txt').read_text(encoding='ascii').splitlines():
        digest, name = line.split(' ', 1)
        result[name.replace('\\', '/').split('/src/rtl/')[1]] = digest
    return result


def routed(path):
    directory = path / 'route_100mhz'
    config = values(directory / 'route_gate.txt')
    assert config['TIMING_GATE'] == 'PASS' and config['DSP_COUNT'] == '0'
    assert float(config['PERIOD_NS']) == 10
    lines = (directory / 'timing_route.rpt').read_text(encoding='ascii').splitlines()
    header = next(i for i, line in enumerate(lines) if 'WNS(ns)' in line)
    timing = lines[header + 2].split()
    assert float(timing[1]) == float(timing[5]) == 0
    status = (directory / 'route_status.rpt').read_text(encoding='ascii').splitlines()
    errors = next(line for line in status if '# of nets with routing errors' in line)
    assert int(errors.split(':')[-2].strip()) == 0
    return {'top': table(directory / 'hierarchy_route.rpt')['hqc_kem_top'],
            'wns_ns': float(config['WNS_NS']), 'whs_ns': float(config['WHS_NS'])}


def main():
    parser = argparse.ArgumentParser()
    for name in ('baseline', 'fast', 'area', 'baseline-profile', 'fast-profile', 'area-profile', 'output'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    assert manifest(args.fast) == manifest(args.area), 'candidate source mismatch'
    original, candidate = manifest(args.baseline), manifest(args.fast)
    assert original.keys() == candidate.keys()
    changed = sorted(k for k in original if original[k] != candidate[k])
    assert changed == sorted(['mem/hqc_mul_idx_store8.sv', 'codec/hqc_rs_fast.sv',
                              'codec/hqc_rm_fast.sv', 'core/hqc_sparse_mul_b128_l8.sv']), changed
    config = []
    for base, enabled in ((args.baseline, '0'), (args.fast, '0'), (args.area, '1')):
        row = values(base / 'configuration.txt')
        assert row.pop('BRAM_ACCUM', '0') == enabled
        assert row['DSP_COUNT'] == row['LATCH_COUNT'] == row['HASH_MUL_OVERLAP'] == '0'
        config.append(row)
        log = (base / 'synthesis.log').read_text(encoding='utf-8', errors='replace')
        assert 'CRITICAL WARNING:' not in log and '\nERROR:' not in log
    assert config[0] == config[1] == config[2]
    ref = profiles(args.baseline_profile)
    result = {'scope': '100 MHz OOC, not board timing signoff', 'changed_rtl': changed,
              'baseline': {'post_route': routed(args.baseline)}}
    for label in ('fast', 'area'):
        base = getattr(args, label)
        data = profiles(getattr(args, label + '_profile'))
        assert data.keys() == ref.keys()
        for key, old in ref.items():
            if key[2] == 'transfer' or (key[2] == 'engine' and key[3] == 'codec'):
                assert data[key] == old, ('transfer/codec work changed', label, key)
            if key[2] == 'total':
                if label == 'fast':
                    assert data[key] == old, ('fast cycle change', key, old, data[key])
                else:
                    assert data[key] <= old * 1.03, ('area cycle overhead above 3%', key)
        area = table(base / 'hierarchy.rpt')
        idx = area['u_y_idx']
        assert idx['lutram'] > 0 and idx['ff'] < 300 and idx['lut'] < 500
        assert area['u_rs']['lut'] < 6000 and area['u_rm']['ff'] < 2000
        assert area['hqc_kem_top']['dsp'] == 0
        if label == 'area':
            assert area['u_mul']['lutram'] == 0 and area['u_mul']['ramb36'] == 16
        assert area['u_mem']['ramb36'] == 32
        physical = routed(base)
        physical['lut_below_baseline'] = physical['top']['lut'] < result['baseline']['post_route']['top']['lut']
        result[label] = {
            'cases': len({k[0] for k in data}), 'post_synth': area['hqc_kem_top'],
            'post_route': physical, 'index_store': idx,
            'rs': area['u_rs'], 'rm': area['u_rm'], 'multiplier': area['u_mul'],
            'cycles': {str(job): {
                'baseline_max': max(v for k, v in ref.items() if k[1] == job and k[2] == 'total'),
                'candidate_max': max(v for k, v in data.items() if k[1] == job and k[2] == 'total'),
                'delta_min': min(data[k] - v for k, v in ref.items() if k[1] == job and k[2] == 'total'),
                'delta_max': max(data[k] - v for k, v in ref.items() if k[1] == job and k[2] == 'total')}
                for job in range(4)}}
    result['functional_timing_mapping_gate'] = 'PASS'
    result['fast_area_gate'] = 'PASS' if result['fast']['post_route']['lut_below_baseline'] else 'FAIL'
    result['bram_tradeoff_area_gate'] = 'PASS' if result['area']['post_route']['lut_below_baseline'] else 'FAIL'
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2) + '\n', encoding='ascii')
    print(json.dumps(result, indent=2))
    if result['fast_area_gate'] != 'PASS' or result['bram_tradeoff_area_gate'] != 'PASS':
        raise SystemExit('Area acceptance failed; see JSON, do not promote the failing variant')


if __name__ == '__main__':
    main()
