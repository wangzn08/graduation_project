/*
 * gen_rm_vectors.c : KAT for reed_muller_encode + reed_muller_decode.
 *   rmmsg_<N2>.mem  (N1 bytes)        rmecdw_<N2>.mem (VEC_N1N2_SIZE_64 u64)  -- encode
 *   rmdcdw_<N2>.mem (received, errors) rmdmsg_<N2>.mem (N1 bytes decoded)      -- decode
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parameters.h"

extern void reed_muller_encode(uint64_t *cdw, const uint64_t *msg);
extern void reed_muller_decode(uint64_t *msg, const uint64_t *cdw);

#define N1B  PARAM_N1
#define CW64 VEC_N1N2_SIZE_64

static void dump_u64(const char *pfx, const uint64_t *v, int n) {
    char fn[256]; snprintf(fn, sizeof fn, "../../tb/vectors/%s_%d.mem", pfx, PARAM_N2);
    FILE *f = fopen(fn, "w"); if (!f){perror(fn);exit(1);}
    for (int i=0;i<n;i++) fprintf(f, "%016llx\n", (unsigned long long)v[i]); fclose(f);
}
static void dump_b(const char *pfx, const uint8_t *v, int n) {
    char fn[256]; snprintf(fn, sizeof fn, "../../tb/vectors/%s_%d.mem", pfx, PARAM_N2);
    FILE *f = fopen(fn, "w"); if (!f){perror(fn);exit(1);}
    for (int i=0;i<n;i++) fprintf(f, "%02x\n", v[i]); fclose(f);
}

int main(void) {
    uint8_t  msg_b[N1B];
    uint64_t msg64[(N1B+7)/8] = {0};
    uint64_t cdw64[CW64] = {0};

    for (int i=0;i<N1B;i++) msg_b[i] = (uint8_t)(0x6d*i + 0x2f);
    memcpy(msg64, msg_b, N1B);
    reed_muller_encode(cdw64, msg64);
    dump_b("rmmsg", msg_b, N1B);
    dump_u64("rmecdw", cdw64, CW64);

    /* decode: flip ~10 bits per 128-block (RM(1,7) dup x MULT corrects plenty) */
    uint8_t *cbytes = (uint8_t *)cdw64;
    for (int blk=0; blk<N1B; blk++) {
        for (int e=0;e<10;e++) {
            int bit = blk*PARAM_N2 + ((37*e+11) % 128);   /* within first copy */
            cbytes[bit>>3] ^= (uint8_t)(1u << (bit&7));
        }
    }
    uint64_t dec64[(N1B+7)/8] = {0};
    uint8_t  dec_b[N1B];
    reed_muller_decode(dec64, cdw64);
    memcpy(dec_b, dec64, N1B);
    dump_u64("rmdcdw", cdw64, CW64);
    dump_b("rmdmsg", dec_b, N1B);

    int ok = (memcmp(dec_b, msg_b, N1B)==0);
    printf("RM vectors N1=%d N2=%d MULT=%d : decode(errored)==orig? %s\n",
           N1B, PARAM_N2, (PARAM_N2+127)/128, ok?"YES":"NO");
    return 0;
}
