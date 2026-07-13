/*
 * gen_code_vectors.c : KAT for the concatenated code (C code_encode/code_decode).
 *   codemsg_<N2>.mem (K bytes)  codeem_<N2>.mem  (VEC_N1N2_SIZE_64 u64)  -- encode
 *   codedem_<N2>.mem (errored)  codedmsg_<N2>.mem (K bytes decoded)      -- decode
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parameters.h"

extern void code_encode(uint64_t *em, const uint64_t *m);
extern void code_decode(uint64_t *m, const uint64_t *em);

#define EM64 VEC_N1N2_SIZE_64

static void du64(const char*p,const uint64_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s_%d.mem",p,PARAM_N2);FILE*f=fopen(fn,"w");if(!f){perror(fn);exit(1);}for(int i=0;i<n;i++)fprintf(f,"%016llx\n",(unsigned long long)v[i]);fclose(f);}
static void db(const char*p,const uint8_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s_%d.mem",p,PARAM_N2);FILE*f=fopen(fn,"w");if(!f){perror(fn);exit(1);}for(int i=0;i<n;i++)fprintf(f,"%02x\n",v[i]);fclose(f);}

int main(void){
    uint8_t  msg_b[PARAM_K];
    uint64_t msg64[(PARAM_K+7)/8]={0};
    uint64_t em64[EM64]={0};
    for(int i=0;i<PARAM_K;i++) msg_b[i]=(uint8_t)(0xb1*i+0x27);
    memcpy(msg64,msg_b,PARAM_K);
    code_encode(em64,msg64);
    db("codemsg",msg_b,PARAM_K);
    du64("codeem",em64,EM64);

    /* errors: 10 bits/block (RM corrects) + fully corrupt 6 blocks (-> <=6 RS symbol errors) */
    uint8_t *eb=(uint8_t*)em64;
    for(int blk=0;blk<PARAM_N1;blk++){
        for(int e=0;e<10;e++){int bit=blk*PARAM_N2+((37*e+11)%128); eb[bit>>3]^=(uint8_t)(1u<<(bit&7));}
        if(blk<6){ for(int bit=blk*PARAM_N2; bit<blk*PARAM_N2+128; bit++) eb[bit>>3]^=(uint8_t)(1u<<(bit&7)); }
    }
    uint64_t dm64[(PARAM_K+7)/8]={0}; uint8_t dm_b[PARAM_K];
    code_decode(dm64,em64);
    memcpy(dm_b,dm64,PARAM_K);
    du64("codedem",em64,EM64);
    db("codedmsg",dm_b,PARAM_K);

    int ok=(memcmp(dm_b,msg_b,PARAM_K)==0);
    printf("code vectors N1=%d K=%d N2=%d : decode(errored)==orig? %s\n",PARAM_N1,PARAM_K,PARAM_N2,ok?"YES":"NO");
    return 0;
}
