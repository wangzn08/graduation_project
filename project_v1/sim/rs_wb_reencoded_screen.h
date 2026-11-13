// Known re-encoding transformation, applied to the frozen short GRS mapping.
// Anchor conversion, polynomial reconstruction and output costs are charged.
static poly re_g;
static uint8_t re_coeff[K][K], re_values[K][N-K], re_inv_g[N-K];
static unsigned re_trials,re_accepted,re_checks,re_max_products,re_max_step;
static unsigned re_max_post[3],re_max_queue[3],re_max_service[3];
static unsigned re_max_recovery,re_max_q,re_max_e;
static unsigned re_max_eval_products,re_max_update_products;

static void re_init(void) {
    re_g.c[0]=1;
    for(int j=0;j<K;j++) {
        poly linear={{0}}; linear.c[0]=points[j]; linear.c[1]=1;
        re_g=times(re_g,linear);
    }
    for(int j=0;j<K;j++) {
        poly linear={{0}},rem;
        linear.c[0]=points[j]; linear.c[1]=1;
        poly cardinal=divide(re_g,linear,&rem);
        if(degree(rem)>=0) exit(3);
        uint8_t scale=inv(eval(cardinal,points[j]));
        for(int k=0;k<K;k++) cardinal.c[k]=mul(cardinal.c[k],scale);
        for(int k=0;k<K;k++) re_coeff[j][k]=cardinal.c[k];
        for(int k=K;k<N;k++) re_values[j][k-K]=eval(cardinal,points[k]);
    }
    for(int j=K;j<N;j++) re_inv_g[j-K]=inv(eval(re_g,points[j]));
}
static void re_check(const wb_row row[2],poly prefix,const uint8_t y[N-K],int end) {
    poly det=add(times(row[0].q,row[1].e),times(row[1].q,row[0].e));
    if(memcmp(&det,&prefix,sizeof det)) {
        fputs("re-encoding determinant invariant failed\n",stderr); exit(3);
    }
    for(int r=0;r<2;r++) for(int j=0;j<=end;j++)
        if(eval(row[r].q,points[K+j])!=mul(y[j],eval(row[r].e,points[K+j]))) {
            fputs("re-encoding prefix constraint failed\n",stderr); exit(3);
        }
    re_checks++;
}
static int re_decode(const uint8_t *received,uint8_t *message,wb_step steps[N],
                     unsigned recovery[3],unsigned *rp,int deep) {
    poly h={{0}}; uint8_t hvalues[N-K]={0},y[N-K]={0};
    for(int j=0;j<K;j++) {
        uint8_t value=mul(received[j],inv(weights[j]));
        steps[j].point_products++;
        for(int k=0;k<K;k++) h.c[k]^=mul(value,re_coeff[j][k]);
        for(int k=0;k<N-K;k++) hvalues[k]^=mul(value,re_values[j][k]);
        steps[j].point_products+=N; steps[j].update_products+=N;
    }
    for(int j=0;j<K;j++)
        if(eval(h,points[j])!=mul(received[j],inv(weights[j]))) {
            fputs("anchor interpolation mismatch\n",stderr); exit(3);
        }
    wb_row row[2]={0}; row[0].q.c[0]=1; row[1].e.c[0]=1;
    row[0].rank=0; row[1].rank=-1;
    poly prefix={{0}}; prefix.c[0]=1;
    for(int j=K;j<N;j++) {
        wb_step *cost=&steps[j];
        uint8_t value=mul(mul(received[j],inv(weights[j]))^hvalues[j-K],re_inv_g[j-K]);
        y[j-K]=value; cost->point_products+=2;
        uint8_t delta[2];
        for(int r=0;r<2;r++) {
            uint8_t q=wb_evaluate(row[r].q,points[j],cost);
            uint8_t e=wb_evaluate(row[r].e,points[j],cost);
            delta[r]=q^mul(value,e); cost->variable_products++;
        }
        if(!delta[0] && !delta[1]) exit(3);
        int p=delta[0] && (!delta[1] || row[0].rank<row[1].rank) ? 0 : 1;
        int other=1-p;
        uint8_t ratio=mul(delta[other],inv(delta[p]));
        cost->variable_products++; cost->inverses++;
        wb_add_scaled(&row[other].q,row[p].q,ratio,cost);
        wb_add_scaled(&row[other].e,row[p].e,ratio,cost);
        row[p].q=wb_multiply_linear(row[p].q,points[j],cost);
        row[p].e=wb_multiply_linear(row[p].e,points[j],cost);
        row[p].rank+=2;
        for(int r=0;r<2;r++) {
            if(row[r].rank!=wb_rank_shift(&row[r],-1)) {
                fputs("re-encoded weighted-rank mismatch\n",stderr); exit(3);
            }
            unsigned qn=(unsigned)(degree(row[r].q)+1),en=(unsigned)(degree(row[r].e)+1);
            if(qn>re_max_q) re_max_q=qn;
            if(en>re_max_e) re_max_e=en;
        }
        poly linear={{0}}; linear.c[0]=points[j]; linear.c[1]=1;
        prefix=times(prefix,linear);
        if(deep || j==N-1) re_check(row,prefix,y,j-K);
    }
    int best=row[0].rank<row[1].rank ? 0 : 1;
    poly q=row[best].q,e=row[best].e,f={{0}};
    int de=degree(e);
    for(int l=0;l<3;l++) recovery[l]=0;
    if(de<0 || de>15 || degree(q)>=15) return 0;
    // E*(f-h)=G_anchor*Q. Do not reconstruct the unnecessary h*E product.
    unsigned rebuild=(unsigned)(degree(q)+1)*(K+1);
    q=times(re_g,q); *rp+=rebuild;
    for(int l=0;l<3;l++) recovery[l]=wb_ceil(rebuild,4u<<l)+1;
    uint8_t reciprocal=inv(e.c[de]);
    int dq;
    if(degree(q)-de>=K) return 0;
    while((dq=degree(q))>=de) {
        int shift=dq-de; uint8_t factor=mul(q.c[dq],reciprocal);
        f.c[shift]=factor; *rp+=(unsigned)de+2;
        for(int k=0;k<=de;k++) q.c[k+shift]^=mul(factor,e.c[k]);
        for(int l=0;l<3;l++) recovery[l]+=1+wb_ceil((unsigned)de+1,4u<<l);
    }
    int ok=degree(q)<0; f=add(f,h);
    for(int j=N-K;j<N;j++) {
        uint8_t value=f.c[K-1];
        for(int k=K-2;k>=0;k--) value=mul(value,points[j])^f.c[k];
        if(ok) message[j-(N-K)]=mul(value,weights[j]);
    }
    *rp+=K*K;
    for(int l=0;l<3;l++) recovery[l]+=wb_ceil(K,4u<<l)*K;
    return ok;
}
static void re_compare(const uint8_t *received,const uint8_t *baseline,int baseline_ok) {
    if(!re_trials) re_init();
    wb_step steps[N]={{0}}; unsigned recovery[3],rp=0;
    uint8_t message[K]={0};
    int ok=re_decode(received,message,steps,recovery,&rp,re_trials<32 || re_trials%97==0);
    if(ok!=baseline_ok || (ok && memcmp(message,baseline,K))) {
        fprintf(stderr,"REENCODED WB disagreement case=%u\n",re_trials); exit(3);
    }
    re_trials++; re_accepted+=ok;
    if(rp>re_max_recovery) re_max_recovery=rp;
    unsigned total=rp,eval_products=0,update_products=0;
    for(int j=0;j<N;j++) {
        unsigned p=steps[j].point_products+steps[j].variable_products;
        total+=p; if(p>re_max_step) re_max_step=p;
        eval_products+=steps[j].eval_products;
        update_products+=steps[j].update_products;
    }
    if(total>re_max_products) re_max_products=total;
    if(eval_products>re_max_eval_products) re_max_eval_products=eval_products;
    if(update_products>re_max_update_products) re_max_update_products=update_products;
    for(int l=0;l<3;l++) {
        unsigned finish=0,lanes=4u<<l;
        for(int j=0;j<N;j++) {
            unsigned arrival=(unsigned)j*16;
            if(finish<arrival) finish=arrival;
            unsigned service=j<K ? 1+wb_ceil(N,lanes) : 1+wb_step_estimate(steps[j],lanes);
            if(service>re_max_service[l]) re_max_service[l]=service;
            finish+=service;
            unsigned arrivals=finish/16+1;
            if(arrivals>N) arrivals=N;
            unsigned queued=arrivals>(unsigned)j+1 ? arrivals-(unsigned)j-1 : 0;
            if(queued>re_max_queue[l]) re_max_queue[l]=queued;
        }
        unsigned post=finish-(N-1)*16+recovery[l];
        if(post>re_max_post[l]) re_max_post[l]=post;
    }
}
static void re_report(void) {
    printf("REENCODED WB: %u/%u bounded-decision comparisons PASSED accepted=%u prefix_checks=%u\n",
           re_trials,re_trials,re_accepted,re_checks);
    printf("REENCODED WB COST: max_symbol_products=%u max_joint_products=%u recovery_products=%u\n",
           re_max_step,re_max_products,re_max_recovery);
    printf("REENCODED WB PHASE MAXIMA: evaluation_products=%u update_products=%u\n",
           re_max_eval_products,re_max_update_products);
    printf("REENCODED WB STORAGE: observed_max_Q_coefficients_per_row=%u observed_max_E_coefficients_per_row=%u anchor_coefficients=16 anchor_future_values=30 matrix_and_inverseG_bytes=766\n",
           re_max_q,re_max_e);
    for(int l=0;l<3;l++)
        printf("REENCODED WB OPTIMISTIC CALENDAR: lanes=%u gap=16 max_service=%u max_waiting_symbols=%u max_post_last=%u\n",
               4u<<l,re_max_service[l],re_max_queue[l],re_max_post[l]);
    puts("REENCODED WB: known transformation; optimistic variable-work calendar, not RTL or fixed-cycle signoff");
    unsigned finish=0,queued_max=0;
    for(unsigned j=0;j<N;j++) {
        unsigned service=j<K ? 15 : 2*(j-K)+11;
        if(finish<16*j) finish=16*j;
        finish+=service;
        unsigned arrivals=finish/16+1;
        if(arrivals>N) arrivals=N;
        unsigned waiting=arrivals>j+1 ? arrivals-j-1 : 0;
        if(waiting>queued_max) queued_max=waiting;
    }
    // Fixed public frame proposal: BRAM read/response and update drain
    // included for interpolation, but reconstruction is still optimistic.
    printf("REENCODED WB PUBLIC STAGE ENVELOPE: lanes=4 gap=16 max_service=69 post_before_recovery=%u recovery=209 projected_post_last=%u waiting=%u NOT_PORT_CHECKED\n",
           finish-(N-1)*16,finish-(N-1)*16+209,queued_max);
}
