// 第三十四轮。只读观察 gamma 的解密命令、残差消费边沿及校正消息的交付。
// start 为第 0 拍。上升沿取输入，下降沿读取刚刚寄存的输出。
`define RECEIVE tb_tri_kem.dut.pke
module observe;
    integer active=0, ticks, index;
    always @(posedge `RECEIVE.clk) begin
        if (!`RECEIVE.rst_n) active=0;
        else if (`RECEIVE.dec) begin
            if (active) $fatal(1,"decode overlap");
            active=1;
            ticks=0;
            index=0;
            $display("BEGIN %0d", `RECEIVE.mode);
        end else if (active) begin
            ticks++;
            if (`RECEIVE.rm.take) begin
                if (`RECEIVE.address!==index) $fatal(1,"residual order");
                $display("IN %0d %0d %032h", ticks,index,`RECEIVE.rm.data);
                index++;
            end
        end
    end
    always @(negedge `RECEIVE.clk) if (active && `RECEIVE.msg_valid) begin
        $display("OUT %0d %0d %02h %0d",ticks,`RECEIVE.msg_addr,`RECEIVE.msg_byte,`RECEIVE.rs_last);
        if (`RECEIVE.rs_last) active=0;
    end
endmodule
`undef RECEIVE
