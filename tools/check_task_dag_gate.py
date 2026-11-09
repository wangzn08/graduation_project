"""Paired functional/work/physical checks for the task-DAG campaign."""
import argparse
import json
from pathlib import Path

from check_sampler_bitmap_gate import profiles, table, values
from check_compact_datapath_gate import manifest, routed


def main():
    parser = argparse.ArgumentParser()
    for name in ('reference', 'candidate', 'reference-profile', 'candidate-profile', 'output'):
        parser.add_argument('--' + name, type=Path, required=True)
    parser.add_argument('--route', action='store_true')
    parser.add_argument('--short-window', action='store_true')
    parser.add_argument('--same-cycles', action='store_true')
    parser.add_argument('--folded-rs', action='store_true')
    parser.add_argument('--bram-rs', action='store_true')
    parser.add_argument('--folded-rm', action='store_true')
    parser.add_argument('--folded-fht', action='store_true')
    parser.add_argument('--preserve-hierarchy', action='store_true')
    parser.add_argument('--area-directive', action='store_true')
    parser.add_argument('--wrap-decode', action='store_true')
    args = parser.parse_args()
    codec_delta = {name: delta for name, delta in (
        ('folded_rs', 1456), ('bram_rs', -246), ('folded_rm', 184), ('folded_fht', 276)
    ) if getattr(args, name)}
    assert sum((args.short_window, args.same_cycles, len(codec_delta))) <= 1
    delta = next(iter(codec_delta.values()), 0)
    before = profiles(args.reference_profile)
    after = profiles(args.candidate_profile)
    assert {k[0] for k in before} == {k[0] for k in after}
    for key, old in before.items():
        if key[2] == 'total':
            if codec_delta:
                assert after[key] - old == (delta if key[1] in (2, 3) else 0)
                assert after[key] <= (4000, 7000, 11500, 11500)[key[1]]
            else:
                assert after[key] <= old, ('cycle regression', key, old, after[key])
            if args.same_cycles:
                assert after[key] == old, ('cycle changed in storage-only stage', key)
        elif key[2] == 'transfer' and key[3] == 'seq_read':
            aux_key = (*key[:3], 'codec_aux_read')
            old_aux = before.get(aux_key, 0)
            new_aux = after.get(aux_key, 0)
            assert new_aux in (old_aux, 138 if key[1] in (2, 3) else 0)
            assert after[key] + new_aux == old + old_aux, ('read migration mismatch', key)
        elif args.short_window and key[2:] == ('engine', 'multiplier'):
            assert old - after[key] == (36, 80, 116, 116)[key[1]], ('unexpected group saving', key)
        elif codec_delta and key[2:] == ('engine', 'codec'):
            assert after[key] - old == (delta if key[1] in (2, 3) else 0)
        elif key[2] == 'transfer' or (key[2] == 'engine' and key[3] in ('codec', 'multiplier')):
            assert after[key] == old, ('algorithm work changed', key, old, after[key])
    cycles = {str(job): {
        'before_max': max(v for k, v in before.items() if k[1] == job and k[2] == 'total'),
        'after_max': max(v for k, v in after.items() if k[1] == job and k[2] == 'total'),
        'paired_savings_min': min(v-after[k] for k, v in before.items() if k[1] == job and k[2] == 'total'),
        'paired_savings_max': max(v-after[k] for k, v in before.items() if k[1] == job and k[2] == 'total')}
        for job in range(4)}
    if not args.same_cycles and delta <= 0:
        assert any(row['paired_savings_min'] > 0 for row in cycles.values())
    base_manifest, candidate_manifest = manifest(args.reference), manifest(args.candidate)
    if (args.candidate_profile / 'rtl_sha256.txt').exists():
        assert manifest(args.candidate_profile) == candidate_manifest, 'simulation/synthesis source mismatch'
    assert not (base_manifest.keys() - candidate_manifest.keys()), 'RTL removed unexpectedly'
    added = sorted(candidate_manifest.keys() - base_manifest.keys())
    assert added == (['codec/hqc_rs_bram.sv', 'mem/hqc_rs_coeff_rf.sv'] if args.bram_rs else [])
    changed = sorted([k for k in base_manifest if base_manifest[k] != candidate_manifest[k]] + added)
    if args.wrap_decode:
        assert args.same_cycles and changed == ['core/hqc_sparse_mul_b128_l8.sv']
    config0 = values(args.reference / 'configuration.txt')
    config1 = values(args.candidate / 'configuration.txt')
    hierarchy0 = config0.pop('FLATTEN_HIERARCHY', 'rebuilt')
    hierarchy1 = config1.pop('FLATTEN_HIERARCHY', 'rebuilt')
    if args.preserve_hierarchy:
        assert hierarchy0 == 'rebuilt' and hierarchy1 == 'none'
        assert base_manifest == candidate_manifest, 'Hierarchy-only trial changed RTL'
    else:
        assert hierarchy0 == hierarchy1
    directive0 = config0.pop('SYNTH_DIRECTIVE', 'default')
    directive1 = config1.pop('SYNTH_DIRECTIVE', 'default')
    if args.area_directive:
        assert args.same_cycles and not args.preserve_hierarchy
        assert (directive0, directive1) == ('default', 'AreaOptimized_high')
        assert base_manifest == manifest(args.reference_profile)
        assert candidate_manifest == manifest(args.candidate_profile)
        if not args.wrap_decode:
            assert base_manifest == candidate_manifest and before == after
    else:
        assert directive0 == directive1
    assert config0 == config1, ('configuration mismatch', config0, config1)
    assert config1['DSP_COUNT'] == config1['LATCH_COUNT'] == '0'
    log = (args.candidate / 'synthesis.log').read_text(encoding='utf-8', errors='replace')
    assert 'CRITICAL WARNING:' not in log and '\nERROR:' not in log
    area = table(args.candidate / 'hierarchy.rpt')
    area_improved = area['hqc_kem_top']['lut'] < table(args.reference / 'hierarchy.rpt')['hqc_kem_top']['lut']
    assert area['u_mem']['ramb36'] == 32
    assert area['hqc_kem_top']['dsp'] == 0
    if args.bram_rs:
        assert area['u_rs']['ramb36'] == 4 and area['u_rs']['lutram'] == 0
        assert area['u_rs']['ff'] < 2000 and area['u_rs']['lut'] < 3500
        hierarchy_text = (args.candidate / 'hierarchy.rpt').read_text(encoding='ascii')
        assert 'hqc_rs_bram' in hierarchy_text and 'hqc_rs_fast' not in hierarchy_text
    result = {'stage_functional_work_mapping_gate': 'PASS', 'changed_rtl': changed,
              'cases': len({k[0] for k in after}), 'cycles': cycles,
              'post_synth': area['hqc_kem_top'], 'campaign_target_met': False,
              'physical_status': 'NOT_CHECKED',
              'post_synth_area_improved': area_improved}
    if args.area_directive:
        result['synth_directive'] = {'before': directive0, 'after': directive1,
                                     'mapping_only': not args.wrap_decode}
    if args.route:
        physical = routed(args.candidate)
        top = physical['top']
        assert top['ramb36'] + top['ramb18']/2 <= 57
        result['post_route'] = physical
        area_improved = top['lut'] < routed(args.reference)['top']['lut']
        result['physical_status'] = '100_MHZ_OOC_PASS_NOT_BOARD_SIGNOFF'
        result['campaign_target_met'] = top['lut'] <= 28000 and all(
            cycles[str(job)]['after_max'] <= limit
            for job, limit in enumerate((4000, 7000, 11500, 11500)))
    result['storage_only_area_gate'] = ('PASS' if area_improved else 'FAIL') if args.same_cycles else 'NOT_APPLICABLE'
    result['folded_rs_area_gate'] = ('PASS' if area_improved else 'FAIL') if args.folded_rs else 'NOT_APPLICABLE'
    result['bram_rs_area_gate'] = ('PASS' if area_improved else 'FAIL') if args.bram_rs else 'NOT_APPLICABLE'
    result['folded_rm_area_gate'] = ('PASS' if area_improved else 'FAIL') if args.folded_rm else 'NOT_APPLICABLE'
    result['folded_fht_area_gate'] = ('PASS' if area_improved else 'FAIL') if args.folded_fht else 'NOT_APPLICABLE'
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2) + '\n', encoding='ascii')
    print(json.dumps(result, indent=2))
    if (args.same_cycles or codec_delta) and not area_improved:
        raise SystemExit('Area acceptance failed; result archived, do not promote')


if __name__ == '__main__':
    main()
