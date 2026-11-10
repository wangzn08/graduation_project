"""Audit the SDP/TDP KEM comparison without suppressing failed targets."""
import argparse
import json
from pathlib import Path

from check_compact_datapath_gate import manifest
from check_sampler_bitmap_gate import profiles, table, values


def main():
    parser = argparse.ArgumentParser()
    for name in ('reference', 'candidate', 'reference-profile', 'candidate-profile', 'output'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    configs = [values(path / 'configuration.txt') for path in
               (args.reference, args.candidate)]
    for config in configs:
        config.pop('PERIOD_NS')  # The comparison uses the actual routed clocks.
    assert configs[1].pop('SDP_VECTORS') == '1' and configs[0] == configs[1]
    assert configs[1]['DSP_COUNT'] == configs[1]['LATCH_COUNT'] == '0'
    base, trial = (manifest(path) for path in (args.reference, args.candidate))
    assert base == manifest(args.reference_profile)
    assert trial == manifest(args.candidate_profile)
    changed = sorted(k for k in base.keys() & trial.keys() if base[k] != trial[k])
    assert changed == ['mem/hqc_kem_mem128.sv', 'top/hqc_kem_seq_fast.sv']
    assert trial.keys() - base.keys() <= {'mem/hqc_sdp_clock.sv'}
    assert not base.keys() - trial.keys()

    before, after = (profiles(path) for path in
                     (args.reference_profile, args.candidate_profile))
    summaries = [values(path / 'multikem_summary.txt') for path in
                 (args.reference_profile, args.candidate_profile)]
    for row in summaries:
        assert row['CASES'] == row['FO_REJECT_CASES'] == '100'
    assert summaries[1]['SDP_VECTORS'] == '1'
    for i in range(100):
        key = f'case_{i:02d}'
        assert summaries[0][key] == summaries[1][key]
    transfers = {key for key in before if key[2] == 'transfer'}
    assert transfers == {key for key in after if key[2] == 'transfer'}
    assert all(before[key] == after[key] for key in transfers)

    cycles = {}
    for job, name in enumerate(('keygen', 'encaps', 'decaps', 'reject')):
        keys = [(case, job, 'total', 'core') for case in range(100)]
        deltas = [after[key] - before[key] for key in keys]
        cycles[name] = dict(before_max=max(before[key] for key in keys),
                            after_max=max(after[key] for key in keys),
                            delta_min=min(deltas), delta_max=max(deltas))

    route = args.candidate / 'route_125mhz'
    timing = values(route / 'route_gate.txt')
    assert float(timing['PERIOD_NS']) == 8
    ref_route = args.reference / 'route_125mhz'
    ref_timing = values(ref_route / 'route_gate.txt')
    assert float(ref_timing['PERIOD_NS']) == 8
    ref_top = table(ref_route / 'hierarchy_route.rpt')['hqc_kem_top']
    top = table(route / 'hierarchy_route.rpt')['hqc_kem_top']
    status = (route / 'route_status.rpt').read_text(encoding='ascii').splitlines()
    errors = next(line for line in status if '# of nets with routing errors' in line)
    assert int(errors.split(':')[-2].strip()) == 0
    clock_report = (route / 'timing_route.rpt').read_text(encoding='ascii')
    assert 'fast_raw' in clock_report, 'generated clock missing from timing report'
    lines = clock_report.splitlines()
    timing_header = next(i for i, line in enumerate(lines) if 'WNS(ns)' in line)
    timing_summary = lines[timing_header + 2].split()
    bram = top['ramb36'] + top['ramb18'] / 2
    result = {
        'scope': '125 MHz whole KEM OOC; excludes host transfer and board timing',
        'paired_cases': 100, 'unchanged_transfer_counts': True, 'changed_rtl': changed,
        'cycles': cycles, 'post_route': top, 'bram_tiles': bram,
        'setup_ns': float(timing['WNS_NS']), 'hold_ns': float(timing['WHS_NS']),
        'total_setup_slack_ns': float(timing_summary[1]),
        'total_hold_slack_ns': float(timing_summary[5]),
        'tdp_125mhz': dict(post_route=ref_top, setup_ns=float(ref_timing['WNS_NS']),
                          hold_ns=float(ref_timing['WHS_NS'])),
        'targets': dict(lut=top['lut'] <= 24000, bram=bram <= 28, dsp=top['dsp'] == 0,
                        timing=timing['TIMING_GATE'] == 'PASS',
                        cycles=all(row['after_max'] <= limit for row, limit in
                                   zip(cycles.values(), (2800, 5000, 8800, 8800)))),
    }
    args.output.write_text(json.dumps(result, indent=2) + '\n', encoding='ascii')
    print(json.dumps(result, indent=2))


if __name__ == '__main__':
    main()
