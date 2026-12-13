// Known re-encoding transformation, applied to the frozen short GRS mapping.
// Anchor conversion, polynomial reconstruction and output costs are charged.
static poly re_g;
static uint8_t re_coeff[K][K], re_values[K][N-K], re_inv_g[N-K];
static unsigned re_trials,re_accepted,re_checks,re_max_products,re_max_step;
static unsigned re_max_post[3],re_max_queue[3],re_max_service[3];
static unsigned re_max_recovery,re_max_q,re_max_e;
static unsigned re_max_eval_products,re_max_update_products;
static unsigned re_rank_checks,re_rank_zero,re_rank_nonzero,re_rank_max_pivot;
static unsigned re_rank_tail,re_rank_queue;
static unsigned re_rank_service[N-K];
static FILE *re_export_input,*re_export_anchor,*re_export_basis,*re_export_message,*re_export_status,*re_export_interpolation;
static FILE *re_export_gao_row;
static int re_export_selected;
static int re_export_all;
static unsigned re_export_cases;
#include "rs_wb_direct_recover.h"
#ifdef HQC_WB_ROOT_GRID
#include "rs_wb_root_grid.h"
#endif
#ifdef HQC_WB_DIRECT_SCHEDULE
#include "rs_wb_direct_schedule.h"
#endif
static FILE *re_export_open(const char *directory,const char *name) {
    char path[1024];
    if(snprintf(path,sizeof path,"%s/%s",directory,name)>=(int)sizeof path) exit(3);
    FILE *file=fopen(path,"w");
    if(!file) { perror(path); exit(3); }
    return file;
}
static void re_export_constants(void) {
    const char *directory=getenv("HQC_WB_EXPORT_DIR");
    if(!directory) return;
    const char *all=getenv("HQC_WB_EXPORT_ALL");
    re_export_all=all && strcmp(all,"1")==0;
    FILE *matrix_file=re_export_open(directory,"anchor_matrix.mem");
    FILE *metadata=re_export_open(directory,"point_metadata.mem");
    FILE *gfile=re_export_open(directory,"anchor_polynomial.mem");
    FILE *output_metadata=re_export_open(directory,"output_metadata.mem");
    for(int j=0;j<K;j++) for(int group=0;group<8;group++) {
        uint32_t word=0;
        for(int lane=0;lane<4;lane++) {
            int index=4*group+lane;
            if(index<N-K) word|=(uint32_t)re_values[j][index]<<(8*lane);
        }
        fprintf(matrix_file,"%08x\n",word);
    }
    for(int j=0;j<N;j++) {
        uint32_t word=inv(weights[j]) | (uint32_t)(j>=K ? re_inv_g[j-K] : 0)<<8 |
                      (uint32_t)points[j]<<16 | (uint32_t)ex[j+1]<<24;
        fprintf(metadata,"%08x\n",word);
    }
    for(int i=0;i<=K;i++) fprintf(gfile,"%02x\n",re_g.c[i]);
    for(int j=N-K;j<N;j++) fprintf(output_metadata,"%04x\n",(unsigned)points[j]<<8|weights[j]);
    fclose(matrix_file); fclose(metadata); fclose(gfile); fclose(output_metadata);
    FILE *gao_matrix=re_export_open(directory,"gao_matrix.mem");
    FILE *gao_modulus=re_export_open(directory,"gao_modulus.mem");
    for(int j=0;j<N;j++) for(int group=0;group<12;group++) {
        uint32_t word=0;
        for(int lane=0;lane<4;lane++) {
            int index=4*group+lane;
            if(index<N) word|=(uint32_t)matrix[j][index]<<(8*lane);
        }
        fprintf(gao_matrix,"%08x\n",word);
    }
    for(int group=0;group<16;group++) {
        uint32_t word=0;
        for(int lane=0;lane<4;lane++)
            word|=(uint32_t)modulus.c[4*group+lane]<<(8*lane);
        fprintf(gao_modulus,"%08x\n",word);
    }
    fclose(gao_matrix); fclose(gao_modulus);
    re_export_input=re_export_open(directory,"input_symbols.mem");
    re_export_anchor=re_export_open(directory,"expected_anchor.mem");
    re_export_basis=re_export_open(directory,"expected_basis.mem");
    re_export_message=re_export_open(directory,"expected_message.mem");
    re_export_status=re_export_open(directory,"expected_status.mem");
    re_export_interpolation=re_export_open(directory,"expected_interpolation.mem");
    re_export_gao_row=re_export_open(directory,"expected_gao_row.mem");
    direct_export_num=re_export_open(directory,"expected_direct_n.mem");
    direct_export_quot=re_export_open(directory,"expected_direct_f.mem");
    direct_export_rem=re_export_open(directory,"expected_direct_r.mem");
#ifdef HQC_WB_ROOT_GRID
    rg_export_coefficients=re_export_open(directory,"root_grid_coefficients.mem");
    rg_export_h=re_export_open(directory,"root_grid_h.mem");
    rg_export_received=re_export_open(directory,"root_grid_received.mem");
    FILE *root_pairs=re_export_open(directory,"root_grid_pairs.mem");
    FILE *systematic_quads=re_export_open(directory,"root_grid_quads.mem");
    for (int j=0;j<N;j+=2)
        for (int lane=1;lane>=0;lane--) {
            uint8_t x=points[j+lane];
            fprintf(root_pairs,"%02x%02x%s",mul(x,x),x,lane ? "" : "\n");
        }
    for (int j=N-K;j<N;j+=4)
        for (int lane=3;lane>=0;lane--) {
            int p=j+lane;
            uint8_t x=points[p],w=weights[p];
            fprintf(systematic_quads,"%02x%02x%02x%s",mul(x,x),mul(w,eval(re_g,x)),w,lane ? "" : "\n");
        }
    fclose(root_pairs); fclose(systematic_quads);
#endif
}
static void re_export_case(const uint8_t *received) {
    re_export_selected=0;
    if(!re_export_input) return;
    if(!re_export_all && !(re_trials<64 || (re_trials>=4768 && re_trials<4800) || re_trials>=4868)) return;
    re_export_selected=1;
    for(int j=0;j<N;j++) fprintf(re_export_input,"%02x\n",received[j]);
    int saved_phase=phase; phase=-1;
    poly interpolated=interpolate(received);
    for(int group=0;group<12;group++) {
        uint32_t word=0;
        for(int lane=0;lane<4;lane++) word|=(uint32_t)interpolated.c[4*group+lane]<<(8*lane);
        fprintf(re_export_interpolation,"%08x\n",word);
    }
    poly gr[2]={modulus,interpolated},gd[2]={0}; gd[1].c[0]=1;
    for(int slot=0;slot<30;slot++) {
        int dst=degree(gr[0])>=degree(gr[1]) ? 0 : 1,src=1-dst;
        int ds=degree(gr[src]),dd=degree(gr[dst]);
        if(ds>=31) {
            int shift=dd-ds;
            uint8_t factor=mul(gr[dst].c[dd],inv(gr[src].c[ds]));
            for(int k=0;k<=ds;k++) gr[dst].c[k+shift]^=mul(factor,gr[src].c[k]);
            for(int k=0;k<CAP-shift;k++) gd[dst].c[k+shift]^=mul(factor,gd[src].c[k]);
            if(degree(gd[dst])>=K) {fputs("Gao export denominator capacity failed\n",stderr); exit(3);}
        }
    }
    int selected=degree(gr[0])<degree(gr[1]) ? 0 : 1;
    if(degree(gr[selected])>=31) {fputs("Gao export slot budget failed\n",stderr); exit(3);}
    for(int row=0;row<2;row++) {
        poly certificate=add(times(gd[row],interpolated),gr[row]),remainder;
        (void)divide(certificate,modulus,&remainder);
        if(degree(remainder)>=0) {fputs("Gao exported row congruence failed\n",stderr); exit(3);}
    }
    for(int group=0;group<16;group++) {
        uint32_t word=0;
        for(int lane=0;lane<4;lane++) {
            int index=4*group+lane;
            uint8_t value=index<48 ? gr[selected].c[index] : gd[selected].c[index-48];
            word|=(uint32_t)value<<(8*lane);
        }
        fprintf(re_export_gao_row,"%08x\n",word);
    }
    phase=saved_phase;
    for(int k=0;k<N-K;k++) {
        uint8_t value=0;
        for(int j=0;j<K;j++) value^=mul(mul(received[j],inv(weights[j])),re_values[j][k]);
        fprintf(re_export_anchor,"%02x\n",value);
    }
    re_export_cases++;
}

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
        // Degree-budget screen only. It does not model RAM ports or RTL.
        int t=j-K;
        int bound[2]={row[0].rank/2,(row[1].rank+1)/2};
        int dp=bound[p],dother=bound[other];
        if(bound[0]+bound[1]!=t || dp<0 || dother<0) {
            fputs("rank-budget sum invariant failed\n",stderr); exit(3);
        }
        for(int r=0;r<2;r++) if(degree(row[r].q)>bound[r] || degree(row[r].e)>bound[r]) {
            fputs("rank-budget coefficient bound failed\n",stderr); exit(3);
        }
        unsigned body;
        if(delta[other]) {
            if(dp>dother) {fputs("nonzero-ratio pivot bound failed\n",stderr); exit(3);}
            body=(unsigned)(dp+1+(dp+1>dother ? dp+1 : dother));
            re_rank_nonzero++;
        } else {
            body=(unsigned)(dp+2+dother);
            re_rank_zero++;
        }
        if(body>(unsigned)t+2) {fputs("rank-budget body deadline failed\n",stderr); exit(3);}
        if((unsigned)dp>re_rank_max_pivot) re_rank_max_pivot=(unsigned)dp;
        re_rank_checks++;
        re_rank_service[t]=(unsigned)t+10;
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
    if(re_export_selected) for(int k=0;k<32;k++) {
        uint32_t word=row[0].q.c[k] | (uint32_t)row[0].e.c[k]<<8 |
                      (uint32_t)row[1].q.c[k]<<16 | (uint32_t)row[1].e.c[k]<<24;
        fprintf(re_export_basis,"%08x\n",word);
    }
    int best=row[0].rank<row[1].rank ? 0 : 1;
    poly q=row[best].q,e=row[best].e,f={{0}};
    direct_q=q; direct_e=e; direct_h=h;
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
    if(!re_trials) { re_init(); re_export_constants(); }
    re_export_case(received);
    wb_step steps[N]={{0}}; unsigned recovery[3],rp=0;
    uint8_t message[K]={0};
    int ok=re_decode(received,message,steps,recovery,&rp,re_trials<32 || re_trials%97==0);
    {
        uint8_t direct_message[K];
        int saved_phase=phase; phase=-1;
        int direct_ok=direct_recover(direct_message);
        phase=saved_phase;
        if(direct_ok!=ok || memcmp(direct_message,message,K)) {
            fprintf(stderr,"direct recovery disagreement case=%u\n",re_trials); exit(3);
        }
#ifdef HQC_WB_DIRECT_SCHEDULE
        phase=-1; ds_compare(message,ok); phase=saved_phase;
#endif
#ifdef HQC_WB_ROOT_GRID
        phase=-1; rg_compare(received,message,ok); phase=saved_phase;
#endif
    }
    if(ok!=baseline_ok || (ok && memcmp(message,baseline,K))) {
        fprintf(stderr,"REENCODED WB disagreement case=%u\n",re_trials); exit(3);
    }
    if(re_export_selected) {
        for(int k=K-1;k>=0;k--) fprintf(re_export_message,"%02x",message[k]);
        fputc('\n',re_export_message); fprintf(re_export_status,"%d\n",!ok);
    }
    re_trials++; re_accepted+=ok;
    {
        unsigned finish=0,max_queue=0;
        for(unsigned j=0;j<N;j++) {
            unsigned arrival=16*j;
            if(finish<arrival) finish=arrival;
            finish+=j<K ? 11 : re_rank_service[j-K];
            unsigned arrivals=finish/16+1;
            if(arrivals>N) arrivals=N;
            unsigned queued=arrivals>j+1 ? arrivals-j-1 : 0;
            if(queued>max_queue) max_queue=queued;
        }
        unsigned tail=finish-16*(N-1);
        if(tail>re_rank_tail) re_rank_tail=tail;
        if(max_queue>re_rank_queue) re_rank_queue=max_queue;
    }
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
    if(re_export_input) {
        fclose(re_export_input); fclose(re_export_anchor);
        fclose(re_export_basis);
        fclose(re_export_message); fclose(re_export_status);
        fclose(re_export_interpolation);
        fclose(re_export_gao_row);
        fclose(direct_export_num); fclose(direct_export_quot); fclose(direct_export_rem);
#ifdef HQC_WB_ROOT_GRID
        fclose(rg_export_coefficients); fclose(rg_export_h); fclose(rg_export_received);
#endif
        if(re_export_cases!=(re_export_all ? 4900u : 128u)) { fputs("WB export count mismatch\n",stderr); exit(3); }
        printf("WB CONSTANT/VECTOR EXPORT: %u selected C-checked frames\n",re_export_cases);
    }
    printf("REENCODED WB: %u/%u bounded-decision comparisons PASSED accepted=%u prefix_checks=%u\n",
           re_trials,re_trials,re_accepted,re_checks);
