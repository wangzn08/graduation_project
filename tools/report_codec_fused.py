"""Summarize matched complete-codec experiments; do not mix KEM/leaf data."""

import json
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1] / 'project_v1'
LOG = 'codec_explore_l32_u1_s1_c0_p1_k1_x1_span'


def read_case(fused):
    suffix = '_fused' if fused else ''
    log = (ROOT / 'reports/modelsim' / (LOG + suffix + '.log')).read_text()
    assert 'CODEC FAST: 200/200 PASSED' in log
    assert '# Errors: 0,' in log
    latency = re.search(r'ENCODE=(\d+) DECODE=(\d+)', log)
    gap = re.search(r'MIN=(\d+) MAX=(\d+) LAST_RM_TO_VALID=(\d+)', log)
    report = (ROOT / f'reports/codec_fused/fused_{fused}/hierarchy_synth.rpt').read_text()
    row = next(line for line in report.splitlines()
               if re.match(r'\|\s*hqc_codec_fast\s*\|', line))
    cells = [cell.strip() for cell in row.split('|')[1:-1]]
    lut, logic, lutram, srl, ff, bram36, bram18, dsp = map(int, cells[2:])
    assert dsp == 0
    vector = {int(k): int(v) for k, v in re.findall(
        r'RS VECTOR OCCUPANCY: KIND=(\d+) CYCLES=(\d+)', log)}
    return dict(lut=lut, ff=ff, bram36=bram36, bram18=bram18, dsp=dsp,
                lutram=lutram, encode_cycles=int(latency[1]),
                decode_cycles=int(latency[2]), rm_gap_min=int(gap[1]),
                rm_gap_max=int(gap[2]), last_rm_to_valid=int(gap[3]),
                rs_vector_cycles_total_100_frames=vector)


def main():
    baseline, fused = read_case(0), read_case(1)
    # Target: >=30% fewer cycles with no LUT increase, OR >=25% fewer
    # LUTs with no cycle increase. Frequency remains a separate route gate.
    latency_gate = (10 * fused['decode_cycles'] <= 7 * baseline['decode_cycles']
                    and fused['lut'] <= baseline['lut'])
    area_gate = (4 * fused['lut'] <= 3 * baseline['lut']
                 and fused['decode_cycles'] <= baseline['decode_cycles'])
    summary = dict(baseline=baseline, fused=fused,
                   cycle_reduction_pct=100*(1-fused['decode_cycles']/baseline['decode_cycles']),
                   lut_change_pct=100*(fused['lut']/baseline['lut']-1),
                   target_pass=latency_gate or area_gate,
                   status='SYNTHESIS_ONLY_NOT_ROUTED_NOT_KEM_INTEGRATED')
    target = ROOT / 'reports/codec_fused/comparison.json'
    target.write_text(json.dumps(summary, indent=2)+'\n', encoding='ascii')
    print(json.dumps(summary, indent=2))


if __name__ == '__main__':
    main()
