/*
 * gen_keccak_vectors.c
 * Emit Keccak-f[1600] KAT vectors using the HQC C reference permutation
 * (static KeccakF1600_StatePermute in fips202.c, pulled in by #include).
 * Outputs (lane i = state[i], 64-bit hex, lane-major, NTEST blocks of 25):
 *   ../../tb/vectors/keccak_in.mem   ../../tb/vectors/keccak_out.mem
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../../golden/hqc_c_ref/lib/fips202/fips202.c"           /* brings in static KeccakF1600_StatePermute */

#define NTEST 64

static uint64_t xs = 0xdeadbeefcafef00dULL;
static uint64_t rng(void) { xs ^= xs << 13; xs ^= xs >> 7; xs ^= xs << 17; return xs; }

int main(void) {
    FILE *fi = fopen("../../tb/vectors/keccak_in.mem",  "w");
    FILE *fo = fopen("../../tb/vectors/keccak_out.mem", "w");
    if (!fi || !fo) { perror("open"); return 1; }
    for (int t = 0; t < NTEST; t++) {
        uint64_t s[25];
        for (int i = 0; i < 25; i++) {
            s[i] = (t == 0) ? 0 : rng();          /* test 0 = all-zero state (known KAT) */
            fprintf(fi, "%016llx\n", (unsigned long long)s[i]);
        }
        KeccakF1600_StatePermute(s);
        for (int i = 0; i < 25; i++)
            fprintf(fo, "%016llx\n", (unsigned long long)s[i]);
    }
    fclose(fi); fclose(fo);
    printf("keccak vectors: %d tests -> tb/vectors/keccak_in,out.mem\n", NTEST);
    return 0;
}
