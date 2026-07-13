/* gen_decaps_vectors.c : KAT for hqc_decaps.
 * Build a synthetic (dk, ct) deterministically with PKE primitives, then call
 * the authoritative crypto_kem_dec() for the golden shared secret K. */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "api.h"
#include "parameters.h"
#include "symmetric.h"
#include "hqc.h"
#include "parsing.h"

static void du(const char*p,const uint64_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%016llx\n",(unsigned long long)v[i]);fclose(f);}
static uint64_t pk(const uint8_t*b,int off,int nb){uint64_t w=0;for(int j=0;j<nb;j++)w|=(uint64_t)b[off+j]<<(8*j);return w;}

int main(void){
    /* 1. keypair */
    uint8_t seed[SEED_BYTES];   for(int i=0;i<SEED_BYTES;i++) seed[i]=(uint8_t)(0x37*i+0x0d);
    uint8_t ek[PUBLIC_KEY_BYTES]={0}, dk_pke[64]={0};
    hqc_pke_keygen(ek, dk_pke, seed);
    uint8_t seed_dk[SEED_BYTES]; memcpy(seed_dk, dk_pke, SEED_BYTES);

    /* 2. synthetic sigma, m, salt */
    uint8_t sigma[PARAM_SECURITY_BYTES]; for(int i=0;i<PARAM_SECURITY_BYTES;i++) sigma[i]=(uint8_t)(0x5b*i+0x91);
    uint8_t m[PARAM_SECURITY_BYTES];     for(int i=0;i<PARAM_SECURITY_BYTES;i++) m[i]=(uint8_t)(0x2c*i+0x55);
    uint8_t salt[SALT_BYTES];            for(int i=0;i<SALT_BYTES;i++) salt[i]=(uint8_t)(0x71*i+0x13);

    /* 3. ciphertext via encrypt(ek, m, theta), theta = hash_g(hash_h(ek), m, salt) */
    uint8_t hash_ek[SEED_BYTES], K_theta[SHARED_SECRET_BYTES+SEED_BYTES], theta[SEED_BYTES];
    hash_h(hash_ek, ek);
    hash_g(K_theta, hash_ek, m, salt);
    memcpy(theta, K_theta+SEED_BYTES, SEED_BYTES);
    ciphertext_kem_t c_kem = {0};
    hqc_pke_encrypt(&c_kem.c_pke, ek, (uint64_t*)m, theta);
    memcpy(c_kem.salt, salt, SALT_BYTES);

    /* 4. serialize ct and dk_kem, then authoritative decaps */
    uint8_t ct[CIPHERTEXT_BYTES]={0};
    hqc_c_kem_to_string(ct, &c_kem);
    uint8_t dk_kem[CRYPTO_SECRETKEYBYTES]={0};
    memcpy(dk_kem, ek, PUBLIC_KEY_BYTES);
    memcpy(dk_kem+PUBLIC_KEY_BYTES, seed_dk, SEED_BYTES);
    memcpy(dk_kem+PUBLIC_KEY_BYTES+SEED_BYTES, sigma, PARAM_SECURITY_BYTES);
    uint8_t Kg[SHARED_SECRET_BYTES]={0};
    crypto_kem_dec(Kg, ct, dk_kem);

    /* 5. dump RTL inputs + golden K */
    uint64_t w4[4], w2[2], s[VEC_N_SIZE_64]={0}, uu[VEC_N_SIZE_64], vv[VEC_N1N2_SIZE_64];
    for(int k=0;k<4;k++) w4[k]=pk(ek,8*k,8);            du("dseedek",w4,4);
    for(int i=0;i<VEC_N_SIZE_64;i++){int nb=(8*i+8<=VEC_N_SIZE_BYTES)?8:(VEC_N_SIZE_BYTES-8*i); s[i]=nb>0?pk(ek,SEED_BYTES+8*i,nb):0;} du("ds",s,VEC_N_SIZE_64);
    for(int k=0;k<4;k++) w4[k]=pk(seed_dk,8*k,8);        du("dseeddk",w4,4);
    for(int k=0;k<2;k++) w2[k]=pk(sigma,8*k,8);          du("dsigma",w2,2);
    for(int i=0;i<VEC_N_SIZE_64;i++) uu[i]=c_kem.c_pke.u[i];   du("du",uu,VEC_N_SIZE_64);
    for(int i=0;i<VEC_N1N2_SIZE_64;i++) vv[i]=c_kem.c_pke.v[i]; du("dv",vv,VEC_N1N2_SIZE_64);
    for(int k=0;k<2;k++) w2[k]=pk(salt,8*k,8);           du("dsalt",w2,2);
    for(int k=0;k<4;k++) w4[k]=pk(Kg,8*k,8);             du("dK",w4,4);
    printf("decaps vec: SK=%d CT=%d K0=%02x%02x%02x%02x\n",CRYPTO_SECRETKEYBYTES,CIPHERTEXT_BYTES,Kg[0],Kg[1],Kg[2],Kg[3]);
    return 0;
}
