/* gen_keygen_vectors.c : KAT for hqc_keygen via C hqc_pke_keygen.
 *   ek = seed_ek(32) ??s(VEC_N_SIZE_BYTES) ; dk = seed_dk(32) */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "api.h"
#include "parameters.h"
#include "hqc.h"

static void du(const char*p,const uint64_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%016llx\n",(unsigned long long)v[i]);fclose(f);}
static uint64_t pk4(const uint8_t*b,int off){uint64_t w=0;for(int j=0;j<8;j++)w|=(uint64_t)b[off+j]<<(8*j);return w;}

int main(void){
    uint8_t seed[SEED_BYTES];
    for(int i=0;i<SEED_BYTES;i++) seed[i]=(uint8_t)(0x37*i+0x0d);
    uint8_t ek[PUBLIC_KEY_BYTES]={0};
    uint8_t dk[64]={0};
    hqc_pke_keygen(ek, dk, seed);

    uint64_t sw[4], ekw[4], dkw[4], s[VEC_N_SIZE_64]={0};
    for(int k=0;k<4;k++){sw[k]=pk4(seed,8*k); ekw[k]=pk4(ek,8*k); dkw[k]=pk4(dk,8*k);}
    /* s = ek[SEED_BYTES .. SEED_BYTES+VEC_N_SIZE_BYTES-1] packed into 277 words */
    for(int i=0;i<VEC_N_SIZE_64;i++){
        uint64_t w=0; int base=SEED_BYTES+8*i;
        for(int j=0;j<8 && (8*i+j)<VEC_N_SIZE_BYTES;j++) w|=(uint64_t)ek[base+j]<<(8*j);
        s[i]=w;
    }
    du("kgseed",sw,4); du("kgseedek",ekw,4); du("kgseeddk",dkw,4); du("kgs",s,VEC_N_SIZE_64);
    printf("keygen vec: PK=%d VEC_N_SIZE_64=%d VEC_N_SIZE_BYTES=%d\n",PUBLIC_KEY_BYTES,VEC_N_SIZE_64,VEC_N_SIZE_BYTES);
    return 0;
}
