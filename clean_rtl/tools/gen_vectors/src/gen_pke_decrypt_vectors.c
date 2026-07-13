/*
 * gen_pke_decrypt_vectors.c : KAT for hqc_pke_decrypt, built from C primitives
 * (vect_mul, vect_truncate, vect_add, code_encode/decode) so the RTL composition
 * (multiplier + concatenated-code decode) is checked end-to-end.
 *   y idx (OMEGA), u (VEC_N_SIZE_64 words), v (VEC_N1N2_SIZE_64 words), m_exp (K)
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parameters.h"

extern void vect_mul(uint64_t *o, const uint64_t *a, const uint64_t *b);
extern void vect_truncate(uint64_t *v);
extern void vect_add(uint64_t *o, const uint64_t *a, const uint64_t *b, uint32_t size);
extern void code_encode(uint64_t *em, const uint64_t *m);
extern void code_decode(uint64_t *m, const uint64_t *em);

static uint64_t xs=0xc0ffee123456789ULL;
static uint64_t rng(void){xs^=xs<<13;xs^=xs>>7;xs^=xs<<17;return xs;}
static void du64(const char*p,const uint64_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%016llx\n",(unsigned long long)v[i]);fclose(f);}
static void db(const char*p,const uint8_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%02x\n",v[i]);fclose(f);}

int main(void){
    const int NW = VEC_N_SIZE_64, NW2 = VEC_N1N2_SIZE_64;
    uint64_t y[NW], u[NW], t[NW], cw[NW2], v[NW2];
    uint64_t idx[PARAM_OMEGA]; uint8_t *seen=calloc(PARAM_N,1);
    memset(y,0,sizeof y);
    for(int i=0;i<PARAM_OMEGA;){uint32_t s=(uint32_t)(rng()%PARAM_N);if(seen[s])continue;seen[s]=1;idx[i]=s;y[s>>6]|=(uint64_t)1<<(s&63);i++;}
    free(seen);
    for(int i=0;i<NW;i++) u[i]=rng(); u[NW-1]&=BITMASK(PARAM_N,64);

    vect_mul(t,y,u); vect_truncate(t);                 /* t = truncate(y*u) */

    uint8_t m0[PARAM_K]; for(int i=0;i<PARAM_K;i++) m0[i]=(uint8_t)(0x77*i+0x19);
    uint64_t m064[(PARAM_K+7)/8]={0}; memcpy(m064,m0,PARAM_K);
    code_encode(cw,m064);
    /* correctable errors */
    uint8_t*cb=(uint8_t*)cw;
    for(int blk=0;blk<PARAM_N1;blk++){for(int e=0;e<10;e++){int bit=blk*PARAM_N2+((37*e+11)%128);cb[bit>>3]^=(uint8_t)(1u<<(bit&7));}}
    vect_add(v,cw,t,NW2);                              /* v = cw ^ t */

    uint64_t mexp64[(PARAM_K+7)/8]={0}; uint8_t mexp[PARAM_K];
    code_decode(mexp64,cw);                            /* expected = code_decode(cw) */
    memcpy(mexp,mexp64,PARAM_K);

    uint64_t idxw[PARAM_OMEGA]; for(int i=0;i<PARAM_OMEGA;i++) idxw[i]=idx[i];
    du64("pkdy",idxw,PARAM_OMEGA); du64("pkdu",u,NW); du64("pkdv",v,NW2); db("pkdm",mexp,PARAM_K);
    printf("pke_decrypt vec: OMEGA=%d NW=%d NW2=%d  decode(cw)==m0? %s\n",
           PARAM_OMEGA,NW,NW2, memcmp(mexp,m0,PARAM_K)==0?"YES":"NO");
    return 0;
}