#ifdef HQC_WB_ROOT_GRID
    printf("ROOT GRID: %u bounded-decision comparisons PASSED accepted=%u max_systematic_roots=%u\n",
           rg_cases,rg_accepted,rg_max_systematic_roots);
    printf("ROOT GRID SCHEDULE: %u comparisons PASSED cycles=226 products=834 inverses=16 LOGICAL_PORTS_ONLY\n",
           rg_scheduled_cases);
#endif
    printf("DIRECT RECOVERY SCREEN: %u comparisons PASSED accepted=%u N_jobs=%u Q_jobs=%u factor_jobs=16 R_jobs=%u output_jobs=64 nominal_GF_slots=228\n",
           direct_cases,direct_accepts,direct_num_jobs,direct_quotient_jobs,direct_remainder_jobs);
    puts("DIRECT RECOVERY: exact recurrence and public job counts only; synchronous ports, bypass, control cycles and RTL area remain unverified");
#ifdef HQC_WB_DIRECT_SCHEDULE
    ds_report();
#endif
    printf("REENCODED WB COST: max_symbol_products=%u max_joint_products=%u recovery_products=%u\n",
           re_max_step,re_max_products,re_max_recovery);
    printf("REENCODED WB PHASE MAXIMA: evaluation_products=%u update_products=%u\n",
           re_max_eval_products,re_max_update_products);
    printf("REENCODED WB STORAGE: observed_max_Q_coefficients_per_row=%u observed_max_E_coefficients_per_row=%u anchor_coefficients=16 anchor_future_values=30 matrix_and_inverseG_bytes=766\n",
           re_max_q,re_max_e);
    printf("RANK BUDGET SCREEN: checks=%u zero_ratio=%u nonzero_ratio=%u max_pivot_degree=%u public_service=t+10 solve_tail=%u waiting=%u\n",
           re_rank_checks,re_rank_zero,re_rank_nonzero,re_rank_max_pivot,re_rank_tail,re_rank_queue);
    puts("RANK BUDGET: algebraic degree/body bounds checked; overlap/deadline is a hypothesis, NOT RAM-port-checked or RTL timing");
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

