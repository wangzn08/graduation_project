// Public, parameter-fixed address schedules. Operand coefficients remain in
// private banks; these ROMs store only addresses, masks and operation tags.
module hqc_recovery_schedule(
    input wire clk,
    input wire [6:0] num_address,
    input wire [5:0] rem_address,
    input wire [9:0] quot_address,
    output logic [46:0] num_word,
    output logic [34:0] rem_word,
    output logic [31:0] quot_word
);
    (* rom_style="block" *) logic [46:0] num_rom[0:75];
    (* rom_style="distributed" *) logic [34:0] rem_rom[0:35];
    (* rom_style="block" *) logic [31:0] quot_rom[0:1023];
    // Only timing-critical address fields use tiny registered LUT ROMs.
    (* rom_style="distributed" *) logic [11:0] num_control_rom[0:75];
    (* rom_style="distributed" *) logic [11:0] quot_f_rom[0:63];
    logic [11:0] num_control_q,quot_f_q;
    logic [46:0] num_rest_q;
    logic [31:0] quot_rest_q;
    assign num_word={num_rest_q[46:32],num_control_q,num_rest_q[19:0]};
`ifdef HQC_QUOTIENT_FACTORED
    hqc_quotient_schedule_factored u_quotient (.clk,.address(quot_address),.word_out(quot_word));
`else
    assign quot_word={quot_f_q,quot_rest_q[19:0]};
`endif
    initial begin
        int address,first,last;
        logic [3:0] mask,qmask,evalid,fvalid,paired;
        logic [7:0] qrows,erows,frows;
        logic [19:0] aindices;
        logic [14:0] tag;
        address=0;
        for(int k=30;k>=0;k--) begin
            first=k>16 ? k-16:0; last=k<14 ? k:14;
            for(int base=first;base<=last;base+=4) begin
                mask=0; qmask=0; qrows=0; aindices=0;
                for(int lane=0;lane<4;lane++) mask[lane]=base+lane<=last;
                tag={5'(k),4'(base),mask,1'(base==first),1'(base+4>last)};
                for(int bank=0;bank<4;bank++) begin
                    int rotation,j;
                    rotation=(bank-(base%4)+4)%4; j=base+rotation;
                    if(mask[rotation]) begin
                        qmask[bank]=1; qrows[2*bank +:2]=2'(j/4);
                        aindices[5*bank +:5]=5'(k-j);
                    end
                end
                num_rom[address]={tag,qmask,qrows,aindices};
                num_control_rom[address]={qmask,qrows}; address++;
            end
        end
        address=0;
        for(int k=0;k<15;k++) for(int base=0;base<=k;base+=4) begin
            int span;
            span=k-base; mask=0; frows=0; evalid=0; erows=0;
            for(int bank=0;bank<4;bank++) begin
                mask[bank]=base+bank<=k;
                if(mask[bank]) frows[2*bank +:2]=2'((base+bank)/4);
                if(span>=bank) begin evalid[bank]=1; erows[2*bank +:2]=2'((span-bank)/4); end
            end
            tag={5'(k),4'(base),mask,1'(base==0),1'(base+4>k)};
            rem_rom[address]={tag,frows,evalid,erows}; address++;
        end
        for(int address_q=0;address_q<1024;address_q++) begin
            int degree,power,group_id,base;
            degree=address_q/64; power=(address_q/4)%16; group_id=address_q%4;
            base=power+1+4*group_id;
            fvalid=0; frows=0; evalid=0; erows=0; paired=0;
            for(int bank=0;bank<4;bank++) begin
                int row_id,top;
                row_id=base/4+(bank<base%4 ? 1:0);
                if(row_id<4) begin fvalid[bank]=1; frows[2*bank +:2]=2'(row_id); end
                top=degree>bank ? (degree-1-bank)/4:0;
                if(degree>bank && top>=group_id) begin
                    evalid[bank]=1; erows[2*bank +:2]=2'(top-group_id);
                end
            end
            for(int bank=0;bank<4;bank++) paired[bank]=fvalid[bank] && evalid[(degree+power-bank+32)%4];
            quot_rom[address_q]={fvalid,frows,evalid,erows,paired,1'(base>=12),1'(group_id==0),2'(degree+power)};
            quot_f_rom[address_q%64]={fvalid,frows};
        end
    end
    always_ff @(posedge clk) begin
        num_rest_q<=num_rom[num_address];
        num_control_q<=num_control_rom[num_address];
        rem_word<=rem_rom[rem_address];
        quot_rest_q<=quot_rom[quot_address];
        quot_f_q<=quot_f_rom[quot_address[5:0]];
    end
endmodule
