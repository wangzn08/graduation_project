module mul_at_probe;
    tb_hqc51_decaps tb();
    int edge_count, begin_edge, weight;
    always @(posedge tb.clk) begin
        edge_count++;
        if (tb.dut.u_fast_core.u_seq.u_mul.start) begin
            begin_edge = edge_count;
            weight = tb.dut.u_fast_core.u_seq.u_mul.weight;
        end
        if (tb.dut.u_fast_core.u_seq.u_mul.done)
            $display("MUL_AT weight=%0d cycles=%0d", weight, edge_count-begin_edge);
    end
endmodule
