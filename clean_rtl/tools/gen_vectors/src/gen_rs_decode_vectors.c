/*
 * gen_rs_decode_vectors.c : KAT for reed_solomon_decode.
 * msg -> encode -> inject DELTA errors -> C decode. Outputs:
 *   ../../tb/vectors/rsdcdw_<N1>.mem : N1 corrupted codeword bytes
 *   ../../tb/vectors/rsdmsg_<N1>.mem : K decoded (= original) message bytes
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parameters.h"

extern void reed_solomon_encode(uint64_t *cdw, const uint64_t *msg);
extern void reed_solomon_decode(uint64_t *msg, uint64_t *cdw);

int main(int argc, char **argv) {
    int nerr = (argc > 1) ? atoi(argv[1]) : PARAM_DELTA;
    if (nerr > PARAM_DELTA) nerr = PARAM_DELTA;
    uint8_t  msg_bytes[PARAM_K];
    uint64_t msg64[(PARAM_K + 7) / 8] = {0};
    uint64_t cdw64[VEC_N1_SIZE_64] = {0};
    uint8_t  cdw_bytes[PARAM_N1];

    for (int i = 0; i < PARAM_K; i++) msg_bytes[i] = (uint8_t)(0x9e * i + 0x13 + 5 * nerr);
    memcpy(msg64, msg_bytes, PARAM_K);
    reed_solomon_encode(cdw64, msg64);
    memcpy(cdw_bytes, cdw64, PARAM_N1);

    /* inject nerr errors at deterministic distinct positions, nonzero values */
    for (int e = 0; e < nerr; e++) {
        int pos = (7 * e + 3) % PARAM_N1;
        uint8_t val = (uint8_t)(0x5b + 0x21 * e); if (val == 0) val = 1;
        cdw_bytes[pos] ^= val;
    }

    uint64_t cdwc64[VEC_N1_SIZE_64] = {0};
    uint64_t dec64[(PARAM_K + 7) / 8] = {0};
    uint8_t  dec_bytes[PARAM_K];
    memcpy(cdwc64, cdw_bytes, PARAM_N1);
    reed_solomon_decode(dec64, cdwc64);
    memcpy(dec_bytes, dec64, PARAM_K);

    char fn[256];
    snprintf(fn, sizeof fn, "../../tb/vectors/rsdcdw_%d.mem", PARAM_N1);
    FILE *f = fopen(fn, "w"); if (!f) { perror(fn); return 1; }
    for (int i = 0; i < PARAM_N1; i++) fprintf(f, "%02x\n", cdw_bytes[i]);
    fclose(f);
    snprintf(fn, sizeof fn, "../../tb/vectors/rsdmsg_%d.mem", PARAM_N1);
    f = fopen(fn, "w"); if (!f) { perror(fn); return 1; }
    for (int i = 0; i < PARAM_K; i++) fprintf(f, "%02x\n", dec_bytes[i]);
    fclose(f);

    int ok = (memcmp(dec_bytes, msg_bytes, PARAM_K) == 0);
    printf("RS decode vectors: N1=%d K=%d DELTA=%d errors -> decoded==orig? %s\n",
           PARAM_N1, PARAM_K, PARAM_DELTA, ok ? "YES" : "NO");
    return 0;
}
