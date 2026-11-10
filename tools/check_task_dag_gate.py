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
    parser.add_argument('--resident-product', action='store_true')
    parser.add_argument('--direct-residual', action='store_true')
    parser.add_argument('--pack-results', action='store_true')
    args = parser.parse_args()
    codec_delta = {name: delta for name, delta in (
        ('folded_rs', 1456), ('bram_rs', -246), ('folded_rm', 184), ('folded_fht', 276)
    ) if getattr(args, name)}
    assert sum((args.short_window, args.same_cycles, args.direct_residual,
                args.pack_results, len(codec_delta))) <= 1
    delta = next(iter(codec_delta.values()), 0)
    before = profiles(args.reference_profile)
    after = profiles(args.candidate_profile)
    assert {k[0] for k in before} == {k[0] for k in after}
    if args.pack_results:
        assert before == after, 'output packing changed internal work or cycle trace'
    for key, old in before.items():
        if key[2] == 'total':
            if codec_delta:
                assert after[key] - old == (delta if key[1] in (2, 3) else 0)
                assert after[key] <= (4000, 7000, 11500, 11500)[key[1]]
            else:
                assert after[key] <= old, ('cycle regression', key, old, after[key])
            if args.same_cycles:
                assert after[key] == old, ('cycle changed in storage-only stage', key)
            if args.direct_residual:
                assert old - after[key] == (140 if key[1] in (2, 3) else 0)
        elif args.direct_residual and key[2:] == ('transfer', 'seq_write'):
            assert old - after[key] == (138 if key[1] in (2, 3) else 0)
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
    if not (args.same_cycles or args.pack_results) and delta <= 0:
        assert any(row['paired_savings_min'] > 0 for row in cycles.values())
    base_manifest, candidate_manifest = manifest(args.reference), manifest(args.candidate)
    if (args.candidate_profile / 'rtl_sha256.txt').exists():
        assert manifest(args.candidate_profile) == candidate_manifest, 'simulation/synthesis source mismatch'
    assert not (base_manifest.keys() - candidate_manifest.keys()), 'RTL removed unexpectedly'
    added = sorted(candidate_manifest.keys() - base_manifest.keys())
    inactive_sdp = ['mem/hqc_l8_sdp_operand.sv', 'mem/hqc_vec128_sdp_phase.sv']
    if args.resident_product:
        assert args.same_cycles and set(added) <= set(inactive_sdp)
        assert base_manifest == manifest(args.reference_profile)
        assert candidate_manifest == manifest(args.candidate_profile)
        for directory, expected in ((args.reference_profile, False), (args.candidate_profile, True)):
            compile_log = (directory / 'multikem_compile.log').read_text(
                encoding='utf-8', errors='replace')
            assert ('+define+HQC_RESIDENT_PRODUCT' in compile_log) == expected
    elif args.direct_residual or args.pack_results:
        allowed_added = {'mem/hqc_vec128_sdp_bridge.sv'} if args.pack_results else set()
        assert set(added) <= allowed_added
        assert base_manifest == manifest(args.reference_profile)
        assert candidate_manifest == manifest(args.candidate_profile)
        sim0, sim1 = (values(p / 'multikem_summary.txt') for p in
                      (args.reference_profile, args.candidate_profile))
        assert sim0['CASES'] == sim1['CASES']
        assert sim0['FO_REJECT_CASES'] == sim1['FO_REJECT_CASES'] == sim0['CASES']
        for i in range(int(sim0['CASES'])):
            key = f'case_{i:02d}'
            assert sim0[key] == sim1[key], ('different FO mutation', key)
        define = 'HQC_PACK_RESULTS' if args.pack_results else 'HQC_DIRECT_RESIDUAL'
        for directory, expected in ((args.reference_profile, False), (args.candidate_profile, True)):
            compile_log = (directory / 'multikem_compile.log').read_text(
                encoding='utf-8', errors='replace')
            assert (f'+define+{define}' in compile_log) == expected
            assert '+define+HQC_RESIDENT_PRODUCT' in compile_log
    else:
        assert added == (['codec/hqc_rs_bram.sv', 'mem/hqc_rs_coeff_rf.sv'] if args.bram_rs else [])
    changed = sorted([k for k in base_manifest if base_manifest[k] != candidate_manifest[k]] + added)
    if args.wrap_decode:
        assert args.same_cycles and changed == ['core/hqc_sparse_mul_b128_l8.sv']
    if args.resident_product:
        assert sorted(set(changed) - set(added)) == [
            'core/hqc_sparse_mul_b128_l8.sv', 'top/hqc_kem_seq_fast.sv']
    if args.direct_residual:
        assert changed == ['mem/hqc_kem_mem128.sv', 'top/hqc_kem_seq_fast.sv']
    if args.pack_results:
        assert sorted(set(changed) - set(added)) == [
            'mem/hqc_vec128_bram.sv', 'top/hqc_kem_seq_fast.sv']
    config0 = values(args.reference / 'configuration.txt')
    config1 = values(args.candidate / 'configuration.txt')
    pack0 = config0.pop('PACK_RESULTS', '0')
    pack1 = config1.pop('PACK_RESULTS', '0')
    assert (pack0, pack1) == ('0', '1') if args.pack_results else pack0 == pack1
    direct0 = config0.pop('DIRECT_RESIDUAL', '0')
    direct1 = config1.pop('DIRECT_RESIDUAL', '0')
    if args.direct_residual:
        assert (direct0, direct1) == ('0', '1')
        assert config0['RESIDENT_PRODUCT'] == config1['RESIDENT_PRODUCT'] == '1'
    else:
        assert direct0 == direct1
    resident0 = config0.pop('RESIDENT_PRODUCT', '0')
    resident1 = config1.pop('RESIDENT_PRODUCT', '0')
    if args.resident_product:
        assert (resident0, resident1) == ('0', '1')
    else:
        assert resident0 == resident1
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
    if args.resident_product:
        ref_area = table(args.reference / 'hierarchy.rpt')
        assert ref_area['u_mul_result']['ramb36'] == 2 and 'u_mul_result' not in area
        assert ref_area['u_mul']['ramb36'] == area['u_mul']['ramb36'] == 2
        assert area['hqc_kem_top']['ramb36'] == ref_area['hqc_kem_top']['ramb36'] - 2
        assert area['hqc_kem_top']['ramb18'] == ref_area['hqc_kem_top']['ramb18']
        hierarchy_text = (args.candidate / 'hierarchy.rpt').read_text(encoding='ascii')
        assert 'hqc_l8_sdp_operand' not in hierarchy_text and 'hqc_vec128_sdp_phase' not in hierarchy_text
    if args.direct_residual:
        ref_top = table(args.reference / 'hierarchy.rpt')['hqc_kem_top']
        assert all(area['hqc_kem_top'][k] == ref_top[k] for k in ('ramb36', 'ramb18', 'dsp'))
    if args.pack_results:
        ref_area = table(args.reference / 'hierarchy.rpt')
        assert ref_area['u_s_result']['ramb36'] == ref_area['u_u_result']['ramb36'] == 2
        assert not {'u_s_result', 'u_u_result'} & area.keys()
        packed = next(row for name, row in area.items() if name.endswith('u_host_result'))
        assert (packed['ramb36'], packed['ramb18']) == (2, 0)
        assert area['hqc_kem_top']['ramb36'] == ref_area['hqc_kem_top']['ramb36'] - 2
        assert area['hqc_kem_top']['ramb18'] == ref_area['hqc_kem_top']['ramb18']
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
        physical_ref = routed(args.reference)
        area_improved = top['lut'] < physical_ref['top']['lut']
        if args.resident_product:
            assert top['ramb36'] == area['hqc_kem_top']['ramb36']
            assert top['ramb18'] == area['hqc_kem_top']['ramb18']
        if args.direct_residual:
            assert all(top[k] == physical_ref['top'][k] for k in ('ramb36', 'ramb18', 'dsp'))
            result['post_route_lut_delta'] = top['lut'] - physical_ref['top']['lut']
        if args.pack_results:
            assert top['ramb36'] == physical_ref['top']['ramb36'] - 2
            assert top['ramb18'] == physical_ref['top']['ramb18']
            result['post_route_lut_delta'] = top['lut'] - physical_ref['top']['lut']
        result['physical_status'] = '100_MHZ_OOC_PASS_NOT_BOARD_SIGNOFF'
        result['campaign_target_met'] = top['lut'] <= 28000 and all(
            cycles[str(job)]['after_max'] <= limit
            for job, limit in enumerate((4000, 7000, 11500, 11500)))
    result['storage_only_area_gate'] = ('PASS' if area_improved else 'FAIL') if args.same_cycles else 'NOT_APPLICABLE'
    result['folded_rs_area_gate'] = ('PASS' if area_improved else 'FAIL') if args.folded_rs else 'NOT_APPLICABLE'
    result['bram_rs_area_gate'] = ('PASS' if area_improved else 'FAIL') if args.bram_rs else 'NOT_APPLICABLE'
    result['folded_rm_area_gate'] = ('PASS' if area_improved else 'FAIL') if args.folded_rm else 'NOT_APPLICABLE'
    result['folded_fht_area_gate'] = ('PASS' if area_improved else 'FAIL') if args.folded_fht else 'NOT_APPLICABLE'
    if args.direct_residual:
        result.pop('campaign_target_met')
        result['direct_residual_ablation'] = {
            'cycles_saved_per_decapsulation': 140,
            'writes_removed_per_decapsulation': 138,
            'new_campaign_target_met': False,
        }
    if args.pack_results:
        result.pop('campaign_target_met')
        result['packed_result_ablation'] = {
            'ramb36_saved': 2, 'cycle_trace_unchanged': True,
            'new_campaign_target_met': False,
        }
    if args.resident_product:
        # This paired ablation uses the 100 MHz reference recipe. It cannot
        # certify the new campaign's 125 MHz clock and tighter cycle limits.
        result.pop('campaign_target_met')
        result['resident_product_ablation'] = {
            'ramb36_saved': 2, 'sdp_operand_active': False,
            'new_campaign_target_met': False,
        }
        route125 = args.candidate / 'route_125mhz'
        if (route125 / 'route_gate.txt').exists():
            clock = values(route125 / 'route_gate.txt')
            assert float(clock['PERIOD_NS']) == 8
            lines = (route125 / 'timing_route.rpt').read_text(encoding='ascii').splitlines()
            header = next(i for i, line in enumerate(lines) if 'WNS(ns)' in line)
            timing = lines[header + 2].split()
            assert len(timing) >= 8
            result['post_route_125mhz'] = {
                'timing_gate': clock['TIMING_GATE'],
                'wns_ns': float(timing[0]), 'tns_ns': float(timing[1]),
                'whs_ns': float(timing[4]), 'ths_ns': float(timing[5]),
                'top': table(route125 / 'hierarchy_route.rpt')['hqc_kem_top'],
            }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2) + '\n', encoding='ascii')
    print(json.dumps(result, indent=2))
    if (args.same_cycles or codec_delta) and not area_improved:
        raise SystemExit('Area acceptance failed; result archived, do not promote')


if __name__ == '__main__':
    main()
