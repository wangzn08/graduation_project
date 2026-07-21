// Packs accepted 64-bit semantic beats into 128-bit vector words.
module hqc_stream64_pack128 #(
    parameter int OBJECT_BYTES = 2209
) (
    input  logic         clk,
    input  logic         rst,
    input  logic         in_valid,
    output logic         in_ready,
    input  logic [63:0]  in_data,
    input  logic [7:0]   in_keep,
    input  logic         in_last,
    output logic         out_valid,
    input  logic         out_ready,
    output logic [127:0] out_data,
    output logic [15:0]  out_keep,
    output logic         out_last,
    output logic         object_loaded,
    output logic         object_abort
);
    logic        have_low;
    logic [63:0] low_data;
    logic [7:0]  low_keep;
    integer      byte_count;

    function automatic int keep_count(input logic [7:0] keep);
        int i;
        begin
            keep_count = 0;
            for (i = 0; i < 8; i++) keep_count = keep_count + keep[i];
        end
    endfunction

    assign in_ready = !out_valid && !object_abort;

    always_ff @(posedge clk) begin
        if (rst) begin
            have_low      <= 1'b0;
            low_data      <= '0;
            low_keep      <= '0;
            byte_count    <= 0;
            out_valid     <= 1'b0;
            out_data      <= '0;
            out_keep      <= '0;
            out_last      <= 1'b0;
            object_loaded <= 1'b0;
            object_abort  <= 1'b0;
        end else begin
            if (out_valid && out_ready) out_valid <= 1'b0;
            if (in_valid && in_ready) begin
                if (!have_low) begin
                    if (in_last) begin
                        if ((byte_count + keep_count(in_keep)) == OBJECT_BYTES) begin
                            out_valid     <= 1'b1;
                            out_data      <= {64'b0, in_data};
                            out_keep      <= {8'b0, in_keep};
                            out_last      <= 1'b1;
                            object_loaded <= 1'b1;
                        end else begin
                            object_abort <= 1'b1;
                        end
                        byte_count <= 0;
                    end else if ((byte_count + keep_count(in_keep)) >= OBJECT_BYTES) begin
                        // The expected length was reached without a terminating beat.
                        object_abort <= 1'b1;
                    end else begin
                        low_data   <= in_data;
                        low_keep   <= in_keep;
                        have_low   <= 1'b1;
                        byte_count <= byte_count + keep_count(in_keep);
                    end
                end else begin
                    have_low <= 1'b0;
                    if (in_last && ((byte_count + keep_count(in_keep)) == OBJECT_BYTES)) begin
                        out_valid     <= 1'b1;
                        out_data      <= {in_data, low_data};
                        out_keep      <= {in_keep, low_keep};
                        out_last      <= 1'b1;
                        object_loaded <= 1'b1;
                        byte_count    <= 0;
                    end else if (in_last || ((byte_count + keep_count(in_keep)) >= OBJECT_BYTES)) begin
                        object_abort <= 1'b1;
                        byte_count   <= 0;
                    end else begin
                        out_valid  <= 1'b1;
                        out_data   <= {in_data, low_data};
                        out_keep   <= {in_keep, low_keep};
                        out_last   <= 1'b0;
                        byte_count <= byte_count + keep_count(in_keep);
                    end
                end
            end
        end
    end
endmodule
