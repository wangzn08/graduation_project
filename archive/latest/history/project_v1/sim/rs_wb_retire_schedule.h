// Four-GF, fixed-calendar feasibility model. This is not synthesizable RTL.
// Four polynomial banks, four numerator banks, four anchor-value banks.
// Each bank has one synchronous read and one independent write, no copies.
#include <setjmp.h>
enum { WP_BANKS=12, WP_DEPTH=32 };
typedef struct { int bank,addr; uint8_t value; } wp_write;
typedef struct {
    uint8_t mem[WP_BANKS][WP_DEPTH],valid[WP_BANKS][WP_DEPTH];
    int due[WP_BANKS][WP_DEPTH],read_stamp[WP_BANKS],write_stamp[WP_BANKS];
    wp_write pending[3][32];
    int pending_count[3],cycle,gf_stamp,gf_count,rom_stamp,inv_stamp;
    int background_init;
    int committed_addr[WP_BANKS],forward_reads;
    uint8_t committed_data[WP_BANKS];
    unsigned total_products,total_reads,total_writes;
} wp_machine;
static jmp_buf wp_trap;
static int wp_expected_fault;
static unsigned wp_trials,wp_accepted,wp_peak_waiting;
static unsigned wp_products_max,wp_reads_max,wp_writes_max,wp_forwards_max;
static int wp_latency=-1,wp_stages[5];
static const char *wp_context="setup";
static void wp_fail(const char *reason) {
    if(wp_expected_fault) longjmp(wp_trap,1);
    fprintf(stderr,"WB port calendar: %s\n",reason); exit(3);
}
static void wp_put(wp_machine *s,int bank,int addr,uint8_t value) {
    if(bank<0 || bank>=WP_BANKS || addr<0 || addr>=WP_DEPTH) wp_fail("write range");
    if(s->due[bank][addr]>s->cycle) wp_fail("pending same-address write");
    int slot=(s->cycle+2)%3,n=s->pending_count[slot];
    if(n>=32) wp_fail("pending write capacity");
    s->pending[slot][n]=(wp_write){bank,addr,value};
    s->pending_count[slot]++; s->due[bank][addr]=s->cycle+2;
}
static void wp_tick(wp_machine *s) {
    s->cycle++;
    int slot=s->cycle%3;
    for(int i=0;i<s->pending_count[slot];i++) {
        wp_write w=s->pending[slot][i];
        if(s->write_stamp[w.bank]==s->cycle) wp_fail("two writes per bank");
        s->write_stamp[w.bank]=s->cycle;
        s->total_writes++;
        s->committed_addr[w.bank]=w.addr; s->committed_data[w.bank]=w.value;
        s->mem[w.bank][w.addr]=w.value; s->valid[w.bank][w.addr]=1;
    }
    s->pending_count[slot]=0;
    // Numerator clear is independent of the anchor/poly banks and GFs.
    if(s->background_init && s->cycle<8)
        for(int b=0;b<4;b++) wp_put(s,4+b,s->cycle,0);
}
static void wp_drain(wp_machine *s) {
    while(s->pending_count[0]+s->pending_count[1]+s->pending_count[2]) wp_tick(s);
}
static uint8_t wp_read(wp_machine *s,int bank,int addr) {
    if(bank<0 || bank>=WP_BANKS || addr<0 || addr>=WP_DEPTH) wp_fail("read range");
    if(s->read_stamp[bank]==s->cycle) wp_fail("two reads per bank");
    if(!s->valid[bank][addr]) wp_fail("uninitialized read");
    if(s->due[bank][addr]>=s->cycle) {
        if(!wp_expected_fault) fprintf(stderr,"RAW phase=%s bank=%d addr=%d cycle=%d write_due=%d\n",wp_context,bank,addr,s->cycle,s->due[bank][addr]);
        wp_fail("read-first/RAW collision");
    }
    s->read_stamp[bank]=s->cycle;
    s->total_reads++;
    // Caller must tick before consuming a captured synchronous read.
    return s->mem[bank][addr];
}
static uint8_t wp_gf(wp_machine *s,uint8_t a,uint8_t b) {
    if(s->gf_stamp!=s->cycle) { s->gf_stamp=s->cycle; s->gf_count=0; }
    if(++s->gf_count>4) wp_fail("more than four GF products");
    s->total_products++;
    return mul(a,b);
}
static uint8_t wp_read_forward(wp_machine *s,int bank,int addr) {
    // Explicit four-byte R-bank writeback bypass. It forwards only an
    // already computed value committing on this clock, never a future write.
    if(bank>=4 && bank<8 && addr>=0 && addr<WP_DEPTH &&
       s->due[bank][addr]==s->cycle && s->write_stamp[bank]==s->cycle &&
       s->committed_addr[bank]==addr) {
        if(s->read_stamp[bank]==s->cycle) wp_fail("two reads per forwarded bank");
        s->read_stamp[bank]=s->cycle; s->forward_reads++;
        s->total_reads++;
        return s->committed_data[bank];
    }
    return wp_read(s,bank,addr);
}
static uint8_t wp_inverse(wp_machine *s,uint8_t value) {
    if(s->inv_stamp==s->cycle) wp_fail("two inverse requests");
    s->inv_stamp=s->cycle;
    return inv(value);
}
static void wp_rom(wp_machine *s) {
    if(s->rom_stamp==s->cycle) wp_fail("two packed constant-ROM reads");
    s->rom_stamp=s->cycle;
}
static void wp_init(wp_machine *s) {
    memset(s,0,sizeof *s);
    s->gf_stamp=s->rom_stamp=s->inv_stamp=-1;
    for(int b=0;b<WP_BANKS;b++) {
        s->read_stamp[b]=s->write_stamp[b]=-1;
        for(int a=0;a<WP_DEPTH;a++) s->due[b][a]=-1;
    }
    s->background_init=1;
    for(int b=0;b<4;b++) {
        wp_put(s,b,0,b==0 || b==3 ? 1 : 0);
        wp_put(s,4+b,0,0);
    }
}
static void wp_arrival(wp_machine *s,int j) {
    while(s->cycle<16*j) wp_tick(s);
}
static void wp_queue(wp_machine *s,int completed) {
    unsigned arrived=(unsigned)s->cycle/16+1;
    if(arrived>N) arrived=N;
    unsigned waiting=arrived>(unsigned)completed ? arrived-(unsigned)completed : 0;
    if(waiting>wp_peak_waiting) wp_peak_waiting=waiting;
}

