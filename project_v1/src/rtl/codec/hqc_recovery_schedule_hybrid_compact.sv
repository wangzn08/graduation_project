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
`ifdef HQC_DECODE_OVERLAY_REMAINDER
    ,input wire num_read_phase,rem_issue
`ifdef HQC_DECODE_OVERLAY_EARLY_READ
    ,input wire [8:0] recovery_early_address
`endif
`endif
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
    function automatic logic [34:0] remainder_entry(input int k,base);
        int span;
        logic [3:0] mask,evalid;
        logic [7:0] frows,erows;
        logic [14:0] tag;
        span=k-base; mask=0; frows=0; evalid=0; erows=0;
        for(int bank=0;bank<4;bank++) begin
            mask[bank]=base+bank<=k;
            if(mask[bank]) frows[2*bank +:2]=2'((base+bank)/4);
            if(span>=bank) begin evalid[bank]=1; erows[2*bank +:2]=2'((span-bank)/4); end
        end
        tag={5'(k),4'(base),mask,1'(base==0),1'(base+4>k)};
        return {tag,frows,evalid,erows};
    endfunction
    initial begin
        int address,first,last;
        logic [3:0] evalid,fvalid,paired;
        logic [7:0] erows,frows;
        logic [46:0] entry;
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
            rem_rom[address]=remainder_entry(k,base); address++;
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
`ifdef HQC_DECODE_EXPLICIT_TDP
    function automatic logic [9215:0] make_image(input int bank);
        int address,first,last;
        logic [46:0] entry;
        logic [35:0] value;
        make_image='0;
        address=0;
        for(int k=30;k>=0;k--) begin
            first=k>16 ? k-16:0; last=k<14 ? k:14;
            for(int base=first;base<=last;base+=4) begin
                entry=numerator_entry(k,first,last,base);
                value={1'b0,entry[46:32],entry[19:0]};
                make_image[18*address +:18]=value[18*bank +:18];
                address++;
            end
        end
`ifdef HQC_DECODE_OVERLAY_REMAINDER
        address=128;
        for(int k=0;k<15;k++) for(int base=0;base<=k;base+=4) begin
            value={1'b0,remainder_entry(k,base)};
            make_image[18*address +:18]=value[18*bank +:18];
            address++;
        end
`endif
        for(int i=0;i<256;i++) make_image[18*(256+i) +:18]={2'b00,prefix_entry(i)};
    endfunction
    function automatic logic [255:0] data_init(input logic [9215:0] image,input int block_id);
        for(int row=0;row<16;row++) data_init[16*row +:16]=image[18*(16*block_id+row) +:16];
    endfunction
    function automatic logic [255:0] parity_init(input logic [9215:0] image,input int block_id);
        for(int row=0;row<128;row++) parity_init[2*row +:2]=image[18*(128*block_id+row)+16 +:2];
    endfunction
`endif
    if(SHARE_PREFIX_ROM) begin : g_overlay
        wire [35:0] bank_response;
`ifdef HQC_DECODE_OVERLAY_EARLY_READ
        logic [35:0] numerator;
        // RM bypasses this register; only RS is read one edge ahead.
        always_ff @(posedge clk) if(recover_owner) numerator<=bank_response;
        wire [8:0] recovery_address=recovery_early_address;
`else
        wire [35:0] numerator=bank_response;
`endif
        assign num_rest_q={numerator[34:20],12'd0,numerator[19:0]};
`ifdef HQC_DECODE_OVERLAY_REMAINDER
        assign rem_word=numerator[34:0];
`ifndef HQC_DECODE_OVERLAY_EARLY_READ
        wire [8:0] recovery_address=num_read_phase ? {2'b00,num_address} : {3'b010,rem_address};
`endif
`else
        wire [8:0] recovery_address={2'b00,num_address};
`endif
        for(genvar bank=0;bank<2;bank++) begin : g_bank
            // Low rows are NUM; high rows are the RM prefix, read on either port.
            wire [8:0] a_address=recover_owner ? recovery_address :
                {1'b1,shared_prefix_address[16*bank +:8]};
            wire [8:0] b_address={1'b1,shared_prefix_address[16*bank+8 +:8]};
            wire a_en=recover_owner || shared_prefix_enable;
            wire b_en=!recover_owner && shared_prefix_enable;
`ifdef HQC_DECODE_EXPLICIT_TDP
            localparam logic [9215:0] IMAGE=make_image(bank);
            wire [17:0] a_q,b_q;
            // One 1024x18 TDP primitive per bank; only the low 512 rows are populated.
            RAMB18E1 #(
                .RAM_MODE("TDP"),.READ_WIDTH_A(18),.READ_WIDTH_B(18),
                .DOA_REG(0),.DOB_REG(0),.WRITE_WIDTH_A(0),.WRITE_WIDTH_B(0),
                .INIT_00(data_init(IMAGE,0)),
                .INIT_01(data_init(IMAGE,1)),
                .INIT_02(data_init(IMAGE,2)),
                .INIT_03(data_init(IMAGE,3)),
                .INIT_04(data_init(IMAGE,4)),
                .INIT_05(data_init(IMAGE,5)),
                .INIT_06(data_init(IMAGE,6)),
                .INIT_07(data_init(IMAGE,7)),
                .INIT_08(data_init(IMAGE,8)),
                .INIT_09(data_init(IMAGE,9)),
                .INIT_0A(data_init(IMAGE,10)),
                .INIT_0B(data_init(IMAGE,11)),
                .INIT_0C(data_init(IMAGE,12)),
                .INIT_0D(data_init(IMAGE,13)),
                .INIT_0E(data_init(IMAGE,14)),
                .INIT_0F(data_init(IMAGE,15)),
                .INIT_10(data_init(IMAGE,16)),
                .INIT_11(data_init(IMAGE,17)),
                .INIT_12(data_init(IMAGE,18)),
                .INIT_13(data_init(IMAGE,19)),
                .INIT_14(data_init(IMAGE,20)),
                .INIT_15(data_init(IMAGE,21)),
                .INIT_16(data_init(IMAGE,22)),
                .INIT_17(data_init(IMAGE,23)),
                .INIT_18(data_init(IMAGE,24)),
                .INIT_19(data_init(IMAGE,25)),
                .INIT_1A(data_init(IMAGE,26)),
                .INIT_1B(data_init(IMAGE,27)),
                .INIT_1C(data_init(IMAGE,28)),
                .INIT_1D(data_init(IMAGE,29)),
                .INIT_1E(data_init(IMAGE,30)),
                .INIT_1F(data_init(IMAGE,31)),
                .INITP_00(parity_init(IMAGE,0)),
                .INITP_01(parity_init(IMAGE,1)),
                .INITP_02(parity_init(IMAGE,2)),
                .INITP_03(parity_init(IMAGE,3))
            ) u_tdp (
                .CLKARDCLK(clk),.CLKBWRCLK(clk),.ENARDEN(a_en),.ENBWREN(b_en),
                .ADDRARDADDR({1'b0,a_address,4'b0000}),.ADDRBWRADDR({1'b0,b_address,4'b0000}),
                .DOADO(a_q[15:0]),.DOBDO(b_q[15:0]),.DOPADOP(a_q[17:16]),.DOPBDOP(b_q[17:16]),
                .WEA(2'b0),.WEBWE(4'b0),.DIADI(16'b0),.DIBDI(16'b0),.DIPADIP(2'b0),.DIPBDIP(2'b0),
                .REGCEAREGCE(1'b1),.REGCEB(1'b1),.RSTRAMARSTRAM(1'b0),.RSTRAMB(1'b0),
                .RSTREGARSTREG(1'b0),.RSTREGB(1'b0)
            );
`else
            (* rom_style="block" *) logic [17:0] table_q[0:511];
            logic [17:0] a_q,b_q;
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
            always_ff @(posedge clk) if(a_en)
                a_q<=table_q[a_address];
            always_ff @(posedge clk) if(b_en)
                b_q<=table_q[b_address];
`endif
            assign bank_response[18*bank +:18]=a_q;
            assign shared_prefix_coefficient[32*bank +:32]={b_q[15:0],a_q[15:0]};
        end
`ifndef SYNTHESIS
        logic rm_check_q;
        logic [31:0] rm_tag_q;
        logic [46:0] num_expected_q;
`ifdef HQC_DECODE_OVERLAY_REMAINDER
        logic [34:0] rem_expected_q;
`endif
        always @(posedge clk) begin
            rm_check_q<=rst_n && !recover_owner && shared_prefix_enable;
            rm_tag_q<=shared_prefix_address;
            num_expected_q<=num_rom[num_address];
`ifdef HQC_DECODE_OVERLAY_REMAINDER
            rem_expected_q<=rem_rom[rem_address];
`endif
            if(rst_n) begin
                assert(!(recover_owner && shared_prefix_real)) else $fatal(1,"RM lost ROM ownership");
                if(num_issue) assert(recover_owner && num_word===num_expected_q)
                    else $fatal(1,"Shared NUM table changed the issue response");
`ifdef HQC_DECODE_OVERLAY_REMAINDER
                if(rem_issue) assert(recover_owner && rem_word===rem_expected_q)
                    else $fatal(1,"Shared REM table changed the issue response");
`endif
                if(rm_check_q) for(int i=0;i<4;i++)
                    if(!$isunknown(rm_tag_q[8*i +:8]))
                        assert(shared_prefix_coefficient[16*i +:16]===prefix_entry(int'(rm_tag_q[8*i +:8])))
                            else $fatal(1,"Shared RM table changed the lookup response");
            end
        end
`endif
    end else begin : g_private_num
        assign shared_prefix_coefficient=0;
`ifdef HQC_DECODE_OVERLAY_REMAINDER
        always_ff @(posedge clk) rem_word<=rem_rom[rem_address];
`endif
`endif
        always_ff @(posedge clk) num_rest_q<=num_rom[num_address];
`ifdef HQC_DECODE_SHARE_PREFIX_ROM
    end
`endif
    always_ff @(posedge clk) begin
        num_control_q<=num_control_rom[num_address];
`ifndef HQC_DECODE_OVERLAY_REMAINDER
        rem_word<=rem_rom[rem_address];
`endif
        quot_rest_q<=quot_rom[quot_address];
        quot_f_q<=quot_f_rom[quot_address[5:0]];
    end
endmodule
