/*
 * gen_sampler_vectors.c
 * KAT for sampler_fixed_weight (support2 / constant-time) using the HQC C
 * reference: xof_init(seed) + vect_generate_random_support2(weight=OMEGA_R).
 * Outputs:
 *   ../../tb/vectors/seed_<N>.mem : 4 lines, seed as little-endian u64 words
 *                                (word k = bytes 8k..8k+7 = RTL seed[64k+:64])
 *   ../../tb/vectors/supp_<N>.mem : OMEGA_R lines, support indices (hex)
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parameters.h"
#include "symmetric.h"

extern void vect_generate_random_support2(shake256_xof_ctx *ctx, uint32_t *support, uint16_t weight);

int main(void) {
    uint8_t seed[SEED_BYTES];
    for (int i = 0; i < SEED_BYTES; i++) seed[i] = (uint8_t)(0x37 * i + 0x5a); /* deterministic */

    shake256_xof_ctx ctx;
    xof_init(&ctx, seed, SEED_BYTES);
    uint32_t support[PARAM_OMEGA_R];
    vect_generate_random_support2(&ctx, support, PARAM_OMEGA_R);

    char fn[256];
    snprintf(fn, sizeof fn, "../../tb/vectors/seed_%d.mem", PARAM_N);
    FILE *f = fopen(fn, "w"); if (!f) { perror(fn); return 1; }
    for (int k = 0; k < 4; k++) {
        uint64_t w = 0;
        for (int b = 0; b < 8; b++) w |= (uint64_t)seed[8*k + b] << (8*b);
        fprintf(f, "%016llx\n", (unsigned long long)w);
    }
    fclose(f);

    snprintf(fn, sizeof fn, "../../tb/vectors/supp_%d.mem", PARAM_N);
    f = fopen(fn, "w"); if (!f) { perror(fn); return 1; }
    for (int i = 0; i < PARAM_OMEGA_R; i++) fprintf(f, "%x\n", support[i]);
    fclose(f);

    printf("sampler vectors N=%d weight(OMEGA_R)=%d -> seed/supp_%d.mem\n",
           PARAM_N, PARAM_OMEGA_R, PARAM_N);
    return 0;
}