static void wp_anchor(wp_machine *s,int j,uint8_t received) {
    uint8_t value=wp_gf(s,received,inv(weights[j])); wp_tick(s);
    uint8_t old[4]={0},constant[4]={0};
    wp_rom(s);
    for(int b=0;b<4;b++) {
        if(j) old[b]=wp_read(s,8+b,0);
        constant[b]=re_values[j][b];
    }
    wp_tick(s);
    for(int g=0;g<8;g++) {
        for(int b=0;b<4;b++) if(4*g+b<30)
            wp_put(s,8+b,g,old[b]^wp_gf(s,value,constant[b]));
        if(g<7) {
            wp_rom(s);
            for(int b=0;b<4;b++) if(4*(g+1)+b<30) {
                old[b]=j ? wp_read(s,8+b,g+1) : 0;
                constant[b]=re_values[j][4*(g+1)+b];
            }
        }
        wp_tick(s);
    }
    wp_drain(s);
}

static void wp_basis_point(wp_machine *s,int j,uint8_t received,uint8_t cache[4],
                           int ranks[2],wb_row oracle[2]) {
    int t=j-K;
    uint8_t high[4],low[4],next[4],delta[2],output[4],acc[4];
    uint8_t value=wp_gf(s,received,inv(weights[j]));
    for(int b=0;b<4;b++) high[b]=wp_read(s,b,t);
    uint8_t h=wp_read(s,8+((j-K)&3),(j-K)/4);
    wp_tick(s);
    value=wp_gf(s,value^h,re_inv_g[j-K]);
    for(int b=0;b<4;b++) low[b]=t ? wp_read(s,b,t-1) : 0;
    wp_tick(s);
    for(int r=0;r<2;r++) delta[r]=cache[2*r]^wp_gf(s,value,cache[2*r+1]);
    wp_tick(s);
    if(!delta[0] && !delta[1]) wp_fail("zero discrepancy pair");
    int p=delta[0] && (!delta[1] || ranks[0]<ranks[1]) ? 0 : 1;
    uint8_t reciprocal=wp_inverse(s,delta[p]); wp_tick(s);
    uint8_t ratio=wp_gf(s,delta[1-p],reciprocal);
    // Leading coefficient write overlaps scalar setup, before body writes.
    for(int b=0;b<4;b++) {
        acc[b]=b/2==p ? high[b] : 0;
        wp_put(s,b,t+1,acc[b]);
    }
    wp_tick(s);
    for(int k=t;k>=0;k--) {
        for(int component=0;component<2;component++) {
            int pb=2*p+component,ob=2*(1-p)+component;
            output[pb]=wp_gf(s,high[pb],points[j])^low[pb];
            output[ob]=high[ob]^wp_gf(s,high[pb],ratio);
        }
        for(int b=0;b<4;b++) {
            wp_put(s,b,k,output[b]);
            next[b]=k>=2 ? wp_read(s,b,k-2) : 0;
        }
        wp_tick(s);
        if(j<N-1) {
            for(int b=0;b<4;b++) acc[b]=wp_gf(s,acc[b],points[j+1])^output[b];
            wp_tick(s);
        }
        memcpy(high,low,sizeof high); memcpy(low,next,sizeof low);
    }
    wp_drain(s);
    ranks[p]+=2;
    // Unscheduled full-polynomial oracle: never feeds the machine.
    wb_step ignored={0};
    wb_add_scaled(&oracle[1-p].q,oracle[p].q,ratio,&ignored);
    wb_add_scaled(&oracle[1-p].e,oracle[p].e,ratio,&ignored);
    oracle[p].q=wb_multiply_linear(oracle[p].q,points[j],&ignored);
    oracle[p].e=wb_multiply_linear(oracle[p].e,points[j],&ignored);
    oracle[p].rank+=2;
    for(int r=0;r<2;r++) {
        if(ranks[r]!=wb_rank_shift(&oracle[r],-1)) wp_fail("rank inspector");
        for(int k=0;k<=t+1;k++) {
            if(s->mem[2*r][k]!=oracle[r].q.c[k] ||
               s->mem[2*r+1][k]!=oracle[r].e.c[k]) wp_fail("basis writeback inspector");
        }
        if(j<N-1 && (acc[2*r]!=eval(oracle[r].q,points[j+1]) ||
                      acc[2*r+1]!=eval(oracle[r].e,points[j+1]))) wp_fail("next-point evaluation inspector");
    }
    memcpy(cache,acc,4);
}

