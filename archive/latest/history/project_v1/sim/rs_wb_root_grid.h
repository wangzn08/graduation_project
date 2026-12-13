// Bounded recovery with no numerator construction or polynomial division.
static unsigned rg_cases, rg_accepted, rg_max_systematic_roots;
#include "rs_wb_root_grid_schedule.h"
static FILE *rg_export_coefficients, *rg_export_h, *rg_export_received;

static void rg_export_frame(const uint8_t received[N]) {
    if (degree(direct_e) > 15 || degree(direct_q) > 15) {
        fputs("root-grid fixture exceeds packed coefficient capacity\n", stderr); exit(3);
    }
    for (int j = 0; j < 16; j++)
        fprintf(rg_export_coefficients, "%02x%02x\n", direct_e.c[j], direct_q.c[j]);
    for (int j = N-1; j >= N-K; j--) {
        fprintf(rg_export_h, "%02x", eval(direct_h, points[j]));
        fprintf(rg_export_received, "%02x", received[j]);
    }
    fputc('\n', rg_export_h);
    fputc('\n', rg_export_received);
}

static void rg_compare(const uint8_t received[N], const uint8_t expected[K], int expected_ok) {
    const int de = degree(direct_e);
    unsigned roots = 0, systematic_roots = 0;
    uint8_t result[K] = {0};
    int ok = de >= 0 && de <= 15 && degree(direct_q) < de;
    for (int j = 0; j < N && ok; j++) {
        const uint8_t x = points[j], xx = mul(x, x);
        uint8_t even = direct_e.c[14], odd = direct_e.c[15];
        for (int i = 6; i >= 0; i--) {
            even = mul(even, xx) ^ direct_e.c[2*i];
            odd = mul(odd, xx) ^ direct_e.c[2*i+1];
        }
        const int root = (even ^ mul(x, odd)) == 0;
        roots += root;
        if (j < N-K) continue;
        result[j-(N-K)] = received[j];
        if (!root) continue;
        systematic_roots++;
        if (!odd) { ok = 0; break; }
        uint8_t numerator_derivative = direct_q.c[13];
        for (int i = 5; i >= 0; i--)
            numerator_derivative = mul(numerator_derivative, xx) ^ direct_q.c[2*i+1];
        uint8_t correction = mul(eval(re_g, x), mul(numerator_derivative, inv(odd)));
        result[j-(N-K)] = mul(weights[j], eval(direct_h, x) ^ correction);
    }
    ok = ok && roots == (unsigned)de;
    if (ok != expected_ok || (ok && memcmp(result, expected, K))) {
        fprintf(stderr, "root-grid disagreement case=%u degree=%d roots=%u\n", rg_cases, de, roots);
        exit(3);
    }
    rg_cases++;
    rg_accepted += ok;
    if (ok && systematic_roots > rg_max_systematic_roots)
        rg_max_systematic_roots = systematic_roots;
    rg_scheduled_check(received, expected, expected_ok);
    if (re_export_selected && rg_export_coefficients) rg_export_frame(received);
}
