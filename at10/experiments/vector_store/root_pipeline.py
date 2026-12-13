"""Move RS root decisions into the cycle after the scheduled pair product."""


def prepare(trial):
    path = trial/'rtl/decaps/decoding/rs/hqc_wb_recover_root_grid.v'
    code = path.read_text(encoding='utf8')
    count = 'roots_q <= (roots_q + sv2v_cast_6(root0 == 0)) + sv2v_cast_6(root1 == 0);'
    mask = "root_mask_q[2 * (sv2v_cast_32_signed(pair_q) - 15)+:2] <= {root1 == 32'sd0, root0 == 32'sd0};"
    singular = 'singular_q <= (singular_q || ((root0 == 0) && (accum[1] == 0))) || ((root1 == 0) && (accum[3] == 0));'
    for line in (count, mask, singular):
        assert code.count(line) == 1
        code = code.replace(line, '')
    marker = 'always @(posedge clk)\n\t\tif (!rst_n) begin\n\t\t\tstate_q'
    assert code.count(marker) == 1
    code = code.replace(marker, '''reg root_pending;
    reg [7:0] root_even_q, root_odd_q;
    reg [4:0] root_pair_q;
    reg [1:0] derivative_zero_q;
    wire [1:0] root_zero = {root_odd_q == 0, root_even_q == 0};
    always @(posedge clk) begin
        root_pending <= rst_n && state_q == 3'd3;
        if (state_q == 3'd3) begin
            root_even_q <= root0;
            root_odd_q <= root1;
            root_pair_q <= pair_q;
            derivative_zero_q <= {accum[3] == 0, accum[1] == 0};
        end
    end
    '''+marker)
    point = 'if (inverse_left_q != 0) begin'
    assert code.count(point) == 1
    code = code.replace(point, '''if (root_pending) begin
                roots_q <= roots_q + sv2v_cast_6(root_zero[0]) + sv2v_cast_6(root_zero[1]);
                if (root_pair_q >= 15) begin
                    root_mask_q[2*(root_pair_q-15)+:2] <= root_zero;
                    singular_q <= singular_q || (|(root_zero & derivative_zero_q));
                end
            end
            '''+point)
    path.write_text('// 迭代：AT10 根搜索先寄存两路域乘合成值，下一拍判零、计数并登记奇异标志。\n'+code, encoding='utf8')
