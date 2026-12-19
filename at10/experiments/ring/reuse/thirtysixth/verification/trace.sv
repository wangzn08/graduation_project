// 第三十六轮。只读观察整机中的唯一环乘实例，记录输入等待与发射时长。
// 完成事件在输出更新后的下降沿计数，首个输入可在启动后的第一个上升沿交付。
`define TOP tb_tri_kem.dut
`define MUL tb_tri_kem.dut.pke.path.mul
module trace_ring;
    integer active=0, cycles, issue_count, input_count, end_input, first, outputs;
    integer resident;
    integer tier, req, func, repeat_support, weight, positions;
    always @(posedge `TOP.clk) begin
        if(!`TOP.rst_n) active=0;
        else if(`MUL.accept) begin
            if(active) $fatal(1,"overlap");
            active=1;
            cycles=0; issue_count=0; input_count=0; end_input=0; first=0; outputs=0; positions=0;
            tier=1+2*`MUL.mode; req=`TOP.operation; func=`TOP.p_op;
            resident=`MUL.resident;
            repeat_support=`MUL.keep; weight=`MUL.weight;
        end else if(active) begin
            cycles++;
            if(resident && `MUL.store) $fatal(1,"resident vector overwritten");
            if(`MUL.word_fire) begin input_count++; end_input=cycles; end
            if(`MUL.position_fire) positions++;
            if(`MUL.running) issue_count++;
        end
    end
    always @(negedge `TOP.clk) if(active) begin
        if(`MUL.out_valid) begin
            if(!outputs) first=cycles;
            if(outputs!==`MUL.out_addr) $fatal(1,"nonsequential output");
            outputs++;
        end
        if(`MUL.done) begin
            if(!`MUL.out_valid || input_count!=(resident?0:outputs) || positions!=(repeat_support?0:weight))
                $fatal(1,"product coverage");
            $display("PRODUCT %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d",tier,req,func,
                     repeat_support,weight,input_count,end_input,issue_count,first,cycles,resident);
            active=0;
        end
    end
endmodule
`undef TOP
`undef MUL
