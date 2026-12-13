// Research screen: exact partial-RM certificates on real HQC residuals.
// Includes a software erasure oracle, not a hardware decoder or DFR proof.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "hqc.h"
#include "symmetric.h"
#include "vector.h"
#include "gf2x.h"
#include "code.h"
#include "reed_solomon.h"
#include "reed_muller.h"
#include "rm_erasure_rs_model.h"

typedef struct {
    uint64_t symbols,certified,errors,guaranteed,frames;
    uint64_t rs_trials,rs_recovered,rs_wrong;
    unsigned max_s,max_metric;
} stats;
static stats totals[2][6][33];
static uint64_t joint_counts[2][6][33][47][47];
static unsigned baseline_failures[2];
static uint32_t random_state=0x12846384;
static uint32_t next_random(void) {
    random_state^=random_state<<13; random_state^=random_state>>17;
    random_state^=random_state<<5; return random_state;
}
static unsigned bit_at(const uint64_t *v,int bit) { return (v[bit/64]>>(bit%64))&1; }
static void step(int *v,int n) {
    int t[128];
    for(int i=0;i<n/2;i++) { t[i]=v[2*i]+v[2*i+1]; t[i+n/2]=v[2*i]-v[2*i+1]; }
    memcpy(v,t,(size_t)n*sizeof(int));
}
static int selected_budget(int k,int groups) { return (k&(k-1))==0 || k==groups; }
static int better(int score,int pos,int best,int best_pos) {
    return score>best || (score==best && pos<best_pos);
}
static void erasure_oracle_tests(void) {
    uint32_t saved=random_state; unsigned count=0;
    for(int s=0;s<=30;s++) for(int e=0;2*e+s<=30;e++) for(int rep=0;rep<4;rep++) {
        uint64_t m[2],cw[VEC_N1_SIZE_64]={0}; uint8_t r[46],mask[46]={0},out[16];
        for(int j=0;j<2;j++) m[j]=((uint64_t)next_random()<<32)|next_random();
        reed_solomon_encode(cw,m); memcpy(r,cw,46);
        for(int j=0;j<s;j++) {
            int pos; do pos=(int)(next_random()%46); while(mask[pos]);
            mask[pos]=1; r[pos]=(uint8_t)next_random();
        }
        uint8_t used[46]; memcpy(used,mask,46);
        for(int j=0;j<e;j++) {
            int pos; do pos=(int)(next_random()%46); while(used[pos]);
            used[pos]=1; uint8_t error; do error=(uint8_t)next_random(); while(!error);
            r[pos]^=error;
        }
        if(!er_decode(r,mask,out) || memcmp(out,m,16)) {
            fprintf(stderr,"error-erasure oracle FAIL s=%d e=%d\n",s,e); exit(1);
        }
        count++;
    }
    random_state=saved;
    printf("ERROR ERASURE ORACLE: %u guaranteed-radius cases PASSED\n",count);
}
static void partial_symbol(const int *counts,int p,int oracle,int truth,
                           int *erasures,int *errors) {
    int v[128],bound[32],used[32]={0};
    int groups=1<<p,size=128/groups,best=-1,best_pos=0,best_value=0;
    memcpy(v,counts,sizeof v);
    for(int s=0;s<p;s++) step(v,128);
    for(int i=0;i<size;i++) v[i]-=192/size;
    for(int g=0;g<groups;g++) {
        bound[g]=0;
        for(int k=0;k<size;k++) bound[g]+=abs(v[g*size+k]);
    }
    int weight=0,wrong_upper=0;
    for(int i=0;i<128;i++) {
        unsigned x=(unsigned)i&((unsigned)truth&127u); int parity=0;
        while(x) { parity^=(int)(x&1); x>>=1; }
        int bit=parity^((truth>>7)&1);
        weight+=bit ? 3-counts[i] : counts[i];
    }
    for(int g=0;g<groups;g++)
        if(g!=(truth&127)%groups && bound[g]>wrong_upper) wrong_upper=bound[g];
    if(wrong_upper>weight) { fputs("wrong-group noise bound violation\n",stderr); exit(1); }
    for(int budget=1;budget<=groups;budget++) {
        int top=-1,second=-1;
        // Fixed-length top-two scan; the cost model charges two comparisons
        // per group and does not treat selection as a free software sort.
        for(int g=0;g<groups;g++) if(!used[g]) {
            if(top<0 || better(bound[g],g,bound[top],top)) { second=top; top=g; }
            else if(second<0 || better(bound[g],g,bound[second],second)) second=g;
        }
        used[top]=1;
        int tile[64]; memcpy(tile,v+top*size,(size_t)size*sizeof(int));
        for(int s=0;s<7-p;s++) step(tile,size);
        for(int k=0;k<size;k++) {
            int pos=top+k*groups,score=abs(tile[k]);
            if(better(score,pos,best,best_pos)) {
                best=score; best_pos=pos; best_value=tile[k];
            }
        }
        int certified=second<0 || best>bound[second] ||
                      (best==bound[second] && best_pos<second);
        int symbol=best_pos|((best_value>0)<<7);
        if(!certified && wrong_upper+weight<192) {
            fputs("erasure necessary-condition violation\n",stderr); exit(1);
        }
        if(budget==1 && weight<=95 && (!certified || symbol!=truth)) {
            fputs("unique-radius certificate violation\n",stderr); exit(1);
        }
        if(certified && symbol!=oracle) {
            fprintf(stderr,"certificate FAIL prefix=%d budget=%d got=%d expected=%d\n",
                    p,budget,symbol,oracle); exit(1);
        }
        if(budget==groups && !certified) exit(1);
        erasures[budget]=!certified;
        errors[budget]=certified && symbol!=truth;
    }
}
static void inspect(int dataset,const uint64_t *received,const uint8_t *true_rs) {
    uint64_t decoded[VEC_N1_SIZE_64]={0};
    int s_count[6][33]={{0}},e_count[6][33]={{0}};
    uint8_t erase_masks[6][46]={{0}};
    reed_muller_decode(decoded,received);
    uint64_t full_message[2]={0};
    reed_solomon_decode(full_message,decoded);
    baseline_failures[dataset]+=memcmp(full_message,true_rs+30,16)!=0;
    const uint8_t *oracle=(const uint8_t *)decoded;
    for(int symbol=0;symbol<46;symbol++) {
        int counts[128];
        for(int i=0;i<128;i++) {
            counts[i]=0;
            for(int copy=0;copy<3;copy++) counts[i]+=bit_at(received,384*symbol+128*copy+i);
        }
        for(int p=1;p<=5;p++) {
            int ss[33]={0},ee[33]={0};
            partial_symbol(counts,p,oracle[symbol],true_rs[symbol],ss,ee);
            erase_masks[p][symbol]=(uint8_t)ss[1];
            for(int k=1;k<=(1<<p);k++) if(selected_budget(k,1<<p)) {
                s_count[p][k]+=ss[k]; e_count[p][k]+=ee[k];
            }
        }
    }
    for(int p=1;p<=5;p++) for(int k=1;k<=(1<<p);k++) if(selected_budget(k,1<<p)) {
        stats *t=&totals[dataset][p][k];
        t->symbols+=46; t->certified+=46-s_count[p][k]; t->errors+=e_count[p][k];
        t->frames++; t->guaranteed+=2*e_count[p][k]+s_count[p][k]<=30;
        unsigned metric=2*e_count[p][k]+s_count[p][k];
        joint_counts[dataset][p][k][e_count[p][k]][s_count[p][k]]++;
        if(metric>t->max_metric) t->max_metric=metric;
        if((unsigned)s_count[p][k]>t->max_s) t->max_s=(unsigned)s_count[p][k];
        if(k==1 && p<=4) {
            uint8_t input[46],recovered[16]={0};
            for(int j=0;j<46;j++) input[j]=erase_masks[p][j] ? 0 : oracle[j];
            int ok=er_decode(input,erase_masks[p],recovered);
            int matches=ok && memcmp(recovered,true_rs+30,16)==0;
            t->rs_trials++; t->rs_recovered+=matches; t->rs_wrong+=ok && !matches;
            if(metric<=30 && !matches) { fputs("erasure recovery guarantee violation\n",stderr); exit(1); }
        }
    }
}
static void certificate_edge_tests(void) {
    uint32_t saved=random_state;
    for(int test=0;test<96;test++) {
        uint64_t a[VEC_N1_SIZE_64]={0},b[VEC_N1_SIZE_64]={0};
        uint64_t left[VEC_N1N2_SIZE_64]={0},right[VEC_N1N2_SIZE_64]={0};
        uint64_t oracle[VEC_N1_SIZE_64]={0};
        for(int j=0;j<46;j++) {
            ((uint8_t *)a)[j]=(uint8_t)(test+j*7);
            ((uint8_t *)b)[j]=((uint8_t *)a)[j]^(uint8_t)(test+1);
        }
        reed_muller_encode(left,a); reed_muller_encode(right,b);
        for(int j=0;j<46;j++) {
            int different=0,changed=0;
            for(int i=0;i<384;i++) different+=bit_at(left,384*j+i)!=bit_at(right,384*j+i);
            for(int i=0;i<384;i++) if(bit_at(left,384*j+i)!=bit_at(right,384*j+i) && changed<different/2) {
                int bit=384*j+i; left[bit/64]^=UINT64_C(1)<<(bit%64); changed++;
            }
        }
        if(test>=32 && test<64) for(size_t i=0;i<VEC_N1N2_SIZE_64;i++)
            left[i]=((uint64_t)next_random()<<32)|next_random();
        if(test==32) memset(left,0,sizeof left);
        if(test==33) memset(left,255,sizeof left);
        if(test>=64) {
            reed_muller_encode(left,a);
            for(int j=0;j<46;j++) for(int e=0;e<95;e++) {
                int bit=384*j+(e*73+j+test)%384;
                left[bit/64]^=UINT64_C(1)<<(bit%64);
            }
        }
        reed_muller_decode(oracle,left);
        for(int j=0;j<46;j++) {
            int counts[128],ss[33],ee[33];
            for(int i=0;i<128;i++) {
                counts[i]=0;
                for(int copy=0;copy<3;copy++) counts[i]+=bit_at(left,384*j+128*copy+i);
            }
            for(int p=1;p<=5;p++)
                partial_symbol(counts,p,((uint8_t *)oracle)[j],((uint8_t *)a)[j],ss,ee);
        }
    }
    random_state=saved;
}
int main(int argc,char **argv) {
    if(argc!=4) { fprintf(stderr,"usage: %s CASES OUTPUT.csv JOINT.csv\n",argv[0]); return 2; }
    int cases=atoi(argv[1]); if(cases<1 || cases>100000) return 2;
    er_init();
    erasure_oracle_tests();
    certificate_edge_tests();
    uint64_t noise_ones=0;
    for(int test=0;test<cases;test++) {
        uint8_t seed[SEED_BYTES],salt[SALT_BYTES],ek[PUBLIC_KEY_BYTES]={0},dk[64]={0};
        uint64_t m[2],rs[VEC_N1_SIZE_64]={0},encoded[VEC_N1N2_SIZE_64]={0};
        uint64_t y[VEC_N_SIZE_64]={0},product[VEC_N_SIZE_64]={0};
        uint64_t residual[VEC_N1N2_SIZE_64]={0},iid[VEC_N1N2_SIZE_64]={0};
        uint8_t hash[SEED_BYTES],kt[SHARED_SECRET_BYTES+SEED_BYTES];
        ciphertext_pke_t ct={0};
        for(size_t j=0;j<sizeof seed;j++) seed[j]=(uint8_t)next_random();
        for(size_t j=0;j<sizeof salt;j++) salt[j]=(uint8_t)next_random();
        for(int j=0;j<2;j++) m[j]=((uint64_t)next_random()<<32)|next_random();
        hqc_pke_keygen(ek,dk,seed);
        hash_h(hash,ek); hash_g(kt,hash,(const uint8_t *)m,salt);
        hqc_pke_encrypt(&ct,ek,m,kt+SHARED_SECRET_BYTES);
        hqc_dk_pke_from_string(y,dk); vect_mul(product,y,ct.u); vect_truncate(product);
        vect_add(residual,ct.v,product,VEC_N1N2_SIZE_64);
        code_encode(encoded,m); reed_solomon_encode(rs,m);
        unsigned weight=0;
        for(int bit=0;bit<17664;bit++) weight+=bit_at(residual,bit)!=bit_at(encoded,bit);
        noise_ones+=weight;
        memcpy(iid,encoded,sizeof iid);
        for(int bit=0;bit<17664;bit++)
            if((uint64_t)next_random()*17664 < ((uint64_t)weight<<32))
                iid[bit/64]^=UINT64_C(1)<<(bit%64);
        inspect(0,residual,(const uint8_t *)rs);
        inspect(1,iid,(const uint8_t *)rs);
    }
    FILE *f=fopen(argv[2],"w"); if(!f) { perror(argv[2]); return 2; }
    FILE *joint=fopen(argv[3],"w"); if(!joint) { perror(argv[3]); fclose(f); return 2; }
    fputs("dataset,prefix,budget,errors,erasures,metric_2e_plus_s,frames\n",joint);
    fputs("dataset,prefix,budget,groups,symbols,certified,erasures,certified_errors,guaranteed_frames,frames,max_erasures,max_2e_plus_s,integer_adds,absolute_values,key_comparisons,rs_trials,rs_recovered,rs_wrong\n",f);
    for(int d=0;d<2;d++) for(int p=1;p<=5;p++)
        for(int k=1;k<=(1<<p);k++) if(selected_budget(k,1<<p)) {
            stats t=totals[d][p][k]; int groups=1<<p,size=128/groups;
            int adds=128*p+(7-p)*size*k+(128-groups)+size;
            int abss=128+size*k,cmps=2*groups*k+size*k+1;
            if(k==groups) { adds=897; abss=128; cmps=128; }
            fprintf(f,"%s,%d,%d,%d,%llu,%llu,%llu,%llu,%llu,%llu,%u,%u,%d,%d,%d,%llu,%llu,%llu\n",
                d ? "iid_matched_p" : "hqc_residual",p,k,groups,
                (unsigned long long)t.symbols,(unsigned long long)t.certified,
                (unsigned long long)(t.symbols-t.certified),(unsigned long long)t.errors,
                (unsigned long long)t.guaranteed,(unsigned long long)t.frames,t.max_s,t.max_metric,adds,abss,cmps,
                (unsigned long long)t.rs_trials,(unsigned long long)t.rs_recovered,(unsigned long long)t.rs_wrong);
            for(int e=0;e<=46;e++) for(int s=0;s+e<=46;s++)
                if(joint_counts[d][p][k][e][s])
                    fprintf(joint,"%s,%d,%d,%d,%d,%d,%llu\n",d ? "iid_matched_p" : "hqc_residual",
                            p,k,e,s,2*e+s,(unsigned long long)joint_counts[d][p][k][e][s]);
            if(d==0 && (k==1 || k==groups))
                printf("HQC prefix=%d budget=%d/%d certified=%.4f guaranteed=%llu/%llu adds=%d abs=%d comparisons=%d\n",
                       p,k,groups,(double)t.certified/t.symbols,
                       (unsigned long long)t.guaranteed,(unsigned long long)t.frames,adds,abss,cmps);
        }
    fclose(f); fclose(joint);
    printf("HQC cases=%d noise_bit_rate=%.6f\n",cases,(double)noise_ones/(cases*17664.0));
    printf("C BASELINE MESSAGE FAILURES: HQC=%u IID=%u\n",baseline_failures[0],baseline_failures[1]);
    puts("CERTIFIED LABEL CHECK: PASSED");
    puts("SCREEN ONLY: RS recovery is a software oracle, not RTL or a DFR bound");
    return 0;
}
