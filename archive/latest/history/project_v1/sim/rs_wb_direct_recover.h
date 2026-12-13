// Exact direct-form recovery screen. Calendar is not yet a RAM-port proof.
static poly direct_q,direct_e,direct_h;
static unsigned direct_cases,direct_accepts;
static unsigned direct_num_jobs,direct_quotient_jobs,direct_remainder_jobs;
static FILE *direct_export_num,*direct_export_quot,*direct_export_rem;
static int direct_recover(uint8_t message[K]) {
    uint8_t numerator[31]={0},f[K]={0},remainder[15]={0};
    int de=degree(direct_e),bad=degree(direct_q)>=15 || de<0 || de>15;
    if(de<0 || de>15) de=0;
    uint8_t reciprocal=direct_e.c[de] ? inv(direct_e.c[de]) : 1;
    unsigned nj=0,qj=0,rj=0;
    for(int k=30;k>=0;k--) {
        int first=k>16 ? k-16 : 0,last=k<14 ? k : 14;
        for(int base=first;base<=last;base+=4) {
            nj++;
            for(int lane=0;lane<4 && base+lane<=last;lane++) {
                int j=base+lane;
                numerator[k]^=mul(direct_q.c[j],re_g.c[k-j]);
            }
        }
        if(k>de+15 && numerator[k]) bad=1;
    }
    for(int p=15;p>=0;p--) {
        int head=p+de;
        uint8_t value=numerator[head];
        for(int base=p+1;base<16;base+=4) {
            qj++;
            for(int lane=0;lane<4 && base+lane<16;lane++) {
                int j=base+lane,i=head-j;
                value^=mul(i>=0 && i<de ? direct_e.c[i] : 0,f[j]);
            }
        }
        f[p]=mul(value,reciprocal);
    }
    for(int k=0;k<15;k++) {
        uint8_t value=numerator[k];
        for(int base=0;base<=k;base+=4) {
            rj++;
            for(int lane=0;lane<4 && base+lane<=k;lane++) {
                int j=base+lane;
                value^=mul(direct_e.c[k-j],f[j]);
            }
        }
        remainder[k]=value;
        if(k<de && value) bad=1;
    }
    if(nj!=76 || qj!=36 || rj!=36) {
        fputs("direct recovery public job count failed\n",stderr); exit(3);
    }
    if(re_export_selected && direct_export_num && direct_export_quot) {
        for(int k=0;k<31;k++) fprintf(direct_export_num,"%02x\n",numerator[k]);
        for(int k=0;k<16;k++) fprintf(direct_export_quot,"%02x\n",f[k]);
        for(int k=0;k<15;k++) fprintf(direct_export_rem,"%02x\n",remainder[k]);
    }
    direct_num_jobs=nj; direct_quotient_jobs=qj; direct_remainder_jobs=rj;
    memset(message,0,K);
    if(!bad) {
        poly result=direct_h;
        for(int k=0;k<K;k++) result.c[k]^=f[k];
        for(int j=N-K;j<N;j++) message[j-(N-K)]=mul(weights[j],eval(result,points[j]));
    }
    direct_cases++; direct_accepts+=!bad;
    return !bad;
}
