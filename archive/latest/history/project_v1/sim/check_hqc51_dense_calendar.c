#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

#include "gf2x.h"
#include "parameters.h"

static int read_vector(FILE *fp, uint64_t *v, size_t begin) {
    for (size_t i = begin; i < VEC_N_SIZE_64; i++) {
        if (fscanf(fp, "%" SCNx64, &v[i]) != 1) return 0;
    }
    return 1;
}

int main(int argc, char **argv) {
    FILE *fp;
    uint64_t a[VEC_N_SIZE_64], b[VEC_N_SIZE_64], out[VEC_N_SIZE_64], want[VEC_N_SIZE_64];
    unsigned count = 0;
    int status;

    if (argc != 2 || !(fp = fopen(argv[1], "r"))) return 2;
    while ((status = fscanf(fp, "%" SCNx64, &a[0])) == 1) {
        if (!read_vector(fp, a, 1) || !read_vector(fp, b, 0) || !read_vector(fp, out, 0)) return 3;
        vect_mul(want, a, b);
        for (size_t i = 0; i < VEC_N_SIZE_64; i++) {
            if (want[i] != out[i]) {
                fprintf(stderr, "Dense calendar C mismatch case=%u word=%zu\n", count, i);
                return 4;
            }
        }
        count++;
    }
    fclose(fp);
    if (status != EOF || !count) return 5;
    printf("HQC51 DENSE CALENDAR C PASS: %u cases\n", count);
    return 0;
}
