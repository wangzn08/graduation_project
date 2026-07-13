/* gen_sample3_vectors.c : KAT for hqc_sample3 = xof_init(theta) + 3x support2. */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "parameters.h"
#include "symmetric.h"
extern void vect_generate_random_support2(shake256_xof_ctx*, uint32_t*, uint16_t);
static void du(const char*p,const uint64_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%016llx\n",(unsigned long long)v[i]);fclose(f);}
int main(void){
    uint8_t theta[SEED_BYTES]; for(int i=0;i<SEED_BYTES;i++) theta[i]=(uint8_t)(0x83*i+0x29);
    shake256_xof_ctx ctx; xof_init(&ctx, theta, SEED_BYTES);
    uint32_t r2[PARAM_OMEGA_R], e[PARAM_OMEGA_E], r1[PARAM_OMEGA_R];
    vect_generate_random_support2(&ctx, r2, PARAM_OMEGA_R);
    vect_generate_random_support2(&ctx, e,  PARAM_OMEGA_E);
    vect_generate_random_support2(&ctx, r1, PARAM_OMEGA_R);
    uint64_t tw[4]; for(int k=0;k<4;k++){uint64_t w=0;for(int b=0;b<8;b++)w|=(uint64_t)theta[8*k+b]<<(8*b);tw[k]=w;}
    uint64_t r2w[PARAM_OMEGA_R],ew[PARAM_OMEGA_E],r1w[PARAM_OMEGA_R];
    for(int i=0;i<PARAM_OMEGA_R;i++){r2w[i]=r2[i];r1w[i]=r1[i];} for(int i=0;i<PARAM_OMEGA_E;i++)ew[i]=e[i];
    du("s3theta",tw,4); du("s3r2",r2w,PARAM_OMEGA_R); du("s3e",ew,PARAM_OMEGA_E); du("s3r1",r1w,PARAM_OMEGA_R);
    printf("sample3 vec: OMEGA_R=%d OMEGA_E=%d\n",PARAM_OMEGA_R,PARAM_OMEGA_E);
    return 0;
}
