"""Reproducible research checks, not RTL equivalence or a timing estimator."""
import argparse
import csv
import hashlib
import itertools
import json
import math
from pathlib import Path
import random
import re


def fix_scan(raw):
    out = list(raw)
    for i in range(len(out) - 2, -1, -1):
        if any(out[j] == out[i] for j in range(i + 1, len(out))):
            out[i] = i
    return out


def fix_bitmap(raw):
    out = list(raw)
    seen = 0
    for i in range(len(out) - 1, -1, -1):
        assert raw[i] >= i
        chosen = i if (seen >> raw[i]) & 1 else raw[i]
        assert not ((seen >> chosen) & 1)
        out[i] = chosen
        seen |= 1 << chosen
    return out


def check_sampler(cases):
    rng = random.Random(0x485143128)
    exhaustive = 0
    for n in range(2, 10):
        for weight in range(1, min(n, 4) + 1):
            for raw in itertools.product(*(range(i, n) for i in range(weight))):
                assert fix_scan(raw) == fix_bitmap(raw)
                exhaustive += 1
    for _ in range(cases):
        raw = [i + ((rng.getrandbits(32) * (17669 - i)) >> 32)
               for i in range(75)]
        assert fix_scan(raw) == fix_bitmap(raw)
    adversarial = [[17668] * 75, list(range(75)),
                   [max(i, 74) for i in range(75)],
                   [max(i, 1024) for i in range(75)]]
    for raw in adversarial:
        assert fix_scan(raw) == fix_bitmap(raw)
    return {'exhaustive_small_domain_cases': exhaustive,
            'random_u32_stream_cases': cases, 'adversarial_cases': len(adversarial),
            'result': 'PASS', 'scope': 'Python translation of C duplicate-fix loop only; no SHAKE/RTL test'}


def check_two_phase_funnel():
    rng = random.Random(0x12864)
    mask64 = (1 << 64) - 1
    mask128 = (1 << 128) - 1
    for _ in range(128):
        joined = rng.getrandbits(256)
        chunks = [(joined >> (64 * i)) & mask64 for i in range(4)]
        for shift in range(128):
            coarse, fine = divmod(shift, 64)
            halves = [((chunks[coarse + phase] |
                        chunks[coarse + phase + 1] << 64) >> fine) & mask64
                      for phase in range(2)]
            assert halves[0] | (halves[1] << 64) == (joined >> shift) & mask128
    return {'cases': 128 * 128, 'result': 'PASS',
            'scope': 'bit algebra only; clocks, BRAM, FIFO and implementation unverified'}


def read_profile(directory):
    files = sorted(directory.glob('profile_case_*.csv'))
    maxima = {}
    for path in files:
        with path.open(encoding='ascii') as handle:
            for row in csv.DictReader(handle):
                if row['kind'] == 'total':
                    job = row['job']
                    maxima[job] = max(maxima.get(job, 0), int(row['cycles']))
    summary = directory / 'multikem_summary.txt'
    passed = summary.exists() and 'STATUS=PASS' in summary.read_text(encoding='ascii')
    return {'profile_files': len(files), 'summary_pass': passed, 'cycle_maxima': maxima}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--cases', type=int, default=10000)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    p = root / 'project_v1'
    hierarchy = p / 'reports/l8_window/kem_window_range_fo_shared_rsconst_vector/route_100mhz/hierarchy_route.rpt'
    rows = {}
    for line in hierarchy.read_text(encoding='ascii').splitlines():
        cells = [s.strip() for s in line.split('|')]
        if len(cells) == 12 and cells[3].isdigit():
            rows[cells[1]] = int(cells[3])
    total = rows['hqc_kem_top']
    modules = {name: {'lut': rows[name], 'percent': round(rows[name] * 100 / total, 2)}
               for name in ('u_mul', 'u_codec', 'u_sponge', 'u_sampler', 'u_mem', '(u_seq)')}
    base_profile = p / 'reports/modelsim/l8_window_range/fo_pipeline/shared_funnel/rs_const/vector_pipeline/profile/run_gate100'
    trial_profile = p / 'reports/modelsim/l8_window_range/fo_pipeline/shared_funnel/rs_const/vector_pipeline/hash_mul_overlap/profile/run_gate100'
    states_text = (p / 'src/rtl/top/hqc_kem_seq_fast.sv').read_text(encoding='utf-8')
    states = re.search(r'typedef enum logic \[5:0\] \{(.*?)\} state_e;', states_text, re.S)
    names = [s.strip() for s in states.group(1).split(',')]
    with (base_profile / 'profile_case_00.csv').open(encoding='ascii') as handle:
        case0 = list(csv.DictReader(handle))
    top_states = {}
    for job in range(3):
        selected = [(names[int(r['id'])] if int(r['id']) < len(names) else 'UNUSED', int(r['cycles'])) for r in case0
                    if int(r['job']) == job and r['kind'] == 'state']
        top_states[str(job)] = sorted(selected, key=lambda x: -x[1])[:12]
    occupancy = 7 * 139 * 128
    coarse = [8 * i for i in range(8)]
    source_words = [100 - q for q in coarse]
    assert len(set(w % 8 for w in source_words)) == 1
    overflow = [1024 * i for i in range(18)]
    assert max(overflow) < 17669 and len({i & 1023 for i in overflow}) == 1
    result = {
        'scope': 'research models, not synthesized candidate claims',
        'frozen_baseline_commit': '8351f23', 'routed_total_lut': total,
        'modules': modules, 'baseline_profiles': read_profile(base_profile),
        'uncommitted_overlap_profiles': read_profile(trial_profile),
        'overlap_route_final_report_exists': (p / 'reports/l8_window/kem_window_range_fo_shared_rsconst_vector_overlap/route_100mhz/route_gate.txt').exists(),
        'case0_top_states': top_states,
        'vector_memory': {'payload_bits': occupancy, 'ramb36_count': 32,
                          'payload_capacity_utilization_percent': round(occupancy / (32 * 36864) * 100, 2),
                          'two_phase_64bit_width_ramb36_count_ideal': 16,
                          'caveat': 'ideal width count; requires 2x internal clock and proven port schedule'},
        'work_model_bounds': {str(w): {'word_contributions': w * 139,
                                      'ideal_8_contributions_cycles': math.ceil(w * 139 / 8),
                                      'observed_multiplier_cycles': c,
                                      'maximum_removable_cycles_under_this_work_model': c - math.ceil(w * 139 / 8)}
                              for w, c in [(66, 1462), (75, 1624)]},
        'counterexamples': {'naive_aligned_8_index_source_words': source_words,
                            'source_banks': [w % 8 for w in source_words],
                            'hash1024_overflow8_distinct_indices': overflow,
                            'required_overflow_entries': 17},
        'support2_suffix_bitmap': check_sampler(args.cases),
        'two_phase_funnel': check_two_phase_funnel(),
        'evidence_sha256': {str(path.relative_to(root)): hashlib.sha256(path.read_bytes()).hexdigest()
                            for path in [hierarchy, p / 'golden/hqc_c_ref/src/ref/vector.c']},
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    main()
