/* gen_encaps_vectors.c : KAT for hqc_encaps via C hash_h/hash_g/hqc_pke_encrypt
 * with a synthetic ek=(seed_ek,s) and fixed m,salt (no DRBG). */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "api.h"
#include "parameters.h"
#include "symmetric.h"
#include "hqc.h"

static uint64_t xs=0x5eed1234abcdULL;
static uint64_t rng(void){xs^=xs<<13;xs^=xs>>7;xs^=xs<<17;return xs;}
static void du(const char*p,const uint64_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%016llx\n",(unsigned long long)v[i]);fclose(f);}

int main(void){
    uint8_t  ek[PUBLIC_KEY_BYTES];
    uint8_t  seed_ek[SEED_BYTES];
    uint64_t s[VEC_N_SIZE_64]={0};
    for (int i=0;i<SEED_BYTES;i++) seed_ek[i]=(uint8_t)(0x41*i+0x7);
    for (int i=0;i<VEC_N_SIZE_64;i++) s[i]=rng(); s[VEC_N_SIZE_64-1]&=BITMASK(PARAM_N,64);
    memcpy(ek, seed_ek, SEED_BYTES);
    memcpy(ek+SEED_BYTES, s, VEC_N_SIZE_BYTES);

    uint8_t m[PARAM_SECURITY_BYTES], salt[SALT_BYTES];
    for (int i=0;i<PARAM_SECURITY_BYTES;i++) m[i]=(uint8_t)(0x2c*i+0x55);
    for (int i=0;i<SALT_BYTES;i++) salt[i]=(uint8_t)(0x71*i+0x13);

    uint8_t hash_ek[SEED_BYTES];
    uint8_t K_theta[SHARED_SECRET_BYTES+SEED_BYTES];
    uint8_t theta[SEED_BYTES];
    hash_h(hash_ek, ek);
    hash_g(K_theta, hash_ek, m, salt);
    memcpy(theta, K_theta+SEED_BYTES, SEED_BYTES);

    ciphertext_pke_t c_pke = {0};
    hqc_pke_encrypt(&c_pke, ek, (uint64_t*)m, theta);

    uint64_t sw[4]; for(int k=0;k<4;k++){uint64_t w=0;for(int b=0;b<8;b++)w|=(uint64_t)seed_ek[8*k+b]<<(8*b);sw[k]=w;}
    uint64_t mw[2],saw[2]; for(int k=0;k<2;k++){uint64_t a=0,b2=0;for(int b=0;b<8;b++){a|=(uint64_t)m[8*k+b]<<(8*b);b2|=(uint64_t)salt[8*k+b]<<(8*b);}mw[k]=a;saw[k]=b2;}
    uint64_t kw[4]; for(int k=0;k<4;k++){uint64_t w=0;for(int b=0;b<8;b++)w|=(uint64_t)K_theta[8*k+b]<<(8*b);kw[k]=w;}
    du("ekseed",sw,4); du("eks",s,VEC_N_SIZE_64); du("ekm",mw,2); du("eksalt",saw,2);
    du("eku",c_pke.u,VEC_N_SIZE_64); du("ekv",c_pke.v,VEC_N1N2_SIZE_64); du("ekK",kw,4);
    printf("encaps vec: PK=%d VEC_N_SIZE_64=%d VEC_N1N2_SIZE_64=%d\n",PUBLIC_KEY_BYTES,VEC_N_SIZE_64,VEC_N1N2_SIZE_64);
    return 0;
}
