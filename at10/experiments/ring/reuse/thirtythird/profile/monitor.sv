// 作用：第三十三轮独立 VCS 观测顶层，逐个上升沿记录控制信号，不驱动 DUT。
// 中断复位结束后开始。记录值为寄存器更新前的状态，不含密钥或数据总线。
module hqc_profile;
    integer f;
    reg interrupted=0, armed=0;
    wire [3:0] state=tb_tri_kem.dut.state;
    wire [1:0] level=state==0 ? tb_tri_kem.mode : tb_tri_kem.dut.level;
    wire [1:0] operation=state==0 ? tb_tri_kem.op : tb_tri_kem.dut.operation;
    wire [3:0] job=state>=2 && state<=5 ? {1'b0,tb_tri_kem.dut.job} : 4'd8;
    wire [3:0] pke=state>=6 && state<=8 ? {2'b0,tb_tri_kem.dut.p_op} : 4'd3;
    wire [39:0] record={
        tb_tri_kem.n[3:0],level,operation,state,job,pke,
        tb_tri_kem.dut.sampler.phase,
        2'b0,tb_tri_kem.dut.sponge.phase,
        1'b0,tb_tri_kem.dut.pke.path.mul.state,
        tb_tri_kem.dut.pke.path.mul.issue,
        tb_tri_kem.dut.sampler.save,
        tb_tri_kem.dut.sampler.take,
        tb_tri_kem.dut.check_q,
        tb_tri_kem.dut.load,
        tb_tri_kem.dut.send,
        tb_tri_kem.dut.pke.path.mul.busy,
        tb_tri_kem.dut.p_second
    };
    initial begin
        f=$fopen("edges.hex","w");
        if(!f) $fatal(1,"cannot create trace");
    end
    always @(posedge tb_tri_kem.clk) begin
        if(!tb_tri_kem.rst_n) begin
            if(interrupted) armed=1;
        end else if(!armed) begin
            if(tb_tri_kem.start && tb_tri_kem.cmd_ready) interrupted=1;
        end else begin
            if(^record===1'bx) $fatal(1,"unknown control %h",record);
            if(state==0 && !(tb_tri_kem.start && tb_tri_kem.cmd_ready)) $fatal(1,"idle gap");
            $fdisplay(f,"%010h",record);
        end
    end
    final $fclose(f);
endmodule
