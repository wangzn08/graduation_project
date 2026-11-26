// Experimental complete input/solve frontend, not a complete RS decoder.
// Anchor and basis phases share exactly four products and one inverse.
module hqc_wb_front_aligned #(
    parameter MATRIX_FILE="",parameter METADATA_FILE="",parameter bit EXTERNAL_ARITH=0
) (
    input logic clk,rst_n,start,
    input logic [7:0] in_symbol,
    input logic in_valid,
    output wire in_ready,busy,
    output logic done,
    input logic coefficient_read,
    input logic [4:0] coefficient_address,
    output wire coefficient_ready,coefficient_valid,
    output wire [31:0] coefficient_data,
    output wire winner_row,
    input logic anchor_read,
    input logic [4:0] anchor_base,
    output wire anchor_ready,anchor_valid,
    output wire [31:0] anchor_data,
    output wire [4:0] queued_symbols,
    output wire [31:0] shared_mul_a,shared_mul_b,
    input wire [31:0] shared_mul_product,
    output wire [7:0] shared_inverse_a,
    input wire [7:0] shared_inverse_value
`ifdef HQC_DECODE_ROOT_GRID
    ,output logic [127:0] root_grid_h, root_grid_received
`endif
);
    typedef enum logic [1:0] {IDLE,ANCHORS,BASIS,FINISHED} state_t;
    state_t state;
    (* rom_style="distributed" *) logic [31:0] metadata [0:45];
    logic [31:0] metadata_q;
    logic [5:0] metadata_tag_q;
    initial $readmemh(METADATA_FILE,metadata);
    (* ram_style="distributed" *) logic [7:0] queue [0:15];
    logic [3:0] read_pointer_q,write_pointer_q;
    logic [4:0] count_q;
    logic [5:0] accepted_q,consumed_q;
    logic [7:0] head_q;
    wire [7:0] head=head_q;
    wire [5:0] metadata_address=consumed_q<46 ? consumed_q : 6'd0;
    wire initialize=start && (state==IDLE || state==FINISHED);
    wire push=in_valid && in_ready;
    wire anchor_in_ready,anchor_busy,anchor_done;
    wire basis_ready,basis_busy,basis_done;
    wire [5:0] basis_index;
    wire anchor_input=state==ANCHORS && count_q!=0;
    wire basis_input=state==BASIS && count_q!=0 && consumed_q<46;
    wire basis_accept=basis_input && basis_ready;
    wire pop=(anchor_input && anchor_in_ready) || basis_accept;
    wire [31:0] anchor_a,anchor_b,basis_a,basis_b,product;
    wire [7:0] inverse_a,inverse_value;
