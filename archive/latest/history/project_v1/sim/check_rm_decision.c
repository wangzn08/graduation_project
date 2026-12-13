// Exact decision-only terminal model versus the full 128-bin transform.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static uint32_t rng = 0x63120128;
static uint32_t next(void) {
    rng ^= rng << 13; rng ^= rng >> 17; rng ^= rng << 5;
    return rng;
}
static void step(int *v, int n) {
    int tmp[128];
    for (int i=0; i<n/2; ++i) {
        tmp[i]=v[2*i]+v[2*i+1];
        tmp[i+n/2]=v[2*i]-v[2*i+1];
    }
    for (int i=0; i<n; ++i) v[i]=tmp[i];
}
static int full(const int *in) {
    int v[128], best=-1, result=0;
    for (int i=0; i<128; ++i) v[i]=in[i];
    for (int s=0; s<7; ++s) step(v,128);
    v[0]-=192;
    for (int i=0; i<128; ++i) if (abs(v[i])>best) {
        best=abs(v[i]); result=i | ((v[i]>0)<<7);
    }
    return result;
}
static int decision(const int *in, int terminal) {
    int v[128], best=-1, result=0;
    const int size=1<<terminal, groups=128/size;
    for (int i=0; i<128; ++i) v[i]=in[i];
    for (int s=0; s<7-terminal; ++s) step(v,128);
    for (int g=0; g<groups; ++g) {
        int tile[8];
        for (int k=0; k<size; ++k) tile[k]=v[g*size+k]-(g==0 ? 192/size : 0);
        for (int s=0; s<terminal-1; ++s) step(tile,size);
        for (int k=0; k<size/2; ++k) {
            int a=tile[2*k], b=tile[2*k+1];
            int branch=a!=0 && b!=0 && ((a<0)!=(b<0));
            int pos=g+(k+branch*size/2)*groups;
            int score=abs(a)+abs(b), sign=a!=0 ? a>0 : b>0;
            if (score>best || (score==best && pos<(result&127))) {
                best=score; result=pos|(sign<<7);
            }
        }
    }
    return result;
}
int main(void) {
    for (int test=0; test<100000; ++test) {
        int v[128];
        for (int i=0; i<128; ++i) {
            uint32_t r=next();
            v[i]=(r&1)+((r>>1)&1)+((r>>2)&1);
            if (test<4) v[i]=test;
        }
        int expected=full(v);
        for (int t=1; t<=3; ++t) if (decision(v,t)!=expected) {
            fprintf(stderr,"FAIL case=%d terminal=%d\n",test,t);
            return 1;
        }
    }
    puts("RM DECISION MODEL: 100000 states x 3 terminal kernels PASSED");
    return 0;
}
