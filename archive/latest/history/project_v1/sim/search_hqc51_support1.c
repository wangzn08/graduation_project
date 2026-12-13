/* Falsify candidate caps using the pinned portable HQC sampler. */
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "parameters.h"
#include "symmetric.h"
#include "vector.h"

static int counting;
static uint64_t attempts;

/* The linker wraps the portable vector.c calls without changing upstream. */
void __real_xof_get_bytes(shake256_xof_ctx *, uint8_t *, uint32_t);
void __wrap_xof_get_bytes(shake256_xof_ctx *ctx, uint8_t *out, uint32_t size) {
    if (counting) {
        if (size != 3) abort();
        ++attempts;
    }
    __real_xof_get_bytes(ctx, out, size);
}

static void check_count(shake256_xof_ctx before, const shake256_xof_ctx *after,
                        uint64_t count) {
    uint8_t candidate[3];
    for (uint64_t i=0; i<count; ++i)
        __real_xof_get_bytes(&before, candidate, sizeof candidate);
    if (memcmp(&before, after, sizeof before)) abort();
}

static void emit(const char *kind, uint64_t seed_id, const uint8_t *seed,
                 uint64_t y, uint64_t x) {
    printf("%s id=%" PRIu64 " y=%" PRIu64 " x=%" PRIu64 " total=%" PRIu64 " seed=",
           kind, seed_id, y, x, y+x);
    for (unsigned i=0;i<SEED_BYTES;++i) printf("%02x",seed[i]);
    putchar('\n');
}

int main(int argc, char **argv) {
    char *end;
    if (argc!=3 || argv[1][0]=='-' || argv[2][0]=='-') return EXIT_FAILURE;
    uint64_t first=strtoull(argv[1], &end, 10);
    if (end==argv[1] || *end) return EXIT_FAILURE;
    uint64_t count=strtoull(argv[2], &end, 10);
    if (end==argv[2] || *end || !count || count-1>UINT64_MAX-first) return EXIT_FAILURE;

    uint64_t max_y=0, max_total=0;
    for (uint64_t i=0;i<count;++i) {
        uint64_t id=first+i;
        uint8_t seed[SEED_BYTES]={0}, pke_seed[SEED_BYTES], keypair_seed[2*SEED_BYTES];
        uint32_t support[PARAM_OMEGA];
        shake256_xof_ctx kem={0}, pke={0};
        for (unsigned j=0;j<8;++j) seed[j]=(uint8_t)(id>>(8*j));
        xof_init_dom_sep(&kem,seed,sizeof seed,PARAM_K);
        xof_get_bytes(&kem,pke_seed,sizeof pke_seed);
        hash_i(keypair_seed,pke_seed);
        xof_init(&pke,keypair_seed,SEED_BYTES);
        shake256_xof_ctx before_y=pke;
        attempts=0;
        counting=1;
        vect_generate_random_support1(&pke,support,PARAM_OMEGA);
        uint64_t y=attempts;
        shake256_xof_ctx before_x=pke;
        vect_generate_random_support1(&pke,support,PARAM_OMEGA);
        counting=0;
        uint64_t x=attempts-y;
        if (y>max_y || x+y>max_total) {
            check_count(before_y,&before_x,y);
            check_count(before_x,&pke,x);
            if (y>max_y) {
                emit("NEW_Y_WITNESS",id,seed,y,x);
                max_y=y;
            }
            if (x+y>max_total) {
                emit("NEW_TOTAL_WITNESS",id,seed,y,x);
                max_total=x+y;
            }
        }
    }
    printf("SCAN first=%" PRIu64 " count=%" PRIu64 " observed_y=%" PRIu64
           " observed_total=%" PRIu64 " scope=counterexamples_only\n",
           first,count,max_y,max_total);
    return EXIT_SUCCESS;
}
