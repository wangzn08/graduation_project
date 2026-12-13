// 作用：用 C 向量检查封装时三个支撑集的全部索引、e 和 r1 的稠密读出。
// 迭代：AT10 对共享扫描器逐项核对小端位置、逆序提交和末字边界。
module tb_dense_oracle;
    tb_hqc51_encaps run();
    `define CORE run.dut.u_fast_core.u_seq
    reg [7:0] r2[0:151], e[0:151], r1[0:151];
    reg [127:0] dense_e[0:138], dense_r1[0:138];
    integer indices[0:2], rows[0:2];
    integer i, support_id, slot, pos_e, pos_r1, word_addr;
    reg [15:0] expected;
    always @(posedge run.clk) begin
        if (run.start) begin
            $readmemh({run.base,"_r2.mem"},r2);
            $readmemh({run.base,"_e.mem"},e);
            $readmemh({run.base,"_r1.mem"},r1);
            for (i=0;i<3;i++) begin indices[i]=0; rows[i]=0; end
            for (i=0;i<139;i++) begin dense_e[i]=0; dense_r1[i]=0; end
            for (i=0;i<76;i++) begin
                pos_e={e[2*i+1],e[2*i]};
                pos_r1={r1[2*i+1],r1[2*i]};
                dense_e[pos_e/128][pos_e%128]=1;
                dense_r1[pos_r1/128][pos_r1%128]=1;
            end
        end
        support_id=`CORE.support_id_q;
        if (run.rst_n && `CORE.final_idx_valid) begin
            slot=`CORE.final_idx_addr;
            case (support_id)
                0: expected={r2[2*slot+1],r2[2*slot]};
                1: expected={e[2*slot+1],e[2*slot]};
                2: expected={r1[2*slot+1],r1[2*slot]};
                default: $fatal(1,"invalid support %0d",support_id);
            endcase
            if (slot!=75-indices[support_id] || `CORE.final_idx_data !== expected)
                $fatal(1,"index mismatch support=%0d slot=%0d",support_id,slot);
            indices[support_id]++;
        end
        if (run.rst_n && `CORE.dense_active && `CORE.dense_support_valid) begin
            word_addr=`CORE.dense_addr_q;
            if (word_addr!=rows[support_id] ||
                `CORE.dense_support_data !== (support_id==1 ? dense_e[word_addr] : dense_r1[word_addr]))
                $fatal(1,"dense mismatch support=%0d row=%0d",support_id,word_addr);
            rows[support_id]++;
        end
        if (run.done) begin
            if (indices[0]!=76 || indices[1]!=76 || indices[2]!=76 || rows[1]!=138 || rows[2]!=139)
                $fatal(1,"incomplete support comparison");
            $display("DENSE ORACLE PASS indices=228 e_rows=138 r1_rows=139");
        end
    end
    `undef CORE
endmodule
