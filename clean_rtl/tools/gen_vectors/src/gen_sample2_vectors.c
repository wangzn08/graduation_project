/* gen_sample2_vectors.c : KAT for hqc_sample2 = xof_init(seed_dk) + 2x support1
 * (rejection sampler; y then x), sharing one continuing xof stream. */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "parameters.h"
#include "symmetric.h"
extern void vect_generate_random_support1(shake256_xof_ctx*, uint32_t*, uint16_t);
static void du(const char*p,const uint64_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%016llx\n",(unsigned long long)v[i]);fclose(f);}
int main(void){
    uint8_t seed[SEED_BYTES]; for(int i=0;i<SEED_BYTES;i++) seed[i]=(uint8_t)(0x4d*i+0x1b);
    shake256_xof_ctx ctx; xof_init(&ctx, seed, SEED_BYTES);
    uint32_t y[PARAM_OMEGA], x[PARAM_OMEGA];
    vect_generate_random_support1(&ctx, y, PARAM_OMEGA);
    vect_generate_random_support1(&ctx, x, PARAM_OMEGA);
    uint64_t sw[4]; for(int k=0;k<4;k++){uint64_t w=0;for(int b=0;b<8;b++)w|=(uint64_t)seed[8*k+b]<<(8*b);sw[k]=w;}
    uint64_t yw[PARAM_OMEGA], xw[PARAM_OMEGA];
    for(int i=0;i<PARAM_OMEGA;i++){yw[i]=y[i];xw[i]=x[i];}
    du("s2seed",sw,4); du("s2y",yw,PARAM_OMEGA); du("s2x",xw,PARAM_OMEGA);
    printf("sample2 vec: OMEGA=%d N=%d\n",PARAM_OMEGA,PARAM_N);
    return 0;
}
