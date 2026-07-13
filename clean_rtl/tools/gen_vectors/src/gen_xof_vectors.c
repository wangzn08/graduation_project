/* gen_xof_vectors.c : KAT for hqc_xof via h = vect_set_random(xof_init(seed)). */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "parameters.h"
#include "symmetric.h"
extern void vect_set_random(shake256_xof_ctx*, uint64_t*);
static void du(const char*p,const uint64_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%016llx\n",(unsigned long long)v[i]);fclose(f);}
int main(void){
    uint8_t seed[SEED_BYTES]; for(int i=0;i<SEED_BYTES;i++) seed[i]=(uint8_t)(0x2b*i+0x6d);
    shake256_xof_ctx ctx; xof_init(&ctx, seed, SEED_BYTES);
    uint64_t h[VEC_N_SIZE_64]={0}; vect_set_random(&ctx, h);
    uint64_t sw[4]; for(int k=0;k<4;k++){uint64_t w=0;for(int b=0;b<8;b++)w|=(uint64_t)seed[8*k+b]<<(8*b);sw[k]=w;}
    du("xofseed",sw,4); du("xofh",h,VEC_N_SIZE_64);
    printf("xof vec: VEC_N_SIZE_64=%d\n", VEC_N_SIZE_64);
    return 0;
}
