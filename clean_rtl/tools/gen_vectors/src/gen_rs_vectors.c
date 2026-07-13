/*
 * gen_rs_vectors.c : KAT for reed_solomon_encode using the C reference.
 * Outputs (one byte per line, hex):
 *   ../../tb/vectors/rsmsg_<N1>.mem : K message bytes
 *   ../../tb/vectors/rscdw_<N1>.mem : N1 codeword bytes
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parameters.h"

extern void reed_solomon_encode(uint64_t *cdw, const uint64_t *msg);

int main(void) {
    uint8_t  msg_bytes[PARAM_K];
    uint64_t msg64[(PARAM_K + 7) / 8] = {0};
    uint64_t cdw64[VEC_N1_SIZE_64] = {0};
    uint8_t  cdw_bytes[PARAM_N1];

    for (int i = 0; i < PARAM_K; i++) msg_bytes[i] = (uint8_t)(0x9e * i + 0x13);
    memcpy(msg64, msg_bytes, PARAM_K);

    reed_solomon_encode(cdw64, msg64);
    memcpy(cdw_bytes, cdw64, PARAM_N1);

    char fn[256];
    snprintf(fn, sizeof fn, "../../tb/vectors/rsmsg_%d.mem", PARAM_N1);
    FILE *f = fopen(fn, "w"); if (!f) { perror(fn); return 1; }
    for (int i = 0; i < PARAM_K; i++) fprintf(f, "%02x\n", msg_bytes[i]);
    fclose(f);

    snprintf(fn, sizeof fn, "../../tb/vectors/rscdw_%d.mem", PARAM_N1);
    f = fopen(fn, "w"); if (!f) { perror(fn); return 1; }
    for (int i = 0; i < PARAM_N1; i++) fprintf(f, "%02x\n", cdw_bytes[i]);
    fclose(f);

    printf("RS encode vectors: N1=%d K=%d -> rsmsg/rscdw_%d.mem\n", PARAM_N1, PARAM_K, PARAM_N1);
    return 0;
}
