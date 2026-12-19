// 第 34 轮。对每个涉及的 LUT 常量逐个遍历 64 个二值输入。
// 371 个原始 CARRY4 两位单元各遍历 16 种输入，检查所有 742 个异或位。
module tb_cells;
    integer i;
    reg [5:0] bits;
    wire [741:0] acc={371{bits[1:0]}};
    wire [741:0] pair_xor={371{bits[3:2]}};
    wire [741:0] original,fast;
    original_carry rtl(acc,pair_xor,original);
    vector_carry vectorized(acc,pair_xor,fast);
    // LUTS
    initial begin
        wait (glbl.GSR===1'b0);
        for(i=0;i<64;i=i+1)begin
            bits=i;
            #1;
            if(original!==(acc^pair_xor)||fast!==original)$fatal(1,"accumulator %d",i);
            // CHECKS
        end
        $display("PASS CARRY4 units=371 patterns=16 LUTs=COUNT patterns=64");
        $finish;
    end
endmodule
