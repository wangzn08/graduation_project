/*
 * gen_mul_vectors.c
 *
 * Emit bit-exact test vectors for hqc_sparse_mul by calling the HQC C reference
 * vect_mul (o = a*b mod X^N-1). Compiled once per variant (PARAM_N selected by
 * the -I include dir). Under 4_RTL/tb/vectors/ :
 *     wgt_<N>.mem       : weight (hex)               [word-width independent]
 *     idx_<N>.mem       : weight support indices     [word-width independent]
 *     b_w<W>_<N>.mem    : dense operand b, W-bit words  (W in {64,32})
 *     o_w<W>_<N>.mem    : expected result o, W-bit words (W in {64,32})
 *
 * The N-bit vectors are computed once (64-bit array) and re-chunked into W-bit
 * words so the RTL can be re-parameterized to W=32 without changing the C path.
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parameters.h"

extern void vect_mul(uint64_t *o, const uint64_t *v1, const uint64_t *v2);

#ifndef PARAM_OMEGA_R
#error "PARAM_OMEGA_R not defined -- include the right hqc-X parameters.h"
#endif

#define NW   VEC_N_SIZE_64
#define WGT  PARAM_OMEGA_R          /* worst-case multiply weight */

static uint64_t xs = 0x123456789abcdef0ULL;
static uint64_t rng(void) {         /* xorshift64, deterministic */
    xs ^= xs << 13; xs ^= xs >> 7; xs ^= xs << 17; return xs;
}

/* dump the N-bit vector v (stored as 64-bit words) as wbits-bit words (64/32/16) */
static void dump_w(const char *pfx, const uint64_t *v, int wbits) {
    int nw    = (PARAM_N + wbits - 1) / wbits;
    int wp64  = 64 / wbits;                                  /* words per 64-bit */
    uint64_t mask = (wbits == 64) ? ~0ULL : (((uint64_t)1 << wbits) - 1);
    char fn[256];
    snprintf(fn, sizeof fn, "../../tb/vectors/%s_w%d_%d.mem", pfx, wbits, PARAM_N);
    FILE *f = fopen(fn, "w");
    if (!f) { perror(fn); exit(1); }
    for (int i = 0; i < nw; i++) {
        uint64_t word = (v[i / wp64] >> (wbits * (i % wp64))) & mask;
        fprintf(f, "%0*llx\n", wbits / 4, (unsigned long long)word);
    }
    fclose(f);
}

int main(void) {
    uint64_t a[NW], b[NW], o[NW];
    uint64_t idxw[WGT];

    char *seen = calloc(PARAM_N, 1);
    memset(a, 0, sizeof a);
    for (int i = 0; i < WGT; ) {
        uint32_t s = (uint32_t)(rng() % PARAM_N);
        if (seen[s]) continue;
        seen[s] = 1;
        idxw[i] = s;
        a[s >> 6] |= (uint64_t)1 << (s & 63);
        i++;
    }
    free(seen);

    for (int i = 0; i < NW; i++) b[i] = rng();
    b[NW - 1] &= BITMASK(PARAM_N, 64);

    vect_mul(o, a, b);

    {
        char fn[256];
        snprintf(fn, sizeof fn, "../../tb/vectors/wgt_%d.mem", PARAM_N);
        FILE *f = fopen(fn, "w"); if (!f) { perror(fn); exit(1); }
        fprintf(f, "%x\n", WGT); fclose(f);
        snprintf(fn, sizeof fn, "../../tb/vectors/idx_%d.mem", PARAM_N);
        f = fopen(fn, "w"); if (!f) { perror(fn); exit(1); }
        for (int i = 0; i < WGT; i++) fprintf(f, "%016llx\n", (unsigned long long)idxw[i]);
        fclose(f);
    }
    dump_w("b", b, 64); dump_w("b", b, 32); dump_w("b", b, 16);
    dump_w("o", o, 64); dump_w("o", o, 32); dump_w("o", o, 16);

    printf("vectors for N=%d : weight=%d (NW64=%d NW32=%d NW16=%d) -> 4_RTL/tb/vectors/\n",
           PARAM_N, WGT, (PARAM_N + 63) / 64, (PARAM_N + 31) / 32, (PARAM_N + 15) / 16);
    return 0;
}
