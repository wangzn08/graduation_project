/* gen_sha3_vectors.c : SHA3-256/512 KAT via the C reference (multi-block msg). */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include "fips202.h"
#define MLEN 200
static void db(const char*p,const uint8_t*v,int n){char fn[256];snprintf(fn,sizeof fn,"../../tb/vectors/%s.mem",p);FILE*f=fopen(fn,"w");for(int i=0;i<n;i++)fprintf(f,"%02x\n",v[i]);fclose(f);}
int main(void){
    uint8_t msg[MLEN], d256[32], d512[64];
    for(int i=0;i<MLEN;i++) msg[i]=(uint8_t)(0x3b*i+0x11);
    sha3_256(d256,msg,MLEN);
    sha3_512(d512,msg,MLEN);
    db("sha3msg",msg,MLEN); db("sha3d256",d256,32); db("sha3d512",d512,64);
    printf("SHA3 vectors: msglen=%d -> sha3msg/d256/d512.mem\n",MLEN);
    return 0;
}
