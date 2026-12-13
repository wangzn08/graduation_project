// Software-only error/erasure oracle: punctured GRS Gao reconstruction.
// Erased coordinates never enter interpolation or distance validation.
#include "gf.h"
typedef struct { uint8_t c[64]; } er_poly;
static uint8_t er_points[46],er_inv_weights[46];
static uint8_t er_mul(uint8_t a,uint8_t b) {
    return a && b ? (uint8_t)gf_exp[(gf_log[a]+gf_log[b])%255] : 0;
}
static uint8_t er_inv(uint8_t a) {
    if(!a) { fputs("erasure inverse zero\n",stderr); exit(2); }
    return (uint8_t)gf_exp[255-gf_log[a]];
}
static int er_degree(er_poly a) {
    for(int i=63;i>=0;i--) if(a.c[i]) return i;
    return -1;
}
static uint8_t er_eval(er_poly a,uint8_t x) {
    uint8_t v=0;
    for(int i=er_degree(a);i>=0;i--) v=er_mul(v,x)^a.c[i];
    return v;
}
static er_poly er_times(er_poly a,er_poly b) {
    er_poly r={{0}}; int da=er_degree(a),db=er_degree(b);
    if(da+db>=64) exit(2);
    for(int i=0;i<=da;i++) for(int j=0;j<=db;j++) r.c[i+j]^=er_mul(a.c[i],b.c[j]);
    return r;
}
static er_poly er_divide(er_poly a,er_poly b,er_poly *rem) {
    er_poly q={{0}}; int da,db=er_degree(b);
    if(db<0) exit(2);
    uint8_t reciprocal=er_inv(b.c[db]);
    while((da=er_degree(a))>=db) {
        int offset=da-db; uint8_t factor=er_mul(a.c[da],reciprocal);
        q.c[offset]=factor;
        for(int i=0;i<=db;i++) a.c[i+offset]^=er_mul(factor,b.c[i]);
    }
    *rem=a; return q;
}
static void er_init(void) {
    for(int j=0;j<46;j++) er_points[j]=(uint8_t)gf_exp[j];
    for(int j=0;j<46;j++) {
        uint8_t product=er_points[j];
        for(int k=0;k<46;k++) if(k!=j) product=er_mul(product,er_points[j]^er_points[k]);
        er_inv_weights[j]=product;
    }
}
static int er_decode(const uint8_t *received,const uint8_t *erased,uint8_t *message) {
    er_poly g={{0}},t={{0}}; int n=0; g.c[0]=1;
    for(int j=0;j<46;j++) if(!erased[j]) {
        er_poly factor={{0}}; factor.c[0]=er_points[j]; factor.c[1]=1;
        g=er_times(g,factor); n++;
    }
    if(n<16) return 0;
    for(int j=0;j<46;j++) if(!erased[j]) {
        er_poly factor={{0}},rem;
        factor.c[0]=er_points[j]; factor.c[1]=1;
        er_poly q=er_divide(g,factor,&rem);
        if(er_degree(rem)>=0) exit(2);
        uint8_t scale=er_mul(er_mul(received[j],er_inv_weights[j]),er_inv(er_eval(q,er_points[j])));
        for(int k=0;k<n;k++) t.c[k]^=er_mul(scale,q.c[k]);
    }
    int capacity=(n-16)/2;
    er_poly r0=g,r1=t,d0={{0}},d1={{0}}; d1.c[0]=1;
    while(er_degree(r1)>=16+capacity) {
        er_poly rem,q=er_divide(r0,r1,&rem),next=er_times(q,d1);
        for(int k=0;k<64;k++) next.c[k]^=d0.c[k];
        r0=r1; r1=rem; d0=d1; d1=next;
    }
    if(er_degree(d1)<0 || er_degree(d1)>capacity) return 0;
    er_poly rem,f=er_divide(r1,d1,&rem);
    if(er_degree(rem)>=0 || er_degree(f)>=16) return 0;
    int distance=0;
    for(int j=0;j<46;j++) {
        uint8_t value=er_mul(er_eval(f,er_points[j]),er_inv(er_inv_weights[j]));
        if(!erased[j]) distance+=value!=received[j];
        if(j>=30) message[j-30]=value;
    }
    return distance<=capacity;
}
