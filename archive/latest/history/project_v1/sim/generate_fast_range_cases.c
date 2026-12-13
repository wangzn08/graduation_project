/* Generate exact 64-bit C range-mapping vectors using the frozen HQC parameter. */
#include <stdint.h>
#include <stdio.h>
#include "parameters.h"

int main(int argc, char **argv) {
    uint32_t state = UINT32_C(0x17669202);
    FILE *fp;
    if (argc != 2 || (fp = fopen(argv[1], "w")) == NULL) return 2;
    for (unsigned test = 0; test < 10000; test++) {
        uint32_t random_word;
        unsigned index = test % 75;
        state ^= state << 13;
        state ^= state >> 17;
        state ^= state << 5;
        random_word = state;
        if (test < 75) random_word = 0;
        else if (test < 150) random_word = UINT32_MAX;
        else if (test < 225) random_word = UINT32_C(0x80000000);
        else if (test < 300) random_word = 1;
        unsigned candidate = index +
            (unsigned)(((uint64_t)random_word * (PARAM_N - index)) >> 32);
        fprintf(fp, "%08x %02x %04x\n", random_word, index, candidate);
    }
    if (fclose(fp)) return 3;
    return 0;
}