static void re_read_word128(FILE *file,uint64_t *lo,uint64_t *hi) {
    char word[33],*end;
    if(fscanf(file,"%32s",word)!=1 || strlen(word)!=32) {
        fputs("codec vector word malformed\n",stderr); exit(3);
    }
    *lo=strtoull(word+16,&end,16);
    if(*end) exit(3);
    word[16]=0; *hi=strtoull(word,&end,16);
    if(*end) exit(3);
}
static void re_export_codec_vectors(void) {
    const char *source=getenv("HQC_WB_CODEC_DIR"),*target=getenv("HQC_WB_EXPORT_DIR");
    if(!source || !target) return;
    FILE *messages=re_export_open(target,"codec_bounded_message.mem");
    FILE *statuses=re_export_open(target,"codec_bounded_status.mem");
    FILE *raw=re_export_open(target,"codec_raw_c_message.mem");
    unsigned rejected=0,differences=0;
    for(int test=0;test<100;test++) {
        char path[1024]; uint64_t received[276]={0},symbols[6]={0},reference[2]={0},expected[2]={0};
        if(snprintf(path,sizeof path,"%s/case_%03d_codec_received.mem",source,test)>=(int)sizeof path) exit(3);
        FILE *file=fopen(path,"r"); if(!file) { perror(path); exit(3); }
        for(int j=0;j<138;j++) re_read_word128(file,&received[2*j],&received[2*j+1]);
        fclose(file);
        reed_muller_decode(symbols,received);
        uint8_t result[K]={0}; int distance=-1;
        int ok=decode((uint8_t*)symbols,result,&distance);
        reed_solomon_decode(reference,symbols);
        snprintf(path,sizeof path,"%s/case_%03d_codec_decoded_expected.mem",source,test);
        file=fopen(path,"r"); if(!file) { perror(path); exit(3); }
        re_read_word128(file,&expected[0],&expected[1]); fclose(file);
        if(memcmp(reference,expected,K) || (ok && memcmp(result,reference,K))) {
            fprintf(stderr,"codec C vector disagreement case=%d\n",test); exit(3);
        }
        rejected+=!ok; differences+=memcmp(result,reference,K)!=0;
        for(int j=K-1;j>=0;j--) fprintf(messages,"%02x",result[j]);
        fputc('\n',messages); fprintf(statuses,"%d\n",!ok);
        for(int j=K-1;j>=0;j--) fprintf(raw,"%02x",((uint8_t*)reference)[j]);
        fputc('\n',raw);
    }
    fclose(messages); fclose(statuses); fclose(raw);
    printf("WB CODEC EXPORT: 100 checked frames bounded_rejects=%u raw_payload_differences=%u\n",rejected,differences);
}
