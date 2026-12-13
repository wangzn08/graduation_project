// Four-product direct-form recovery calendar with synchronous read snapshots.
#include <setjmp.h>
typedef struct {
    uint8_t cache[3][16],valid[3][16],n[32],nvalid[32],h[30];
    int reads[3][4],writes[3][4],ar[4],pr[4],hr[4],nr,nra,nw,cycle,gf,ir,inverse_ops;
    int fp,np,fa,na,forwarding,forwards;
    uint8_t fv,nv;
} ds_machine;
typedef struct {uint8_t a[4],b[4],n; int k,first,last;} ds_job;
static jmp_buf ds_trap;
static int ds_expected_fault;
static unsigned ds_trials,ds_clocks,ds_forward_count;
static void ds_fail(const char *reason) {
    if(ds_expected_fault) longjmp(ds_trap,1);
    fprintf(stderr,"direct schedule violation: %s\n",reason); exit(3);
}
static void ds_init(ds_machine *m) {
    memset(m,0,sizeof *m); m->forwarding=1;
    m->nr=m->nw=m->ir=-1;
    for(int bank=0;bank<4;bank++) {
        m->ar[bank]=m->pr[bank]=m->hr[bank]=-1;
        for(int set=0;set<3;set++) m->reads[set][bank]=m->writes[set][bank]=-1;
    }
}
static void ds_tick(ds_machine *m) {
    if(m->fp) {m->cache[2][m->fa]=m->fv; m->valid[2][m->fa]=1; m->fp=0;}
    if(m->np) {m->n[m->na]=m->nv; m->nvalid[m->na]=1; m->np=0;}
    m->cycle++; m->gf=0;
}
static uint8_t ds_read(ds_machine *m,int set,int address) {
    if(set<0 || set>=3 || address<0 || address>=16) ds_fail("cache address");
    int bank=address%4;
    if(m->reads[set][bank]==m->cycle) ds_fail("two cache reads per bank");
    m->reads[set][bank]=m->cycle;
    if(set==2 && m->fp && m->fa==address) {
        if(!m->forwarding) ds_fail("missing same-edge F write/read bypass");
        m->forwards++; return m->fv;
    }
    if(!m->valid[set][address]) ds_fail("uninitialized cache read");
    return m->cache[set][address];
}
static uint8_t ds_a_read(ds_machine *m,int address) {
    if(address<0 || address>16) ds_fail("A ROM address");
    int bank=address%4;
    if(m->ar[bank]==m->cycle) ds_fail("two constant-ROM reads per bank");
    m->ar[bank]=m->cycle;
    return re_g.c[address];
}
static uint8_t ds_n_read(ds_machine *m,int address) {
    if(address<0 || address>=32) ds_fail("N address");
    if(m->nr==m->cycle) ds_fail("two N reads");
    m->nr=m->cycle; m->nra=address;
    if(m->np && m->na==address) ds_fail("N read-first collision");
    if(!m->nvalid[address]) ds_fail("uninitialized N read");
    return m->n[address];
}
static void ds_n_put(ds_machine *m,int address,uint8_t value) {
    if(address<0 || address>=32 || m->nw==m->cycle || m->np) ds_fail("N write ownership");
    if(m->nr==m->cycle && m->nra==address) ds_fail("N write/read collision");
    m->nw=m->cycle; m->na=address; m->nv=value; m->np=1;
}
static uint16_t ds_metadata(ds_machine *m,int bank,int group) {
    if(bank<0 || bank>=4 || group<0 || group>=4) ds_fail("output ROM address");
    if(m->pr[bank]==m->cycle) ds_fail("two output-ROM reads per bank");
    m->pr[bank]=m->cycle;
    int j=N-K+4*group+bank;
    return (uint16_t)points[j]<<8|weights[j];
}
static uint8_t ds_h_read(ds_machine *m,int address) {
    if(address<0 || address>=30) ds_fail("anchor address");
    int bank=address%4;
    if(m->hr[bank]==m->cycle) ds_fail("two anchor reads per bank");
    m->hr[bank]=m->cycle;
    return m->h[address];
}
static void ds_f_put(ds_machine *m,int address,uint8_t value) {
    int bank=address%4;
    if(address<0 || address>=16 || m->fp || m->writes[2][bank]==m->cycle) ds_fail("F write ownership");
    m->writes[2][bank]=m->cycle; m->fa=address; m->fv=value; m->fp=1;
}
static uint8_t ds_mul(ds_machine *m,uint8_t a,uint8_t b) {
    if(++m->gf>4) ds_fail("more than four products in a cycle");
    return mul(a,b);
}
static uint8_t ds_inverse(ds_machine *m,uint8_t value) {
    if(m->ir==m->cycle) ds_fail("two inverse operations in a cycle");
    m->ir=m->cycle; m->inverse_ops++;
    return inv(value);
}
static uint8_t ds_mac(ds_machine *m,ds_job job) {
    uint8_t value=0;
    for(int lane=0;lane<4;lane++) value^=ds_mul(m,job.a[lane],job.b[lane]);
    return value;
}
static ds_job ds_num_request(ds_machine *m,int k,int base) {
    ds_job job={{0},{0},0,k,0,0};
    int first=k>16 ? k-16 : 0,last=k<14 ? k : 14;
    job.first=base==first; job.last=base+4>last;
    for(int lane=0;lane<4 && base+lane<=last;lane++) {
        int j=base+lane;
        job.a[lane]=ds_read(m,0,j); job.b[lane]=ds_a_read(m,k-j);
    }
    return job;
}
static ds_job ds_fe_request(ds_machine *m,int k,int base,int de,int remainder) {
    ds_job job={{0},{0},0,k,0,0};
    int first=remainder ? 0 : k+1,last=remainder ? k : 15;
    uint8_t e_values[4]={0};
    if(!remainder) for(int bank=0;bank<4;bank++) {
        int top=de-1,group=(base-first)/4;
        while(top>=0 && top%4!=bank) top--;
        top-=4*group;
        if(top>=0) e_values[bank]=ds_read(m,1,top);
    }
    job.first=base==first; job.last=base+4>last;
    if(job.first) job.n=ds_n_read(m,remainder ? k : de+k);
    for(int lane=0;lane<4 && base+lane<=last;lane++) {
        int j=base+lane,i=(remainder ? k : de+k)-j;
        job.a[lane]=i>=0 && (remainder || i<de) ? (remainder ? ds_read(m,1,i) : e_values[i%4]) : 0;
        job.b[lane]=ds_read(m,2,j);
    }
    return job;
}
static void ds_negative_tests(void) {
    for(volatile int kind=0;kind<12;kind++) {
        ds_machine m; ds_init(&m);
        if(setjmp(ds_trap)) {ds_expected_fault=0; continue;}
        ds_expected_fault=1;
        if(kind==0) (void)ds_read(&m,0,0);
        if(kind==1) {m.valid[0][0]=m.valid[0][4]=1; (void)ds_read(&m,0,0); (void)ds_read(&m,0,4);}
        if(kind==2) for(int lane=0;lane<5;lane++) (void)ds_mul(&m,1,1);
        if(kind==3) {m.forwarding=0; ds_f_put(&m,15,99); (void)ds_read(&m,2,15);}
        if(kind==4) {ds_n_put(&m,0,5); (void)ds_n_read(&m,0);}
        if(kind==5) {ds_f_put(&m,0,1); ds_f_put(&m,4,2);}
        if(kind==6) {m.nvalid[0]=1; (void)ds_n_read(&m,0); ds_n_put(&m,0,9);}
        if(kind==7) {(void)ds_a_read(&m,0); (void)ds_a_read(&m,4);}
        if(kind==8) (void)ds_n_read(&m,31);
        if(kind==9) {(void)ds_metadata(&m,0,0); (void)ds_metadata(&m,0,1);}
        if(kind==10) {(void)ds_h_read(&m,0); (void)ds_h_read(&m,4);}
        if(kind==11) {(void)ds_inverse(&m,1); (void)ds_inverse(&m,2);}
        ds_expected_fault=0; ds_fail("negative test did not reject");
    }
    ds_machine m; ds_init(&m); ds_f_put(&m,15,99);
    if(ds_read(&m,2,15)!=99 || m.forwards!=1) ds_fail("positive F bypass");
    ds_tick(&m); m.forwarding=0;
    if(ds_read(&m,2,15)!=99) ds_fail("committed F value");
}
static void ds_compare(const uint8_t expected[K],int expected_ok) {
    if(!ds_trials) ds_negative_tests();
    ds_machine m; ds_init(&m);
    int de=degree(direct_e),bad=degree(direct_q)>=15 || de<0 || de>15;
    if(de<0 || de>15) de=0;
    uint8_t reciprocal;
    uint8_t message[K]={0};
    for(int j=0;j<30;j++) m.h[j]=eval(direct_h,points[K+j]);
    for(int address=0;address<16;address++) {
        m.writes[0][address%4]=m.writes[1][address%4]=m.cycle;
        m.cache[0][address]=direct_q.c[address]; m.cache[1][address]=direct_e.c[address];
        m.valid[0][address]=m.valid[1][address]=1; ds_tick(&m);
    }
    reciprocal=ds_inverse(&m,direct_e.c[de] ? direct_e.c[de] : 1);
    ds_job jobs[76]; int count=0;
    for(int k=30;k>=0;k--) {
        int first=k>16 ? k-16 : 0,last=k<14 ? k : 14;
        for(int base=first;base<=last;base+=4) {
            ds_job tag={{0},{0},0,k,base,0}; jobs[count++]=tag;
        }
    }
    if(count!=76) ds_fail("numerator descriptor count");
    ds_job current=ds_num_request(&m,jobs[0].k,jobs[0].first);
    uint8_t accumulator=0,head_value=0;
    for(int index=0;index<count;index++) {
        ds_tick(&m);
        accumulator^=ds_mac(&m,current);
        if(current.last) {
            ds_n_put(&m,current.k,accumulator);
            if(current.k>de+15 && accumulator) bad=1;
            accumulator=0;
        }
        if(index+1<count) current=ds_num_request(&m,jobs[index+1].k,jobs[index+1].first);
    }
    head_value=ds_n_read(&m,de+15); ds_tick(&m);
    uint8_t f_head=0;
    ds_job pending={{0},{0},0,0,0,0};
    for(int p=15;p>=0;p--) {
        uint8_t value=head_value;
        if(p<15) {
            int groups=(15-p+3)/4;
            value=pending.n;
            for(int group=0;group<groups;group++) {
                value^=ds_mac(&m,pending);
                if(group+1<groups) pending=ds_fe_request(&m,p,p+1+4*(group+1),de,0);
                ds_tick(&m);
            }
        }
        uint8_t f=ds_mul(&m,value,reciprocal);
        ds_f_put(&m,p,f);
        if(p==15) f_head=f;
        pending=p ? ds_fe_request(&m,p-1,p,de,0) : ds_fe_request(&m,0,0,de,1);
        ds_tick(&m);
    }
    accumulator=0;
    for(int k=0;k<15;k++) {
        int groups=(k+4)/4;
        for(int group=0;group<groups;group++) {
            if(group==0) accumulator=pending.n;
            accumulator^=ds_mac(&m,pending);
            if(group+1<groups) pending=ds_fe_request(&m,k,4*(group+1),de,1);
            else if(k<14) pending=ds_fe_request(&m,k+1,0,de,1);
            ds_tick(&m);
        }
        if(k<de && accumulator) bad=1;
    }
    for(int group=0;group<4;group++) {
        uint8_t acc[4]; for(int lane=0;lane<4;lane++) acc[lane]=f_head;
        uint8_t point_cache[4],weight_cache[4],h_cache[4];
        for(int lane=0;lane<4;lane++) {
            uint16_t metadata=ds_metadata(&m,lane,group);
            point_cache[lane]=(uint8_t)(metadata>>8); weight_cache[lane]=(uint8_t)metadata;
            h_cache[lane]=ds_h_read(&m,14+4*group+lane);
        }
        uint8_t coefficient=ds_read(&m,2,14); ds_tick(&m);
        for(int k=14;k>=0;k--) {
            for(int lane=0;lane<4;lane++) acc[lane]=ds_mul(&m,acc[lane],point_cache[lane])^coefficient;
            if(k) coefficient=ds_read(&m,2,k-1);
            ds_tick(&m);
        }
        for(int lane=0;lane<4;lane++) {
            int j=4*group+lane;
            uint8_t value=ds_mul(&m,acc[lane]^h_cache[lane],weight_cache[lane]);
            message[j]=bad ? 0 : value;
        }
        ds_tick(&m);
    }
    if(m.cycle!=249 || m.forwards!=16 || m.inverse_ops!=1) ds_fail("public calendar or bypass count");
    if((!bad)!=expected_ok || memcmp(message,expected,K)) ds_fail("bounded output mismatch");
    ds_trials++; ds_clocks=(unsigned)m.cycle; ds_forward_count=(unsigned)m.forwards;
}
static void ds_report(void) {
    printf("DIRECT SCHEDULE: %u bounded comparisons PASSED clocks=%u F_bypasses=%u GF_units=4\n",ds_trials,ds_clocks,ds_forward_count);
    puts("DIRECT PORT CHECKER: 12/12 negative cases and positive F bypass PASSED");
    puts("DIRECT SCHEDULE: synchronous snapshots and fixed jobs; RTL synthesis/timing remain unverified");
}
