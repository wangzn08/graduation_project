"""Build isolated copies of the release multiplier and KEM with write-time window storage."""
from pathlib import Path
from prepare import ROOT, BUILD

HERE = Path(__file__).resolve().parent


def replace_once(text, key, replacement):
    if text.count(key) != 1:
        raise ValueError(f"Unexpected source anchor: {key}")
    return text.replace(key, replacement)


def legacy_controller(text):
    return replace_once(text,"hqc_mul_fir #(\n\t\t.TAPS(2), .NATIVE_LOAD(1), .ONE_STORE(1), .SERIAL_RESULT(1),",
                        "hqc_sparse_mul_b128_l8 #(")


def generate(variant="write_window_mul"):
    hybrid = variant in {"write_window_hybrid","write_window_guarded"}
    guarded = variant=="write_window_guarded"
    BUILD.mkdir(exist_ok=True, parents=True)
    core = ROOT / "rtl/shared/multiplier/hqc_sparse_mul_b128_l8.v"
    text = core.read_text(encoding="utf-8")
    key = "\n\tweight,"
    text = replace_once(text,key,key+"\n\twindow_we, window_wa, window_wslot, window_rslot, window_wdata,")
    key = "input wire [6:0] weight;"
    text = replace_once(text,key,key+"""
    input wire window_we;
    input wire [7:0] window_wa;
    input wire [1:0] window_wslot, window_rslot;
    input wire [127:0] window_wdata;
    wire [127:0] prepared_data [0:7];
""")
    key = "assign response_phase[b] = phase_q[READ_AHEAD - 1];"
    text = replace_once(text,key,key+"""
                wire [7:0] high_addr = meta_q[0][B+34+:8];
                wire [7:0] base_addr = high_addr - 1'b1;
                hqc_window_slot_bank #(.BANK(PREV)) u_prepared(
                    .clk(clk), .rst_n(rst_n), .we(window_we), .wa(window_wa),
                    .ws(window_wslot), .rs(window_rslot), .wd(window_wdata),
                    .row(base_addr[7:3]), .offset(phase_q[0]), .value(prepared_data[b]));
""")
    key = "contribution_data[bank] = funnel_shift(low_word, high_word, response_phase[bank]);"
    text = replace_once(text,key,"""// At logical word 138 the first word and five-bit ring tail meet.
                        if(bank==0 && response_token[bank][B+25+:9]==138)
                            """+key+"""
                        else contribution_data[bank] = prepared_data[bank];""")
    if hybrid:
        text = replace_once(text,"if(bank==0 && response_token[bank][B+25+:9]==138)","if(bank==0)")
        text = replace_once(text,"hqc_window_slot_bank #(.BANK(PREV))", "if(b!=0) hqc_window_slot_bank #(.BANK(PREV))")
    if guarded:
        key = "window_rslot, window_wdata,"
        text = replace_once(text,key,key+" window_ct_ready, window_key_ready,")
        key = "input wire [127:0] window_wdata;"
        text = replace_once(text,key,key+"""
    output wire window_ct_ready, window_key_ready;
    reg [2:0] window_cooldown;
    reg [1:0] last_window_slot;
    reg last_window_end;
    always @(posedge clk) begin
        if(!rst_n) window_cooldown <= 0;
        else if(window_we) begin
            window_cooldown <= 7;
            last_window_slot <= window_wslot;
            last_window_end <= window_wa==138;
        end else if(window_cooldown!=0) window_cooldown <= window_cooldown-1'b1;
    end
    assign window_ct_ready = window_cooldown==0 || (!last_window_end && last_window_slot==1);
    assign window_key_ready = window_cooldown==0 || (!last_window_end && last_window_slot==2);
""")
    candidate = BUILD/(variant+".v")
    candidate.write_text(text,encoding="utf-8")

    seq = ROOT/"rtl/kem/hqc_kem_seq_fast.v"
    text = legacy_controller(seq.read_text(encoding="utf-8"))
    if guarded:
        for port in ("ct","key"):
            key = "assign "+port+"_ready = "
            allow = "(window_ct_ready || ct_count_q>276)" if port=="ct" else "window_key_ready"
            text = replace_once(text,key,"wire window_"+port+"_ready;\n    "+key+allow+" && ")
        key = ".start(mul_start_q),"
        text = replace_once(text,key,".window_ct_ready(window_ct_ready), .window_key_ready(window_key_ready),\n        "+key)
    key = ".start(mul_start_q),"
    text = replace_once(text,key,key+"""
        .window_we(mem_seq_we && ((mem_seq_slot==0)||(mem_seq_slot==2)||(mem_seq_slot==4))
                   && ((mem_owner==1)||(mem_owner==2)||(mem_owner==4)||(mem_owner==7))),
        .window_wa(mem_seq_addr), .window_wslot(mem_seq_slot[2:1]),
        .window_wdata(mem_seq_wdata), .window_rslot(window_slot_q),""")
    key = "reg mem_mul_prepare;"
    text = replace_once(text,key,key+"""
    reg [1:0] window_slot_q;
    always @(posedge clk) begin
        if(!rst_n) window_slot_q <= 0;
        else if(mem_mul_prepare && ((mem_owner==1)||(mem_owner==2)||(mem_owner==4)))
            window_slot_q <= mem_mul_slot[2:1];
    end""")
    test_seq = BUILD/(variant+"_seq.v")
    test_seq.write_text(text,encoding="utf-8")
    return candidate,test_seq


if __name__ == "__main__":
    generate()
    generate("write_window_hybrid")
    generate("write_window_guarded")
