// Research only: compare algebraic acceptance and truncated-input recovery.
// Included after the unchanged Gao/reference helpers in check_rs_gao.c.
static uint64_t screen_max[2][PHASES], screen_joint[2];
static unsigned screen_mismatches[2], screen_trials;
static unsigned screen_accepted[2];

static void screen_check_congruence(poly t, poly r, poly d) {
    poly remainder;
    // Independent full-polynomial invariant inspection, never a candidate
    // datapath input. Its operations are excluded from measured costs.
    int saved=phase;
    phase=-1;
    (void)divide(add(times(d,t),r),modulus,&remainder);
    if(degree(remainder)>=0) {
        fputs("algebra screen lost R=D*T mod G invariant\n",stderr); exit(3);
    }
    phase=saved;
}

static int screen_decode(const uint8_t *received, uint8_t *message, int cut) {
    phase=INTERP;
    poly t=interpolate(received), g=modulus;
    poly r0={{0}}, r1={{0}}, d0={{0}}, d1={{0}};
    poly e0={{0}}, e1={{0}};
    d1.c[0]=1; e0.c[0]=1;
    for(int i=cut;i<CAP;i++) {
        r0.c[i-cut]=g.c[i]; r1.c[i-cut]=t.c[i];
    }
    phase=EEA;
    while(degree(r1)>=(N+K)/2-cut) {
        poly rem, q=divide(r0,r1,&rem);
        poly d2=add(d0,times(q,d1));
        if(cut) {
            poly e2=add(e0,times(q,e1)); e0=e1; e1=e2;
        }
        r0=r1; r1=rem; d0=d1; d1=d2;
    }
    if(degree(d1)<0 || degree(d1)>15) { phase=-1; return 0; }
    phase=QUOTIENT;
    if(cut) {
        // Reconstruct the discarded contribution exactly. It is not free.
        poly gl={{0}}, tl={{0}}, full={{0}};
        for(int i=0;i<cut;i++) { gl.c[i]=g.c[i]; tl.c[i]=t.c[i]; }
        for(int i=0;i<CAP-cut;i++) full.c[i+cut]=r1.c[i];
        r1=add(full,add(times(e1,gl),times(d1,tl)));
        if(degree(r1)>=(N+K)/2) { phase=-1; return 0; }
    }
    screen_check_congruence(t,r1,d1);
    poly rem, f=divide(r1,d1,&rem);
    if(degree(rem)>=0 || degree(f)>=K) { phase=-1; return 0; }
    // R=D*T mod G and R=D*f imply all mismatches are roots of D.
    // D is nonzero of degree <=15, so a separate 46-point distance
    // computation cannot reject a mathematically valid result here.
    phase=VERIFY;
    for(int j=N-K;j<N;j++) message[j-(N-K)]=mul(weights[j],eval(f,points[j]));
    phase=-1; return 1;
}

static void screen_compare(const uint8_t *received, const uint8_t *baseline,
                           int baseline_ok) {
    screen_trials++;
    for(int variant=0;variant<2;variant++) {
        uint8_t result[K]={0};
        memset(products,0,sizeof products); memset(inverses,0,sizeof inverses);
        int ok=screen_decode(received,result,variant ? K : 0);
        screen_accepted[variant]+=ok;
        if(ok!=baseline_ok || (ok && memcmp(result,baseline,K)))
            screen_mismatches[variant]++;
        uint64_t post=0;
        for(int p=0;p<PHASES;p++) {
            if(products[p]>screen_max[variant][p]) screen_max[variant][p]=products[p];
            if(p!=INTERP) post+=products[p];
        }
        if(post>screen_joint[variant]) screen_joint[variant]=post;
    }
}

static int screen_report(void) {
    for(int v=0;v<2;v++) {
        printf("ALGEBRA SCREEN variant=%s trials=%u accepted=%u mismatches=%u\n",
               v ? "truncate16_reconstruct" : "algebraic_certificate",screen_trials,
               screen_accepted[v],screen_mismatches[v]);
        for(int p=0;p<PHASES;p++)
            printf("SCREEN COST variant=%d phase=%s max_products=%llu\n",v,phase_names[p],
                   (unsigned long long)screen_max[v][p]);
        printf("SCREEN COST variant=%d max_joint_post_products=%llu\n",v,
               (unsigned long long)screen_joint[v]);
    }
    puts("ALGEBRA SCREEN: operation counts, not RTL area or constant-time cycles");
    return screen_mismatches[0]!=0 || screen_mismatches[1]!=0;
}
