#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "gf2x.h"
#include "parameters.h"

#define MAX_WEIGHT 75

static int read_u64(FILE *fp, uint64_t *value) {
    char token[32];
    if (fscanf(fp, "%31s", token) != 1) return 0;
    *value = strtoull(token, NULL, 16);
    return 1;
}

int main(int argc, char **argv) {
    FILE *fp;
    unsigned weight;
    unsigned index;
    unsigned cases = 0;
    uint64_t sparse[VEC_N_SIZE_64];
    uint64_t dense[VEC_N_SIZE_64];
    uint64_t rtl[VEC_N_SIZE_64];
    uint64_t expected[VEC_N_SIZE_64];

    if (argc != 2 || (fp = fopen(argv[1], "r")) == NULL) {
        fprintf(stderr, "cannot open sparse multiplier case file\n");
        return 2;
    }

    while (fscanf(fp, "%u", &weight) == 1) {
        if (weight == 0 || weight > MAX_WEIGHT) {
            fprintf(stderr, "invalid weight %u in case %u\n", weight, cases);
            return 3;
        }
        memset(sparse, 0, sizeof sparse);
        for (unsigned k = 0; k < weight; k++) {
            if (fscanf(fp, "%x", &index) != 1 || index >= PARAM_N) return 4;
            sparse[index >> 6] ^= UINT64_C(1) << (index & 63);
        }
        for (unsigned w = 0; w < VEC_N_SIZE_64; w++) {
            if (!read_u64(fp, &dense[w])) return 5;
        }
        for (unsigned w = 0; w < VEC_N_SIZE_64; w++) {
            if (!read_u64(fp, &rtl[w])) return 6;
        }

        vect_mul(expected, sparse, dense);
        for (unsigned w = 0; w < VEC_N_SIZE_64; w++) {
            if (rtl[w] != expected[w]) {
                fprintf(stderr,
                        "official C mismatch case %u word %u: rtl=%016" PRIx64
                        " expected=%016" PRIx64 "\n",
                        cases, w, rtl[w], expected[w]);
                return 7;
            }
        }
        cases++;
    }

    fclose(fp);
    if (cases != 118) {
        fprintf(stderr, "official C checker saw %u cases, expected 118\n", cases);
        return 8;
    }
    printf("OFFICIAL C SPARSE MUL CHECK: PASSED (%u cases)\n", cases);
    return 0;
}
