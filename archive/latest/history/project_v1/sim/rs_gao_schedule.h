// Cycle/port model, not RTL: SDP banks, read latency 1, RMW write at +2.
#include <setjmp.h>
static jmp_buf sched_fault_trap;
static int sched_expected_fault;
typedef struct { int set,addr; uint8_t value; } sched_write;
typedef struct {
    uint8_t mem[2][64], valid[2][64], cache[8], f[16];
    int due[2][64], reads[2][8], writes[2][8];
    sched_write pending[3][16];
    int pending_count[3], cycle, lanes, rom_stamp;
    int rom_j,rom_word,rom_due,cache_j,cache_word;
    int ra,rb,deg[2]; uint8_t lead[2];
    int retire_mode,track_set,track_limit,track_deg;
    uint8_t track_lead;
} sched_machine;
static void sched_fail(const char *why) {
    if(sched_expected_fault) longjmp(sched_fault_trap,1);
    fprintf(stderr,"GAO schedule violation: %s\n",why); exit(3);
}
static void sched_tick(sched_machine *s) {
    s->cycle++;
    int slot=s->cycle%3;
    for(int i=0;i<s->pending_count[slot];i++) {
        sched_write w=s->pending[slot][i]; int bank=w.addr%s->lanes;
        if(s->writes[w.set][bank]==s->cycle) sched_fail("two writes per bank");
        s->writes[w.set][bank]=s->cycle;
        s->mem[w.set][w.addr]=w.value; s->valid[w.set][w.addr]=1;
        if(w.set==s->track_set && w.addr<s->track_limit &&
           w.value && w.addr>s->track_deg) {
            s->track_deg=w.addr; s->track_lead=w.value;
        }
    }
    s->pending_count[slot]=0;
    if(s->rom_due==s->cycle) {
        for(int i=0;i<8;i++) {
            int k=s->rom_word*8+i;
            s->cache[i]=s->rom_j==46 ?
                (k<47 ? modulus.c[k] : 0) : (k<N ? matrix[s->rom_j][k] : 0);
        }
        s->cache_j=s->rom_j; s->cache_word=s->rom_word;
    }
}
static void sched_rom(sched_machine *s,int j,int word) {
    if(s->rom_stamp==s->cycle) sched_fail("two wide ROM reads");
    s->rom_stamp=s->cycle; s->rom_j=j; s->rom_word=word; s->rom_due=s->cycle+1;
}
static uint8_t sched_read(sched_machine *s,int set,int addr) {
    if(addr<0 || addr>=64) sched_fail("address range");
    int bank=addr%s->lanes;
    if(s->reads[set][bank]==s->cycle) sched_fail("two reads per bank");
    if(!s->valid[set][addr]) sched_fail("uninitialized read");
    if(s->due[set][addr]>=s->cycle) sched_fail("RMW RAW/read-first collision");
    s->reads[set][bank]=s->cycle;
    return s->mem[set][addr];
}
static void sched_put(sched_machine *s,int set,int addr,uint8_t value) {
    int slot=(s->cycle+2)%3, n=s->pending_count[slot];
    if(n>=16 || s->due[set][addr]>=s->cycle) sched_fail("pending write collision");
    s->pending[slot][n]=(sched_write){set,addr,value};
    s->pending_count[slot]++;
    s->due[set][addr]=s->cycle+2;
}
static int sched_scan(sched_machine *s,int set,int base,int count,uint8_t *lead) {
    int d=-1; *lead=0;
    for(int first=0;first<count;first+=s->lanes) {
        for(int lane=0;lane<s->lanes && first+lane<count;lane++) {
            int k=first+lane; uint8_t value=sched_read(s,set,base+k);
            if(value) { d=k; *lead=value; }
        }
        sched_tick(s);
    }
    // One-cycle synchronous read response and registered priority reduction.
    sched_tick(s); sched_tick(s);
    return d;
}
static void sched_swap(sched_machine *s) {
    int temp=s->ra; s->ra=s->rb; s->rb=temp;
}
static uint8_t sched_begin_step(sched_machine *s,int active,int shift,int limit,
                                uint8_t numerator,uint8_t denominator) {
    uint8_t reciprocal=0,factor=0;
    int prefix_cycles=s->retire_mode ? (15+s->lanes-1)/s->lanes : 2;
    s->track_set=s->retire_mode ? s->ra : -1;
    s->track_limit=limit;
    s->track_deg=active ? -1 : s->deg[s->ra];
    s->track_lead=active ? 0 : s->lead[s->ra];
    for(int p=0;p<prefix_cycles;p++) {
        if(s->retire_mode) for(int lane=0;lane<s->lanes;lane++) {
            int i=p*s->lanes+lane;
            if(i<shift) {
                uint8_t v=sched_read(s,s->ra,i);
                if(v) { s->track_deg=i; s->track_lead=v; }
            }
        }
        if(p==0) reciprocal=inv(active ? denominator : 1);
        if(p==1) factor=active ? mul(numerator,reciprocal) : 0;
        sched_tick(s);
    }
    return factor;
}
static void sched_end_step(sched_machine *s,int count) {
    if(!s->retire_mode) {
        s->deg[s->ra]=sched_scan(s,s->ra,0,count,&s->lead[s->ra]);
    } else {
        s->deg[s->ra]=s->track_deg; s->lead[s->ra]=s->track_lead;
        // Test-only inspector: these reads never feed the scheduling algorithm.
        int expected=-1; uint8_t leading=0;
        for(int i=0;i<count;i++) if(s->mem[s->ra][i]) {
            expected=i; leading=s->mem[s->ra][i];
        }
        if(expected!=s->track_deg || leading!=s->track_lead)
            sched_fail("retirement degree witness disagrees with full-memory oracle");
    }
    s->track_set=-1;
}
static void sched_update(sched_machine *s,int src_base,int dst_base,int count,
                         int dst_limit,int shift,uint8_t factor,int active) {
    for(int first=0;first<count;first+=s->lanes) {
        for(int lane=0;lane<s->lanes && first+lane<count;lane++) {
            int i=first+lane, j=i+shift;
            uint8_t b=sched_read(s,s->rb,src_base+i);
            uint8_t product=mul(factor,b);
            if(j>=dst_limit) {
                if(active && product) sched_fail("discarded nonzero coefficient");
            } else {
                uint8_t a=sched_read(s,s->ra,dst_base+j);
                sched_put(s,s->ra,dst_base+j,a^product);
            }
        }
        sched_tick(s);
    }
}
typedef struct { int first,last_input,interp_end,end,queued,stage[5]; } sched_result;
static int scheduled_decode(const uint8_t *r,uint8_t *message,int lanes,int gap,int retire,
                            sched_result *result) {
    sched_machine s; memset(&s,0,sizeof s); s.lanes=lanes; s.ra=0; s.rb=1;
    s.rom_due=s.rom_stamp=s.cache_j=s.cache_word=-1;
    s.retire_mode=retire; s.track_set=-1;
    for(int b=0;b<2;b++) {
        for(int i=0;i<64;i++) s.due[b][i]=-1;
        for(int i=0;i<8;i++) s.reads[b][i]=s.writes[b][i]=-1;
    }
    // One wide constant ROM fetch; halves cached when lanes=4.
    sched_rom(&s,46,0); sched_tick(&s);
    for(int first=0;first<64;first+=lanes) {
        for(int lane=0;lane<lanes;lane++) {
            int k=first+lane;
            if(s.cache_j!=46 || s.cache_word!=k/8) sched_fail("init ROM latency");
            sched_put(&s,0,k,k<47 ? s.cache[k%8] : 0);
            sched_put(&s,1,k,k==48 ? 1 : 0);
        }
        if(first+lanes<64 && (first+lanes)/8!=first/8)
            sched_rom(&s,46,(first+lanes)/8);
        sched_tick(&s);
    }
    sched_tick(&s); sched_tick(&s);
    int starts[N], arrivals[N]; result->first=s.cycle;
    for(int j=0;j<N;j++) {
        arrivals[j]=result->first+j*gap;
        while(s.cycle<arrivals[j]) sched_tick(&s);
        starts[j]=s.cycle;
        sched_rom(&s,j,0); sched_tick(&s);
        for(int first=0;first<N;first+=lanes) {
            for(int lane=0;lane<lanes && first+lane<N;lane++) {
                int k=first+lane;
                if(s.cache_j!=j || s.cache_word!=k/8) sched_fail("matrix ROM latency");
                uint8_t a=sched_read(&s,1,k);
                sched_put(&s,1,k,a^mul(r[j],s.cache[k%8]));
            }
            if(first+lanes<N && (first+lanes)/8!=first/8)
                sched_rom(&s,j,(first+lanes)/8);
            sched_tick(&s);
        }
    }
    sched_tick(&s); sched_tick(&s);
    result->last_input=arrivals[N-1]; result->interp_end=s.cycle; result->queued=0;
    for(int j=0;j<N;j++) {
        int started=0;
        for(int k=0;k<N;k++) started+=starts[k]<=arrivals[j];
        int queued=j+1-started;
        if(queued>result->queued) result->queued=queued;
    }
    s.deg[0]=46; s.lead[0]=1;
    s.deg[1]=sched_scan(&s,1,0,47,&s.lead[1]);
    result->stage[0]=s.cycle;
    for(int slot=0;slot<30;slot++) {
        if(s.deg[s.ra]<s.deg[s.rb]) sched_swap(&s);
        int active=s.deg[s.rb]>=31;
        int shift=active ? s.deg[s.ra]-s.deg[s.rb] : 0;
        uint8_t factor=sched_begin_step(&s,active,shift,47,s.lead[s.ra],s.lead[s.rb]);
        int remainder_count=47;
#ifdef HQC_GAO_PUBLIC_WINDOW
        // After s active leading cancellations, the smaller remainder
        // has degree <=45-floor(s/2). Only that source is multiplied.
        // This calendar depends only on the public slot number. Inactive
        // slots are identity updates and retain their cached degree.
        remainder_count=46-slot/2;
        if(active && s.deg[s.rb]>=remainder_count)
            sched_fail("public remainder degree envelope violated");
#endif
        sched_update(&s,0,0,remainder_count,47,shift,factor,active);
        sched_update(&s,48,48,16,16,shift,factor,active);
        sched_tick(&s); sched_tick(&s);
        sched_end_step(&s,47);
    }
    if(s.deg[s.ra]<s.deg[s.rb]) sched_swap(&s);
    if(s.deg[s.rb]>=31) sched_fail("30 EEA slots insufficient");
    result->stage[1]=s.cycle;
    int ok=1, dd=-1; uint8_t dl=0;
    // Copy the divisor to the other physical set: otherwise quotient RMW
    // would require two reads from the same SDP bank.
    for(int first=0;first<16;first+=lanes) {
        for(int lane=0;lane<lanes;lane++) {
            int k=first+lane;
            uint8_t v=sched_read(&s,s.rb,48+k);
            if(v) { dd=k; dl=v; }
            sched_put(&s,s.ra,48+k,v);
        }
        sched_tick(&s);
    }
    sched_tick(&s); sched_tick(&s);
    sched_swap(&s); // Destination R is now ra, copied divisor is rb.
    result->stage[2]=s.cycle;
    if(dd<0 || s.deg[s.ra]-dd>=16) ok=0;
    for(int slot=0;slot<16;slot++) {
        int active=ok && s.deg[s.ra]>=dd;
        int shift=active ? s.deg[s.ra]-dd : 0;
        uint8_t factor=sched_begin_step(&s,active,shift,31,s.lead[s.ra],dl);
        if(active) s.f[shift]=factor; // One write to a 16-byte register file.
        sched_update(&s,48,0,16,31,shift,factor,active);
        sched_tick(&s); sched_tick(&s);
        sched_end_step(&s,31);
    }
    if(s.deg[s.ra]>=0) ok=0;
    result->stage[3]=s.cycle;
    int distance=0;
    int first_point=0;
#ifdef HQC_GAO_CERTIFICATE_SCHEDULE
    first_point=N-K;
#endif
    for(int first=first_point;first<N;first+=lanes) {
        uint8_t acc[8];
        for(int lane=0;lane<lanes;lane++) acc[lane]=s.f[15];
        sched_tick(&s); // Point/weight bank load and coefficient broadcast.
        for(int k=14;k>=0;k--) {
            for(int lane=0;lane<lanes && first+lane<N;lane++)
                acc[lane]=mul(acc[lane],points[first+lane])^s.f[k];
            sched_tick(&s); // One-cycle GF feedback; not a pipelined >1-cycle GF.
        }
        for(int lane=0;lane<lanes && first+lane<N;lane++)
            acc[lane]=mul(acc[lane],weights[first+lane]);
        sched_tick(&s);
        for(int lane=0;lane<lanes && first+lane<N;lane++) {
            int j=first+lane;
#ifndef HQC_GAO_CERTIFICATE_SCHEDULE
            distance+=acc[lane]!=r[j];
#endif
            if(j>=30) message[j-30]=acc[lane];
        }
#ifndef HQC_GAO_CERTIFICATE_SCHEDULE
        sched_tick(&s); // One read per bank of a separate 46-byte received buffer.
#endif
    }
    result->end=s.cycle;
    result->stage[4]=s.cycle;
#ifdef HQC_GAO_CERTIFICATE_SCHEDULE
    (void)distance;
    return ok;
#else
    return ok && distance<=15;
#endif
}
static void sched_negative_tests(void) {
    for(volatile int kind=0;kind<5;kind++) {
        sched_machine s; memset(&s,0,sizeof s);
        s.lanes=8; s.rom_stamp=s.rom_due=s.track_set=-1;
        for(int b=0;b<2;b++) {
            for(int i=0;i<64;i++) { s.due[b][i]=-1; s.valid[b][i]=kind!=0; }
            for(int i=0;i<8;i++) s.reads[b][i]=s.writes[b][i]=-1;
        }
        if(setjmp(sched_fault_trap)) { sched_expected_fault=0; continue; }
        sched_expected_fault=1;
        if(kind==0) (void)sched_read(&s,0,0);
        if(kind==1) { (void)sched_read(&s,0,0); (void)sched_read(&s,0,8); }
        if(kind==2) { sched_put(&s,0,0,1); (void)sched_read(&s,0,0); }
        if(kind==3) { sched_rom(&s,0,0); sched_rom(&s,0,1); }
        if(kind==4) {
            sched_put(&s,0,0,1); sched_put(&s,0,8,1);
            sched_tick(&s); sched_tick(&s);
        }
        sched_expected_fault=0;
        sched_fail("negative port-check test unexpectedly passed");
    }
    puts("SCHEDULE PORT CHECKER: 5/5 negative cases PASSED");
}

#ifdef HQC_GAO_PUBLIC_WINDOW
static void sched_degree_envelope_test(void) {
    uint8_t states[47][47]={{0}}, next[47][47];
    unsigned transitions=0;
    // Only active pairs matter; once the smaller degree drops below 31,
    // subsequent public slots are identity operations.
    for(int b=31;b<=45;b++) states[46][b]=1;
    for(int slot=0;slot<30;slot++) {
        memset(next,0,sizeof next);
        for(int a=31;a<=46;a++) for(int b=31;b<=a;b++) if(states[a][b]) {
            if(b>45-slot/2) sched_fail("exhaustive degree envelope check failed");
            for(int after=31;after<a;after++) {
                int high=after>b ? after : b, low=after<b ? after : b;
                next[high][low]=1; transitions++;
            }
        }
        memcpy(states,next,sizeof states);
    }
    for(int a=31;a<=46;a++) for(int b=31;b<=a;b++)
        if(states[a][b]) sched_fail("active degree pair after 30 slots");
    printf("PUBLIC DEGREE ENVELOPE: all active integer-degree paths PASSED transitions=%u\n",transitions);
}
#endif
