// Independent Gao feasibility model; the linked HQC C reference is unmodified.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "reed_solomon.h"
#ifdef HQC_WB_ONLINE
#include "reed_muller.h"
#endif

enum { N=46, K=16, CAP=96 };
enum { INTERP, EEA, QUOTIENT, VERIFY, PHASES };
typedef struct { uint8_t c[CAP]; } poly;
static uint8_t ex[510], lg[256], points[N], weights[N], matrix[N][N];
static uint64_t products[PHASES], inverses[PHASES], max_products[PHASES];
static uint64_t max_inverses[PHASES], max_post_products;
static const char *phase_names[]={"interpolation","EEA","quotient","verification"};
static int phase=-1, rounds, max_rounds, div_steps, max_div_steps;
static uint32_t rng=0x63124616;
static uint32_t random32(void) {
    rng^=rng<<13; rng^=rng>>17; rng^=rng<<5; return rng;
}
static uint8_t mul(uint8_t a,uint8_t b) {
    if (phase>=0) products[phase]++;
    return a && b ? ex[lg[a]+lg[b]] : 0;
}
static uint8_t inv(uint8_t a) {
    if (!a) { fputs("inverse zero\n",stderr); exit(2); }
    if (phase>=0) inverses[phase]++;
    return ex[255-lg[a]];
}
static int degree(poly p) {
    for(int i=CAP-1;i>=0;i--) if(p.c[i]) return i;
    return -1;
}
static uint8_t eval(poly p,uint8_t a) {
    uint8_t y=0;
    for(int i=degree(p);i>=0;i--) y=mul(y,a)^p.c[i];
    return y;
}
static poly times(poly a,poly b) {
    poly r={{0}}; int da=degree(a), db=degree(b);
    if(da+db>=CAP) { fputs("polynomial overflow\n",stderr); exit(2); }
    for(int i=0;i<=da;i++) for(int j=0;j<=db;j++) r.c[i+j]^=mul(a.c[i],b.c[j]);
    return r;
}
static poly add(poly a,poly b) {
    for(int i=0;i<CAP;i++) a.c[i]^=b.c[i];
    return a;
}
static poly divide(poly a,poly b,poly *rem) {
    poly q={{0}}; int db=degree(b), da;
    if(db<0) { fputs("division zero\n",stderr); exit(2); }
    uint8_t reciprocal=inv(b.c[db]);
    while((da=degree(a))>=db) {
        int shift=da-db; uint8_t factor=mul(a.c[da],reciprocal);
        div_steps++;
        q.c[shift]=factor;
        for(int i=0;i<=db;i++) a.c[i+shift]^=mul(factor,b.c[i]);
    }
    *rem=a; return q;
}
static poly modulus;
static void init(void) {
    unsigned a=1;
    for(int i=0;i<255;i++) {
        ex[i]=(uint8_t)a; lg[a]=(uint8_t)i;
        a<<=1; if(a&256) a^=0x11d;
    }
    for(int i=255;i<510;i++) ex[i]=ex[i-255];
    modulus.c[0]=1;
    for(int j=0;j<N;j++) {
        points[j]=ex[j];
        poly factor={{0}}; factor.c[0]=points[j]; factor.c[1]=1;
        modulus=times(modulus,factor);
    }
    for(int j=0;j<N;j++) {
        poly factor={{0}}, rem;
        factor.c[0]=points[j]; factor.c[1]=1;
        poly q=divide(modulus,factor,&rem);
        if(degree(rem)>=0) exit(2);
        weights[j]=inv(mul(points[j],eval(q,points[j])));
        // Lagrange denominator cancels the inverse GRS column weight:
        // T(x)=sum_j received[j] * points[j] * G(x)/(x+points[j]).
        for(int k=0;k<N;k++) matrix[j][k]=mul(points[j],q.c[k]);
    }
}
static poly interpolate(const uint8_t *received) {
    poly t={{0}};
    for(int j=0;j<N;j++) for(int k=0;k<N;k++)
        t.c[k]^=mul(received[j],matrix[j][k]);
    return t;
}
static int decode(const uint8_t *received,uint8_t *message,int *distance) {
    phase=INTERP; poly t=interpolate(received);
    poly r0=modulus,r1=t,d0={{0}},d1={{0}}; d1.c[0]=1;
    phase=EEA;
    while(degree(r1)>=(N+K)/2) {
        poly rem, q=divide(r0,r1,&rem), d2=add(d0,times(q,d1));
        r0=r1; r1=rem; d0=d1; d1=d2; rounds++;
    }
    if(degree(d1)<0 || degree(d1)>15) { phase=-1; return 0; }
    phase=QUOTIENT;
    poly rem,f=divide(r1,d1,&rem);
    if(degree(rem)>=0 || degree(f)>=K) { phase=-1; return 0; }
    phase=VERIFY; *distance=0;
    for(int j=0;j<N;j++) {
        uint8_t c=mul(weights[j],eval(f,points[j]));
        *distance+=c!=received[j];
        if(j>=N-K) message[j-(N-K)]=c;
    }
    phase=-1; return *distance<=15;
}
static void encode(const uint8_t *message,uint8_t *codeword) {
    uint64_t m[2],c[6]={0};
    memcpy(m,message,16); reed_solomon_encode(c,m); memcpy(codeword,c,N);
}
#ifdef HQC_GAO_SCHEDULE
#include "rs_gao_schedule.h"
#endif
#ifdef HQC_GAO_ALGEBRA
#include "rs_gao_algebra_screen.h"
#endif
#ifdef HQC_WB_ONLINE
#include "rs_wb_online_screen.h"
#include "rs_wb_reencoded_screen.h"
#ifdef HQC_WB_RETIRE_SCHEDULE
#include "rs_wb_retire_schedule.h"
#endif
#endif
int main(void) {
    init();
#ifdef HQC_GAO_SCHEDULE
    sched_negative_tests();
#endif
#ifdef HQC_GAO_PUBLIC_WINDOW
    sched_degree_envelope_test();
#endif
    for(int bit=0;bit<128;bit++) {
        uint8_t m[K]={0},c[N]; m[bit/8]=1u<<(bit%8); encode(m,c);
        poly t=interpolate(c);
        if(degree(t)>=K) { fprintf(stderr,"GRS basis mapping FAIL %d\n",bit); return 1; }
        for(int j=0;j<N;j++) if(mul(weights[j],eval(t,points[j]))!=c[j]) return 1;
    }
    unsigned correctable=0,rejected=0,accepted_beyond=0,raw_differences=0;
    for(int test=0;test<4900;test++) {
        uint8_t m[K],c[N],r[N],decoded[K]={0},reference[K],refcode[N],other[K];
        int w=test<4700 ? test%47 : -1, distance=-1;
        for(int j=0;j<K;j++) m[j]=(uint8_t)random32();
        if(test==0) memset(m,0,sizeof m);
        encode(m,c); memcpy(r,c,N);
        if(w>=0) {
            uint8_t used[N]={0};
            for(int j=0;j<w;j++) {
                unsigned pos; do pos=random32()%N; while(used[pos]);
                used[pos]=1; uint8_t error; do error=(uint8_t)random32(); while(!error);
                r[pos]^=error;
            }
        } else for(int j=0;j<N;j++) r[j]=(uint8_t)random32();
        if(test>=4800) {
            uint8_t othercode[N]; int changed=0;
            memcpy(other,m,K); other[test%K]^=1; encode(other,othercode);
            memcpy(r,othercode,N);
            for(int j=0;j<N && changed<15;j++) if(c[j]!=othercode[j]) {
                r[j]=c[j]; changed++;
            }
            if(changed!=15) return 1;
        }
        memset(products,0,sizeof products); memset(inverses,0,sizeof inverses);
        rounds=div_steps=0;
        int ok=decode(r,decoded,&distance);
        if(test>=4800 && (!ok || memcmp(decoded,other,K))) {
            fprintf(stderr,"near-alternate-codeword FAIL case=%d\n",test); return 1;
        }
        uint64_t post=0;
        for(int p=INTERP;p<PHASES;p++) {
            if(products[p]>max_products[p]) max_products[p]=products[p];
            if(inverses[p]>max_inverses[p]) max_inverses[p]=inverses[p];
            if(p!=INTERP) post+=products[p];
        }
        if(post>max_post_products) max_post_products=post;
        if(rounds>max_rounds) max_rounds=rounds;
        if(div_steps>max_div_steps) max_div_steps=div_steps;
        uint64_t rc[6]={0},rm[2]={0};
        memcpy(rc,r,N); reed_solomon_decode(rm,rc); memcpy(reference,rm,K);
        encode(reference,refcode);
        int refdistance=0;
        for(int j=0;j<N;j++) refdistance+=r[j]!=refcode[j];
        if(w>=0 && w<=15) {
            if(!ok || memcmp(m,decoded,K) || memcmp(reference,decoded,K)) {
                fprintf(stderr,"correctable FAIL case=%d weight=%d\n",test,w); return 1;
            }
            correctable++;
        } else if(ok) accepted_beyond++; else rejected++;
        if((ok && memcmp(reference,decoded,K)) || (!ok && refdistance<=15)) {
            fprintf(stderr,"bounded-decoding disagreement case=%d\n",test); return 1;
        }
        if(memcmp(reference,decoded,K)) raw_differences++;
#ifdef HQC_WB_ONLINE
        wb_compare(r,decoded,ok);
        re_compare(r,decoded,ok);
#ifdef HQC_WB_RETIRE_SCHEDULE
        wp_compare(r,decoded,ok);
#endif
#endif
#ifdef HQC_GAO_ALGEBRA
        screen_compare(r,decoded,ok);
#endif
#ifdef HQC_GAO_SCHEDULE
        for(int mode=0;mode<2;mode++) for(int lanes=4;lanes<=8;lanes+=4) for(int g=0;g<6;g++) {
            const int gaps[]={8,13,16,18,19,20};
            sched_result sr; uint8_t sm[K]={0};
            int sok=scheduled_decode(r,sm,lanes,gaps[g],mode,&sr);
            if(sok!=ok || (ok && memcmp(sm,decoded,K))) {
                fprintf(stderr,"scheduled differential FAIL case=%d lanes=%d gap=%d\n",test,lanes,gaps[g]);
                return 1;
            }
            static int min_post[2][2][6],max_post[2][2][6],max_queue[2][2][6];
            int index=lanes/4-1,post=sr.end-sr.last_input;
            if(test==0) min_post[mode][index][g]=max_post[mode][index][g]=post;
            if(post<min_post[mode][index][g]) min_post[mode][index][g]=post;
            if(post>max_post[mode][index][g]) max_post[mode][index][g]=post;
            if(sr.queued>max_queue[mode][index][g]) max_queue[mode][index][g]=sr.queued;
            if(min_post[mode][index][g]!=max_post[mode][index][g]) sched_fail("variable completion latency");
            if(test==4899)
                printf("SCHEDULE mode=%s lanes=%d arrival_gap=%d post_last=%d queued=%d ALL 4900 PASSED\n",
                       mode ? "retire" : "scan",lanes,gaps[g],post,max_queue[mode][index][g]);
            if(test==4899 && g==1)
                printf("STAGES mode=%s lanes=%d tail=%d EEA=%d copy=%d quotient=%d verification=%d\n",mode ? "retire" : "scan",lanes,
                       sr.stage[0]-sr.last_input,sr.stage[1]-sr.stage[0],sr.stage[2]-sr.stage[1],
                       sr.stage[3]-sr.stage[2],sr.stage[4]-sr.stage[3]);
        }
#endif
    }
    puts("GAO MODEL: 128/128 C encoder basis mappings PASSED");
    printf("GAO MODEL: 4900 cases PASSED correctable=%u rejected=%u accepted_beyond=%u raw_message_differences=%u\n",
           correctable,rejected,accepted_beyond,raw_differences);
    printf("MAX EEA rounds=%d polynomial division steps=%d\n",max_rounds,max_div_steps);
    for(int p=INTERP;p<PHASES;p++)
        printf("PHASE %s maximum GF products=%llu inverses=%llu\n",phase_names[p],
               (unsigned long long)max_products[p],(unsigned long long)max_inverses[p]);
    printf("MAX JOINT POST-INTERPOLATION GF PRODUCTS=%llu\n",(unsigned long long)max_post_products);
    puts("Rejected-message comparison uses an invalid/zero placeholder; it is not a valid message disagreement");
    puts("MODEL ONLY: variable-time software, not a constant-time RTL cycle estimate");
#ifdef HQC_GAO_ALGEBRA
    if(screen_report()) return 1;
#endif
#ifdef HQC_WB_ONLINE
    wb_report();
    re_report();
    re_export_codec_vectors();
#ifdef HQC_WB_RETIRE_SCHEDULE
    wp_report();
#endif
#endif
    return 0;
}
