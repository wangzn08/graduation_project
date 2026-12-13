// Independent weighted two-row interpolation model, not a new WB algorithm.
// Stage-separated calendars are optimistic estimates, not RTL cycles or
// lower bounds for alternative overlapping/PWB algorithms.
typedef struct { poly q, e; int rank; } wb_row;
typedef struct {
    unsigned point_products, variable_products, inverses;
    unsigned eval_products, update_products, max_eval_depth;
} wb_step;
static unsigned wb_trials, wb_accepted, wb_prefix_checks;
static unsigned wb_max_point_products, wb_max_step_products, wb_max_variable_products;
static unsigned wb_max_post[3], wb_max_queue[3], wb_max_total_products;
static unsigned wb_max_recovery_products, wb_max_symbol_cycles[3];
static unsigned wb_peak_q_coefficients, wb_peak_e_coefficients;

static int wb_rank_shift(const wb_row *r,int shift) {
    int dq=degree(r->q), de=degree(r->e);
    int shifted=de<0 ? -CAP : de+shift;
    return 2*(dq>shifted ? dq : shifted)+(shifted>=dq);
}
static int wb_rank(const wb_row *r) { return wb_rank_shift(r,K-1); }
static unsigned wb_ceil(unsigned a,unsigned b) { return (a+b-1)/b; }
static uint8_t wb_evaluate(poly p,uint8_t point,wb_step *cost) {
    int d=degree(p);
    if(d<0) return 0;
    if((unsigned)d>cost->max_eval_depth) cost->max_eval_depth=(unsigned)d;
    uint8_t v=p.c[d];
    for(int i=d-1;i>=0;i--) {
        v=mul(v,point)^p.c[i]; cost->point_products++; cost->eval_products++;
    }
    return v;
}
static void wb_add_scaled(poly *dst,poly src,uint8_t factor,wb_step *cost) {
    int d=degree(src);
    for(int i=0;i<=d;i++) {
        dst->c[i]^=mul(src.c[i],factor);
        cost->variable_products++; cost->update_products++;
    }
}
static poly wb_multiply_linear(poly src,uint8_t point,wb_step *cost) {
    poly dst={{0}};
    int d=degree(src);
    if(d+1>=CAP) { fputs("WB polynomial overflow\n",stderr); exit(3); }
    for(int i=0;i<=d;i++) {
        dst.c[i]^=mul(src.c[i],point); dst.c[i+1]^=src.c[i];
        cost->point_products++; cost->update_products++;
    }
    return dst;
}
static void wb_check_prefix(const wb_row rows[2],poly prefix,
                            const uint8_t *received,int end) {
    poly det=add(times(rows[0].q,rows[1].e),times(rows[1].q,rows[0].e));
    if(memcmp(&det,&prefix,sizeof det)) {
        fputs("WB determinant invariant failed\n",stderr); exit(3);
    }
    for(int r=0;r<2;r++) for(int j=0;j<=end;j++) {
        uint8_t value=mul(received[j],inv(weights[j]));
        if(eval(rows[r].q,points[j])!=mul(value,eval(rows[r].e,points[j]))) {
            fputs("WB prefix constraint failed\n",stderr); exit(3);
        }
    }
    wb_prefix_checks++;
}
static unsigned wb_step_estimate(wb_step cost,unsigned lanes) {
    // Count even public-point products on the same GF resource budget.
    // Four independent Horner chains still have a serial depth bound.
    unsigned evaluation=wb_ceil(cost.eval_products,lanes);
    if(evaluation<cost.max_eval_depth) evaluation=cost.max_eval_depth;
    // 1: input scaling; 1: two discrepancy products; 2: inverse + ratio.
    // Bank latency, writeback, rank selection and routing are not charged.
    return 1+evaluation+1+2+wb_ceil(cost.update_products,lanes);
}
static int wb_decode(const uint8_t *received,uint8_t *message,wb_step steps[N],
                     unsigned recovery[3],unsigned *recovery_products,int deep) {
    wb_row row[2]={0};
    row[0].q.c[0]=1; row[1].e.c[0]=1;
    row[0].rank=0; row[1].rank=2*(K-1)+1;
    poly prefix={{0}}; prefix.c[0]=1;
    for(int j=0;j<N;j++) {
        wb_step *cost=&steps[j];
        uint8_t value=mul(received[j],inv(weights[j]));
        cost->point_products++; // inverse weight is a precomputed constant.
        uint8_t delta[2];
        for(int r=0;r<2;r++) {
            uint8_t q=wb_evaluate(row[r].q,points[j],cost);
            uint8_t e=wb_evaluate(row[r].e,points[j],cost);
            delta[r]=q^mul(value,e); cost->variable_products++;
        }
        if(!delta[0] && !delta[1]) {
            fputs("WB zero discrepancy pair at distinct point\n",stderr); exit(3);
        }
        int pivot=delta[0] && (!delta[1] || row[0].rank<row[1].rank) ? 0 : 1;
        int other=1-pivot;
        uint8_t ratio=mul(delta[other],inv(delta[pivot]));
        cost->variable_products++; cost->inverses++;
        wb_add_scaled(&row[other].q,row[pivot].q,ratio,cost);
        wb_add_scaled(&row[other].e,row[pivot].e,ratio,cost);
        row[pivot].q=wb_multiply_linear(row[pivot].q,points[j],cost);
        row[pivot].e=wb_multiply_linear(row[pivot].e,points[j],cost);
        row[pivot].rank+=2;
        for(int r=0;r<2;r++) {
            if(row[r].rank!=wb_rank(&row[r])) {
                fputs("WB weighted leading-rank update failed\n",stderr); exit(3);
            }
            unsigned qn=(unsigned)(degree(row[r].q)+1), en=(unsigned)(degree(row[r].e)+1);
            if(qn>wb_peak_q_coefficients) wb_peak_q_coefficients=qn;
            if(en>wb_peak_e_coefficients) wb_peak_e_coefficients=en;
        }
        if(deep || j==N-1) {
            poly factor={{0}}; factor.c[0]=points[j]; factor.c[1]=1;
            prefix=times(prefix,factor);
            // In shallow mode build the actual full prefix only at the end.
            if(!deep) prefix=modulus;
            wb_check_prefix(row,prefix,received,j);
        }
    }
    int winner=row[0].rank<row[1].rank ? 0 : 1;
    poly q=row[winner].q, e=row[winner].e, f={{0}};
    int de=degree(e), dq=degree(q);
    for(int l=0;l<3;l++) recovery[l]=0;
    if(de<0 || de>15 || dq-de>=K) return 0;
    uint8_t reciprocal=inv(e.c[de]);
    for(int l=0;l<3;l++) recovery[l]=1;
    while((dq=degree(q))>=de) {
        int shift=dq-de;
        uint8_t factor=mul(q.c[dq],reciprocal);
        f.c[shift]=factor;
        *recovery_products+=(unsigned)de+2;
        for(int i=0;i<=de;i++) q.c[i+shift]^=mul(factor,e.c[i]);
        for(int l=0;l<3;l++) recovery[l]+=1+wb_ceil((unsigned)de+1,4u<<l);
    }
    int ok=degree(q)<0;
    // A complete successful output needs all 16 systematic coordinates.
    for(int j=N-K;j<N;j++) {
        uint8_t v=f.c[K-1];
        for(int k=K-2;k>=0;k--) v=mul(v,points[j])^f.c[k];
        if(ok) message[j-(N-K)]=mul(v,weights[j]);
    }
    *recovery_products+=K*K;
    for(int l=0;l<3;l++) recovery[l]+=wb_ceil(K,4u<<l)*K;
    return ok;
}
static void wb_compare(const uint8_t *received,const uint8_t *baseline,int baseline_ok) {
    wb_step steps[N]={{0}};
    unsigned recovery[3],rp=0;
    uint8_t message[K]={0};
    phase=-1;
    int deep=wb_trials<32 || wb_trials%97==0;
    int ok=wb_decode(received,message,steps,recovery,&rp,deep);
    if(ok!=baseline_ok || (ok && memcmp(message,baseline,K))) {
        fprintf(stderr,"ONLINE WB disagreement case=%u\n",wb_trials); exit(3);
    }
    wb_trials++; wb_accepted+=ok;
    if(rp>wb_max_recovery_products) wb_max_recovery_products=rp;
    unsigned total=rp;
    for(int j=0;j<N;j++) {
        unsigned products=steps[j].point_products+steps[j].variable_products;
        total+=products;
        if(products>wb_max_step_products) wb_max_step_products=products;
        if(steps[j].point_products>wb_max_point_products) wb_max_point_products=steps[j].point_products;
        if(steps[j].variable_products>wb_max_variable_products) wb_max_variable_products=steps[j].variable_products;
    }
    if(total>wb_max_total_products) wb_max_total_products=total;
    for(int l=0;l<3;l++) {
        unsigned finish=0, lanes=4u<<l;
        for(int j=0;j<N;j++) {
            unsigned arrival=(unsigned)j*16;
            if(finish<arrival) finish=arrival;
            unsigned service=wb_step_estimate(steps[j],lanes);
            if(service>wb_max_symbol_cycles[l]) wb_max_symbol_cycles[l]=service;
            finish+=service;
            unsigned arrivals=finish/16+1;
            if(arrivals>N) arrivals=N;
            unsigned queued=arrivals>(unsigned)j+1 ? arrivals-(unsigned)j-1 : 0;
            if(queued>wb_max_queue[l]) wb_max_queue[l]=queued;
        }
        unsigned post=finish-(N-1)*16+recovery[l];
        if(post>wb_max_post[l]) wb_max_post[l]=post;
    }
}
static void wb_report(void) {
    printf("ONLINE WB: %u/%u bounded-decision comparisons PASSED accepted=%u prefix_checks=%u\n",
           wb_trials,wb_trials,wb_accepted,wb_prefix_checks);
    printf("ONLINE WB COST: max_symbol_products=%u point_products=%u variable_products=%u max_joint_products=%u recovery_products=%u\n",
           wb_max_step_products,wb_max_point_products,wb_max_variable_products,
           wb_max_total_products,wb_max_recovery_products);
    printf("ONLINE WB STORAGE: max_Q_coefficients_per_row=%u max_E_coefficients_per_row=%u\n",
           wb_peak_q_coefficients,wb_peak_e_coefficients);
    for(int l=0;l<3;l++)
        printf("ONLINE WB OPTIMISTIC CALENDAR: lanes=%u gap=16 max_service=%u max_waiting_symbols=%u max_post_last=%u\n",
               4u<<l,wb_max_symbol_cycles[l],wb_max_queue[l],wb_max_post[l]);
    puts("ONLINE WB: stage estimates omit bank/writeback/control costs; not fixed-cycle hardware or new algorithm");
}