`ifdef HQC_DECODE_RS_OPERAND_SHARE
    logic anchor_owner_q,basis_owner_q;
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin anchor_owner_q<=0; basis_owner_q<=0; end
        else if(initialize) begin anchor_owner_q<=1; basis_owner_q<=0; end
        else if(anchor_owner_q && anchor_done) begin anchor_owner_q<=0; basis_owner_q<=1; end
        else if(basis_owner_q && basis_done && basis_index==30) basis_owner_q<=0;
    end
    wire [31:0] operand_a=(anchor_a & {32{anchor_owner_q}}) | (basis_a & {32{basis_owner_q}});
    wire [31:0] operand_b=(anchor_b & {32{anchor_owner_q}}) | (basis_b & {32{basis_owner_q}});
`else
    wire [31:0] operand_a=state==ANCHORS ? anchor_a : (state==BASIS ? basis_a:32'd0);
    wire [31:0] operand_b=state==ANCHORS ? anchor_b : (state==BASIS ? basis_b:32'd0);
`endif
    wire h_read_ready,h_read_valid;
    wire [31:0] h_read_data;
    wire public_anchor_read=state==FINISHED && anchor_read && !start;
    wire [4:0] h_base=state==FINISHED ? anchor_base : 5'(consumed_q-16);
    assign in_ready=(state==ANCHORS || state==BASIS) && accepted_q<46 && count_q<16 && !start;
    assign busy=state==ANCHORS || state==BASIS;
    assign queued_symbols=count_q;
    assign coefficient_ready=state==FINISHED && !start;
    assign anchor_ready=state==FINISHED && h_read_ready && !start;
    assign anchor_valid=state==FINISHED && h_read_valid;
    assign anchor_data=h_read_data;
`ifdef HQC_DECODE_ROOT_GRID
    logic [3:0] root_slot_q;
    logic root_pending_q;
    always_ff @(posedge clk) begin
        if (!rst_n) root_pending_q<=0;
        else begin
            root_pending_q<=basis_accept && consumed_q>=30;
            if (basis_accept && consumed_q>=30) begin
                root_slot_q<=4'(consumed_q-30);
                root_grid_received[8*4'(consumed_q-30)+:8]<=head;
            end
            if (root_pending_q) root_grid_h[8*root_slot_q+:8]<=h_read_data[7:0];
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if (rst_n && root_pending_q)
        assert(h_read_valid) else $fatal(1,"root-grid anchor response missing");
`endif
`endif
    assign shared_mul_a=operand_a; assign shared_mul_b=operand_b;
    assign shared_inverse_a=inverse_a;
    if(EXTERNAL_ARITH) begin : g_external
        assign product=shared_mul_product;
        assign inverse_value=shared_inverse_value;
    end else begin : g_local
        for(genvar lane=0;lane<4;lane++) begin : g_product
            gf256_mul u_mul(.a(operand_a[8*lane +:8]),.b(operand_b[8*lane +:8]),.p(product[8*lane +:8]));
        end
        gf256_inv u_inverse(.a(inverse_a),.inv(inverse_value));
    end
    hqc_wb_anchor_aligned #(.MATRIX_FILE(MATRIX_FILE),.METADATA_FILE(METADATA_FILE)) u_anchor(
        .clk,.rst_n,.start(initialize),.in_symbol(head),.in_valid(anchor_input),.inverse_weight(metadata_q[7:0]),
        .in_ready(anchor_in_ready),.busy(anchor_busy),.done(anchor_done),
        .mul_a(anchor_a),.mul_b(anchor_b),.mul_product(product),
        .read_valid(basis_accept || public_anchor_read),.read_base(h_base),
        .read_ready(h_read_ready),.read_done(h_read_valid),.read_data(h_read_data));
`ifdef HQC_RANK_BUDGET
    hqc_wb_basis_scheduled #(.EXTERNAL_ARITH(1),.SYNC_ANCHOR(1)) u_basis(
`else
    hqc_wb_basis_retire #(.EXTERNAL_ARITH(1),.SYNC_ANCHOR(1)) u_basis(
`endif
        .clk,.rst_n,.init(initialize),.step_valid(basis_input),.step_ready(basis_ready),
        .symbol_in(head),.anchor_value(h_read_data[7:0]),
        .inverse_weight(metadata_q[7:0]),.inverse_anchor(metadata_q[15:8]),
        .point(metadata_q[23:16]),.next_point(metadata_q[31:24]),
        .busy(basis_busy),.step_done(basis_done),.step_index(basis_index),.winner_row,
        .peek_valid(coefficient_read && coefficient_ready),.peek_addr(coefficient_address),
        .peek_done(coefficient_valid),.peek_data(coefficient_data),
        .shared_mul_a(basis_a),.shared_mul_b(basis_b),.shared_mul_product(product),
        .shared_inverse_a(inverse_a),.shared_inverse_value(inverse_value));
`ifdef HQC_DECODE_GF_FULL_CYCLE
    wire [5:0] metadata_prefetch=initialize ? 6'd0 :
                                 (pop ? (consumed_q<45 ? consumed_q+1'b1 : 6'd0) : metadata_address);
    always_ff @(posedge clk) begin
        metadata_q<=metadata[metadata_prefetch];
        metadata_tag_q<=metadata_prefetch;
    end
`else
    always_ff @(negedge clk) begin
        metadata_q<=metadata[metadata_address];
        metadata_tag_q<=metadata_address;
    end
`endif
    wire [3:0] next_read_pointer=read_pointer_q+(pop ? 4'd1:4'd0);
    always_ff @(posedge clk) begin
        if(push) queue[write_pointer_q]<=in_symbol;
        if(initialize) head_q<=0;
        else if(push && write_pointer_q==next_read_pointer) head_q<=in_symbol;
        else head_q<=queue[next_read_pointer];
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state<=IDLE; done<=0; read_pointer_q<=0; write_pointer_q<=0;
            count_q<=0; accepted_q<=0; consumed_q<=0;
        end else begin
            done<=0;
            if(initialize) begin
                state<=ANCHORS; read_pointer_q<=0; write_pointer_q<=0;
                count_q<=0; accepted_q<=0; consumed_q<=0;
            end else begin
                case({push,pop})
                    2'b10: count_q<=count_q+1'b1;
                    2'b01: count_q<=count_q-1'b1;
                    default: ;
                endcase
                if(push) begin write_pointer_q<=write_pointer_q+1'b1; accepted_q<=accepted_q+1'b1; end
                if(pop) begin read_pointer_q<=read_pointer_q+1'b1; consumed_q<=consumed_q+1'b1; end
                if(state==ANCHORS && anchor_done) state<=BASIS;
                if(state==BASIS && basis_done && basis_index==30) begin state<=FINISHED; done<=1; end
            end
        end
    end
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n) begin
`ifdef HQC_DECODE_RS_OPERAND_SHARE
        assert({anchor_owner_q,basis_owner_q}=={state==ANCHORS,state==BASIS})
            else $fatal(1,"GF front owner changed operands");
`endif
        if(basis_accept) assert(h_read_ready) else $fatal(1,"anchor read not ready");
        assert(count_q<=16) else $fatal(1,"WB queue overflow");
        if(pop) assert(count_q!=0) else $fatal(1,"WB queue underflow");
    end
`endif
`ifndef SYNTHESIS
    always @(posedge clk) if(rst_n && pop)
        begin
        assert(head_q===queue[read_pointer_q]) else $fatal(1,"FIFO next-head prefetch mismatch");
        assert(metadata_tag_q==metadata_address) else $fatal(1,"Metadata prefetch not ready on consumption");
        end
`endif
endmodule
