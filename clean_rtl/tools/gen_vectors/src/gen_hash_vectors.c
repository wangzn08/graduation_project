/* gen_hash_vectors.c : KAT for hqc_sha3_hash vs C hash_i (SHA3-512) + hash_h (SHA3-256). */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "api.h"
#include "parameters.h"
#include "symmetric.h"

static void db(const char*p,const uint8_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%02x\n",v[i]);fclose(f);}

int main(void){
    /* hash_i : SHA3-512(seed ??0x02) */
    uint8_t seed[SEED_BYTES], di[64], ci[SEED_BYTES+1];
    for(int i=0;i<SEED_BYTES;i++) seed[i]=(uint8_t)(0x51*i+7);
    hash_i(di, seed);
    memcpy(ci, seed, SEED_BYTES); ci[SEED_BYTES]=HQC_I_FCT_DOMAIN;
    db("hi_msg", ci, SEED_BYTES+1); db("hi_dig", di, 64);

    /* hash_h : SHA3-256(pk ??0x01) */
    uint8_t pk[PUBLIC_KEY_BYTES], dh[32];
    uint8_t *ch = malloc(PUBLIC_KEY_BYTES+1);
    for(int i=0;i<PUBLIC_KEY_BYTES;i++) pk[i]=(uint8_t)(0x9d*i+0x3b);
    hash_h(dh, pk);
    memcpy(ch, pk, PUBLIC_KEY_BYTES); ch[PUBLIC_KEY_BYTES]=HQC_H_FCT_DOMAIN;
    db("hh_msg", ch, PUBLIC_KEY_BYTES+1); db("hh_dig", dh, 32);

    printf("hash vectors: PUBLIC_KEY_BYTES=%d  (hi_msg=%d hh_msg=%d)\n",
           PUBLIC_KEY_BYTES, SEED_BYTES+1, PUBLIC_KEY_BYTES+1);
    free(ch);
    return 0;
}