static void wp_numerator(wp_machine *s,const uint8_t q[16],int de,int *invalid) {
    wp_context="numerator";
    uint8_t old[4]={0},constant[4]={0};
    wp_rom(s);
    for(int b=0;b<4;b++) { old[b]=wp_read(s,4+b,0); constant[b]=re_g.c[b]; }
    wp_tick(s);
    for(int group=0;group<75;group++) {
        int j=group/5,chunk=group%5;
        for(int b=0;b<4;b++) if(4*chunk+b<=16) {
            int index=j+4*chunk+b;
            uint8_t updated=old[b]^wp_gf(s,q[j],constant[b]);
            wp_put(s,4+(index&3),index/4,updated);
            if(j==14 && index>de+15 && updated) *invalid=1;
        }
        if(group<74) {
            int nj=(group+1)/5,nc=(group+1)%5;
            wp_rom(s);
            for(int b=0;b<4;b++) if(4*nc+b<=16) {
                int index=nj+4*nc+b;
                old[b]=wp_read(s,4+(index&3),index/4);
                constant[b]=re_g.c[4*nc+b];
            }
        }
        wp_tick(s);
    }
    wp_drain(s);
}

typedef struct { uint8_t old[4],next; } wp_div_read;
static wp_div_read wp_div_prepare(wp_machine *s,int power,int chunk,int de) {
    wp_div_read r={{0},0};
    for(int b=0;b<4;b++) if(!(chunk==3 && b==3)) {
        int i=de-1-(4*chunk+b);
        if(i>=0) {
            int index=power+i;
            r.old[b]=wp_read_forward(s,4+(index&3),index/4);
        }
    }
    if(de==0 && chunk==0 && power>0) {
        int index=power-1;
        r.next=wp_read_forward(s,4+(index&3),index/4);
    }
    return r;
}
static int wp_divide(wp_machine *s,const uint8_t e[16],int de,uint8_t f[16]) {
    wp_context="quotient";
    uint8_t reciprocal=wp_inverse(s,e[de]);
    int index=de+15;
    uint8_t lead=wp_read_forward(s,4+(index&3),index/4);
    wp_tick(s);
    uint8_t factor=wp_gf(s,lead,reciprocal),next_lead=0;
    wp_div_read read=wp_div_prepare(s,15,0,de);
    wp_tick(s);
    f[15]=factor; int remainder=0;
    for(int group=0;group<64;group++) {
        int power=15-group/4,chunk=group%4;
        uint8_t next_factor=0;
        if(de==0 && chunk==0) next_lead=read.next;
        for(int b=0;b<4;b++) {
            if(chunk==3 && b==3) {
                next_factor=wp_gf(s,power ? next_lead : 0,reciprocal);
                int head=power+de;
                wp_put(s,4+(head&3),head/4,0);
            } else {
                int i=de-1-(4*chunk+b);
                uint8_t product=wp_gf(s,factor,i>=0 ? e[i] : 0);
                if(i>=0) {
                    uint8_t updated=read.old[b]^product;
                    int destination=power+i;
                    wp_put(s,4+(destination&3),destination/4,updated);
                    if(chunk==0 && b==0) next_lead=updated;
                    if(power==0 && updated) remainder=1;
                }
            }
        }
        if(group<63) {
            int np=15-(group+1)/4,nc=(group+1)%4;
            read=wp_div_prepare(s,np,nc,de);
        }
        wp_tick(s);
        if(chunk==3 && power>0) { factor=next_factor; f[power-1]=factor; }
    }
    wp_drain(s);
    return !remainder;
}

