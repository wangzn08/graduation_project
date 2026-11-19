// Public, parameter-fixed address schedules. Operand coefficients remain in
// private banks; these ROMs store only addresses, masks and operation tags.
module hqc_recovery_schedule
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    #(parameter bit SHARE_PREFIX_ROM=0)
`endif
(
    input wire clk,
    input wire [6:0] num_address,
    input wire [5:0] rem_address,
    input wire [9:0] quot_address,
    output logic [46:0] num_word,
    output logic [34:0] rem_word,
    output logic [31:0] quot_word
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    ,input wire rst_n,recover_owner,num_issue,
    input wire [31:0] shared_prefix_address,
    input wire shared_prefix_enable,shared_prefix_real,
    output wire [63:0] shared_prefix_coefficient
`endif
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
    function automatic logic [46:0] numerator_entry(input int k,first,last,base);
        logic [3:0] mask,qmask;
        logic [7:0] qrows;
        logic [19:0] aindices;
        logic [14:0] tag;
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
        return {tag,qmask,qrows,aindices};
    endfunction
    initial begin
        int address,first,last;
        logic [3:0] mask,evalid,fvalid,paired;
        logic [7:0] erows,frows;
        logic [46:0] entry;
        logic [14:0] tag;
        address=0;
        for(int k=30;k>=0;k--) begin
            first=k>16 ? k-16:0; last=k<14 ? k:14;
            for(int base=first;base<=last;base+=4) begin
                entry=numerator_entry(k,first,last,base);
                num_rom[address]=entry;
                num_control_rom[address]=entry[31:20]; address++;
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
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    function automatic logic [15:0] prefix_entry(input int index);
        int a,b,c,d;
        a=index%4; b=(index/4)%4; c=(index/16)%4; d=index/64;
        return {4'(a-b-c+d),4'(a+b-c-d),4'(a+c-b-d),4'(a+b+c+d-6)};
    endfunction
    if(SHARE_PREFIX_ROM) begin : g_overlay
        wire [35:0] numerator;
        assign num_rest_q={numerator[34:20],12'd0,numerator[19:0]};
        for(genvar bank=0;bank<2;bank++) begin : g_bank
            // Low rows are NUM; high rows are the RM prefix, read on either port.
            (* rom_style="block" *) logic [17:0] table_q[0:511];
            logic [17:0] a_q,b_q;
            wire [8:0] a_address=recover_owner ? {2'b00,num_address} :
                {1'b1,shared_prefix_address[16*bank +:8]};
            wire [8:0] b_address={1'b1,shared_prefix_address[16*bank+8 +:8]};
            initial begin
                int address,first,last;
                logic [46:0] entry;
                logic [35:0] value;
                address=0;
                for(int k=30;k>=0;k--) begin
                    first=k>16 ? k-16:0; last=k<14 ? k:14;
                    for(int base=first;base<=last;base+=4) begin
                        entry=numerator_entry(k,first,last,base);
                        value={1'b0,entry[46:32],entry[19:0]};
                        table_q[address]=value[18*bank +:18];
                        address++;
                    end
                end
                for(int i=0;i<256;i++) table_q[256+i]={2'b00,prefix_entry(i)};
            end
            always_ff @(posedge clk) if(recover_owner || shared_prefix_enable)
                a_q<=table_q[a_address];
            always_ff @(posedge clk) if(!recover_owner && shared_prefix_enable)
                b_q<=table_q[b_address];
            assign numerator[18*bank +:18]=a_q;
            assign shared_prefix_coefficient[32*bank +:32]={b_q[15:0],a_q[15:0]};
        end
`ifndef SYNTHESIS
        logic rm_check_q;
        logic [31:0] rm_tag_q;
        logic [46:0] num_expected_q;
        always @(posedge clk) begin
            rm_check_q<=rst_n && !recover_owner && shared_prefix_enable;
            rm_tag_q<=shared_prefix_address;
            num_expected_q<=num_rom[num_address];
            if(rst_n) begin
                assert(!(recover_owner && shared_prefix_real)) else $fatal(1,"RM lost ROM ownership");
                if(num_issue) assert(recover_owner && num_word===num_expected_q)
                    else $fatal(1,"Shared NUM table changed the issue response");
                if(rm_check_q) for(int i=0;i<4;i++)
                    if(!$isunknown(rm_tag_q[8*i +:8]))
                        assert(shared_prefix_coefficient[16*i +:16]===prefix_entry(int'(rm_tag_q[8*i +:8])))
                            else $fatal(1,"Shared RM table changed the lookup response");
            end
        end
`endif
    end else begin : g_private_num
        assign shared_prefix_coefficient=0;
`endif
        always_ff @(posedge clk) num_rest_q<=num_rom[num_address];
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    end
`endif
    always_ff @(posedge clk) begin
        num_control_q<=num_control_rom[num_address];
        rem_word<=rem_rom[rem_address];
        quot_rest_q<=quot_rom[quot_address];
        quot_f_q<=quot_f_rom[quot_address[5:0]];
    end
endmodule
