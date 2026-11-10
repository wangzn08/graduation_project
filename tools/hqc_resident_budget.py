"""Audit the cycle and physical-port budgets for the next HQC architecture."""

import argparse
import json
import re
from math import ceil
from pathlib import Path

from check_sampler_bitmap_gate import profiles, values


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('profile', type=Path)
    parser.add_argument('sequencer', type=Path)
    args = parser.parse_args()
    summary = values(args.profile / 'multikem_summary.txt')
    case_count = int(summary['CASES'])
    rows = profiles(args.profile)
    assert int(summary['FO_REJECT_CASES']) == case_count
    states = re.search(
        r'typedef enum logic \[5:0\] \{([^}]+)\}\s*state_e;',
        args.sequencer.read_text(encoding='ascii'),
    )[1]
    names = [state.strip() for state in states.split(',')]
    assert 0 < len(names) <= 64 and names[0] == 'ST_IDLE'
    groups = {
        'scatter': ('ST_PREP_CLEAR', 'ST_SCAT_', 'EC_E_CLEAR', 'EC_E_SCAT_',
                    'EC_R1_CLEAR', 'EC_R1_SCAT_'),
        'vector_passes': ('ST_XOR_', 'EC_U_XOR_', 'EC_PE_XOR_', 'EC_V_XOR_',
                          'DC_EM_'),
    }
    result = {}
    for job, goal in enumerate((2800, 5000, 8800, 8800)):
        totals = [rows[(i, job, 'total', 'core')] for i in range(case_count)]
        # Optimistic deletions, not a replacement schedule: all other
        # state durations are held fixed even if overlap would change.
        deleted = {}
        for label, prefixes in groups.items():
            deleted[label] = [
                sum(rows[(i, job, 'state', str(n))]
                    for n, name in enumerate(names) if name.startswith(prefixes))
                for i in range(case_count)
            ]
        result[str(job)] = {
            'max_cycles': max(totals),
            'target': goal,
            'state_cycles_case0': {name: rows[(0, job, 'state', str(n))]
                                   for n, name in enumerate(names)
                                   if rows[(0, job, 'state', str(n))]},
            'optimistic_max_after_deletion': max(
                total - sum(group[i] for group in deleted.values())
                for i, total in enumerate(totals)
            ),
        }
    # Compare 128-bit native TDP vs. SDP banks, before any other RAM changes.
    tdp_tiles = 8 * ceil(128 / 36)
    sdp_tiles = 8 * ceil(128 / 72)
    print(json.dumps({
        'cycles': result,
        'shift_word_work_floor_8_lanes': {w: ceil(w * 139 / 8) for w in (66, 75)},
        'memory': {'tdp_vector_tiles': tdp_tiles, 'sdp_vector_tiles': sdp_tiles,
                   'total_if_only_vector_mapping_changes': 47 - tdp_tiles + sdp_tiles,
                   'remaining_tiles_to_save': 47 - tdp_tiles + sdp_tiles - 28},
    }, indent=2))


if __name__ == '__main__':
    main()
