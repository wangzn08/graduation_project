/* KAT for hqc_pke_keygen (s=x+y*h) and hqc_pke_encrypt (u,v), via C primitives. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parameters.h"
extern void vect_mul(uint64_t*,const uint64_t*,const uint64_t*);
extern void vect_truncate(uint64_t*);
extern void vect_add(uint64_t*,const uint64_t*,const uint64_t*,uint32_t);
extern void code_encode(uint64_t*,const uint64_t*);

static uint64_t xs=0xabad1dea12345ULL;
static uint64_t rng(void){xs^=xs<<13;xs^=xs>>7;xs^=xs<<17;return xs;}
static void du(const char*p,const uint64_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%016llx\n",(unsigned long long)v[i]);fclose(f);}
static void db(const char*p,const uint8_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%02x\n",v[i]);fclose(f);}
static void mkidx(uint64_t*idx,uint64_t*dense,int wt){char*seen=calloc(PARAM_N,1);for(int i=0;i<wt;){uint32_t s=(uint32_t)(rng()%PARAM_N);if(seen[s])continue;seen[s]=1;idx[i]=s;dense[s>>6]|=(uint64_t)1<<(s&63);i++;}free(seen);}

int main(void){
    const int NW=VEC_N_SIZE_64, NW2=VEC_N1N2_SIZE_64;
    /* keygen: s = x + y*h */
    uint64_t y[NW],yi[PARAM_OMEGA],x[NW],h[NW],s[NW];
    memset(y,0,sizeof y); mkidx(yi,y,PARAM_OMEGA);
    for(int i=0;i<NW;i++){x[i]=rng();h[i]=rng();} x[NW-1]&=BITMASK(PARAM_N,64); h[NW-1]&=BITMASK(PARAM_N,64);
    vect_mul(s,y,h); vect_add(s,x,s,NW);
    du("kgy",yi,PARAM_OMEGA); du("kgx",x,NW); du("kgh",h,NW); du("kgs_pke",s,NW);

    /* encrypt: u=r1+r2*h2 ; v=code_encode(m)+truncate(r2*s2+e) */
    uint64_t r2[NW],r2i[PARAM_OMEGA_R],h2[NW],s2[NW],r1[NW],e[NW],u[NW],tmp[NW],cw[NW2],v[NW2];
    memset(r2,0,sizeof r2); mkidx(r2i,r2,PARAM_OMEGA_R);
    for(int i=0;i<NW;i++){h2[i]=rng();s2[i]=rng();r1[i]=rng();e[i]=rng();}
    h2[NW-1]&=BITMASK(PARAM_N,64); s2[NW-1]&=BITMASK(PARAM_N,64); r1[NW-1]&=BITMASK(PARAM_N,64); e[NW-1]&=BITMASK(PARAM_N,64);
    uint8_t m[PARAM_K]; for(int i=0;i<PARAM_K;i++)m[i]=(uint8_t)(0x35*i+0xa1);
    uint64_t m64[(PARAM_K+7)/8]={0}; memcpy(m64,m,PARAM_K);
    vect_mul(u,r2,h2); vect_add(u,r1,u,NW);
    vect_mul(tmp,r2,s2); vect_add(tmp,e,tmp,NW); vect_truncate(tmp);
    code_encode(cw,m64); vect_add(v,cw,tmp,NW2);
    du("enr2",r2i,PARAM_OMEGA_R); du("enh",h2,NW); du("ens",s2,NW); du("enr1",r1,NW); du("ene",e,NW);
    db("enm",m,PARAM_K); du("enu",u,NW); du("env",v,NW2);

    printf("kg/enc vectors: OMEGA=%d OMEGA_R=%d NW=%d NW2=%d\n",PARAM_OMEGA,PARAM_OMEGA_R,NW,NW2);
    return 0;
}
