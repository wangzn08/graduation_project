// 第三十五轮 LUT 版：逐地址比较原版组合表、位片 LUT 和采样寄存后的值。
module tb_tables;
    reg clk=0;
    reg [7:0] address;
    wire [7:0] inv_new, inv_old, coeff_new, coeff_old;
    hqc_rs_inverse inverse(address,inv_new);
    hqc_rs_inverse_golden inverse_orig(address,inv_old);
    hqc_tri_generator generator(address[7:6],address[5:0],coeff_new);
    hqc_tri_generator_golden generator_orig(address[7:6],address[5:0],coeff_old);
    hqc_tri_support lut(.clk(clk),.rst_n(1'b0),.start(1'b0),.encryption(1'b0),
        .mode(2'b0),.avail(1'b0),.word(64'b0),.pos_addr(8'b0),.vec_addr(10'b0));
    hqc_tri_support_golden original(.clk(clk),.rst_n(1'b0),.start(1'b0),.encryption(1'b0),
        .mode(2'b0),.avail(1'b0),.word(64'b0),.pos_addr(8'b0),.vec_addr(10'b0));
    function automatic [7:0] gf_mul(input [7:0] a,b);
        integer bit_no;
        begin
            gf_mul=0;
            for(bit_no=0;bit_no<8;bit_no=bit_no+1) begin
                if(b[bit_no]) gf_mul=gf_mul^a;
                a=(a<<1)^(a[7] ? 8'h1b : 8'd0);
            end
        end
    endfunction
    integer i, modulus;
    reg [15:0] math_b, math_c;
    initial begin
        for(i=0;i<256;i=i+1) begin
            address=i;
            if(i<128) begin
                // 同时穷举两个索引。模式 3 沿用原始 burst 的模式 2 表。
                lut.family=address[6:5];
                original.family=address[6:5];
                lut.reservoir={64'd0,address[4:0],address[4:0],14'd0};
                original.reservoir=lut.reservoir;
                modulus=i<32 ? 17669 : i<64 ? 35851 : 57637;
                math_b=((i%32)<<14)%modulus;
                math_c=((i%32)<<19)%modulus;
            end
            #1;
            if(^( {inv_new,coeff_new} )===1'bx || inv_new!==inv_old || coeff_new!==coeff_old)
                $fatal(1,"RS table mismatch at %0d",i);
            if(i==0 ? inv_new!==0 : gf_mul(address,inv_new)!==1) $fatal(1,"GF inverse");
            if(i<128) begin
                if(lut.residue_b!==math_b || lut.residue_c!==math_c ||
                   lut.residue_b!==original.table_b[i] || lut.residue_c!==original.table_c[i])
                    $fatal(1,"residue mismatch at %0d",i);
                clk=1;
                #1;
                if({lut.b0,lut.c0}!=={math_b,math_c} || {lut.b0,lut.c0}!=={original.b0,original.c0})
                    $fatal(1,"residue register at %0d",i);
                clk=0;
            end
        end
        $display("TABLE PASS b=128 c=128 coeff=256 inv=256");
        $finish;
    end
endmodule