static int wp_decode(const uint8_t *received,uint8_t *message,int stages[5]) {
    wp_context="online";
    wp_machine s; wp_init(&s);
    uint8_t cache[4]={1,0,0,1}; int ranks[2]={0,-1};
    wb_row oracle[2]={0}; oracle[0].q.c[0]=1; oracle[1].e.c[0]=1;
    oracle[0].rank=0; oracle[1].rank=-1;
    for(int j=0;j<N;j++) {
        wp_arrival(&s,j);
        if(j<K) wp_anchor(&s,j,received[j]);
        else wp_basis_point(&s,j,received[j],cache,ranks,oracle);
        wp_queue(&s,j+1);
    }
    stages[0]=s.cycle;
    wp_tick(&s); // Last low coefficient has just committed on a read-first RAM.
    int winner=ranks[0]<ranks[1] ? 0 : 1,de=-1;
    uint8_t q[16],e[16],f[16];
    for(int k=0;k<16;k++) {
        q[k]=wp_read(&s,2*winner,k); e[k]=wp_read(&s,2*winner+1,k);
        wp_tick(&s);
        if(e[k]) de=k;
    }
    wp_tick(&s); stages[1]=s.cycle;
    if(de<0 || q[15]) wp_fail("selected basis degree guard");
    int invalid=0;
    wp_numerator(&s,q,de,&invalid); stages[2]=s.cycle;
    int ok=wp_divide(&s,e,de,f) && !invalid; stages[3]=s.cycle;
    if(ok) for(int k=0;k<31;k++)
        if(s.mem[4+(k&3)][k/4]) wp_fail("exact remainder inspector");
    // Sixteen outputs, four Horner chains. One anchor RAM read per bank.
    for(int first=N-K;first<N;first+=4) {
        uint8_t acc[4],h[4];
        for(int b=0;b<4;b++) {
            int hi=first+b-K;
            h[b]=wp_read(&s,8+(hi&3),hi/4); acc[b]=f[15];
        }
        wp_tick(&s);
        for(int k=14;k>=0;k--) {
            for(int b=0;b<4;b++) acc[b]=wp_gf(&s,acc[b],points[first+b])^f[k];
            wp_tick(&s);
        }
        for(int b=0;b<4;b++) {
            uint8_t v=wp_gf(&s,acc[b]^h[b],weights[first+b]);
            if(ok) message[first+b-(N-K)]=v;
        }
        wp_tick(&s);
    }
    stages[4]=s.cycle;
    if(s.total_products>wp_products_max) wp_products_max=s.total_products;
    if(s.total_reads>wp_reads_max) wp_reads_max=s.total_reads;
    if(s.total_writes>wp_writes_max) wp_writes_max=s.total_writes;
    if((unsigned)s.forward_reads>wp_forwards_max) wp_forwards_max=(unsigned)s.forward_reads;
    return ok;
}

static void wp_negative_tests(void) {
    for(volatile int kind=0;kind<7;kind++) {
        wp_machine s; wp_init(&s); s.background_init=0;
        wp_drain(&s); wp_tick(&s);
        if(setjmp(wp_trap)) { wp_expected_fault=0; continue; }
        wp_expected_fault=1;
        if(kind==0) (void)wp_read(&s,0,7);
        if(kind==1) { (void)wp_read(&s,0,0); (void)wp_read(&s,0,0); }
        if(kind==2) { wp_put(&s,0,0,1); (void)wp_read(&s,0,0); }
        if(kind==3) { wp_put(&s,0,1,1); wp_put(&s,0,2,1); wp_drain(&s); }
        if(kind==4) for(int i=0;i<5;i++) (void)wp_gf(&s,1,1);
        if(kind==5) { wp_rom(&s); wp_rom(&s); }
        if(kind==6) { wp_put(&s,4,0,1); (void)wp_read_forward(&s,4,0); }
        wp_expected_fault=0; wp_fail("negative checker test did not fail");
    }
    wp_machine s; wp_init(&s); s.background_init=0;
    wp_drain(&s); wp_tick(&s); wp_put(&s,4,0,0x5a); wp_drain(&s);
    if(wp_read_forward(&s,4,0)!=0x5a || s.forward_reads!=1)
        wp_fail("writeback bypass positive test");
    puts("WB RETIRE PORT CHECKER: 7/7 negative cases and writeback bypass PASSED");
}
static void wp_compare(const uint8_t *received,const uint8_t *baseline,int baseline_ok) {
    if(!wp_trials) wp_negative_tests();
    uint8_t message[K]={0}; int stages[5];
    int ok=wp_decode(received,message,stages);
    if(ok!=baseline_ok || (ok && memcmp(message,baseline,K))) {
        fprintf(stderr,"WB retire disagreement case=%u\n",wp_trials); exit(3);
    }
    int post=stages[4]-(N-1)*16;
    if(wp_latency<0) { wp_latency=post; memcpy(wp_stages,stages,sizeof stages); }
    if(post!=wp_latency) wp_fail("data-dependent completion");
    for(int i=0;i<5;i++) if(stages[i]!=wp_stages[i]) wp_fail("data-dependent stage boundary");
    wp_trials++; wp_accepted+=ok;
}
static void wp_report(void) {
    printf("WB RETIRE: %u/%u bounded-decision comparisons PASSED accepted=%u\n",wp_trials,wp_trials,wp_accepted);
    printf("WB RETIRE FIXED CALENDAR: gf_lanes=4 gap=16 post_last=%d max_waiting=%u\n",wp_latency,wp_peak_waiting);
    printf("WB RETIRE STAGES: online_tail=%d load=%d numerator=%d quotient=%d output=%d\n",
           wp_stages[0]-(N-1)*16,wp_stages[1]-wp_stages[0],wp_stages[2]-wp_stages[1],
           wp_stages[3]-wp_stages[2],wp_stages[4]-wp_stages[3]);
    printf("WB RETIRE RESOURCE EVENTS: GF_products=%u max_reads=%u max_writes=%u max_forwarded_reads=%u\n",
           wp_products_max,wp_reads_max,wp_writes_max,wp_forwards_max);
    puts("WB RETIRE: port/GF budget model only; no LUT/frequency/RTL or C-invalid-payload equivalence claim");
}
