// 作用：直接型稀疏 FIR；各抽头独立读取环形输入并异或，按输出块计算最终系数。
// 迭代：二/四抽头单时钟原型；KEM 配置采用双 bank 同拍装载、单份结果存储和连续发布。
module hqc_sparse_mul_b128_l8 #(parameter N=17669,B=128,WORDS=139,LOGN=15,MAX_W=76,BANKS=8,
    READ_AHEAD=2, RESIDENT_PRODUCT=1, STREAM_RESULT_PORT=1, WINDOW_MODE=1, TAPS=2, SPLICE=0, NATIVE_LOAD=1, ONE_STORE=1, NINE_BANK=0, TRIPLE=0, SERIAL_RESULT=1)(
    input wire clk,rst_n,start, input wire [6:0] weight,
    output wire idx_re, output wire [3:0] idx_group, input wire [119:0] idx_rdata,
    input wire [7:0] idx_rvalid, output wire [7:0] src_re, output wire [47:0] src_row,
    input wire [1023:0] src_rdata, input wire [7:0] src_rvalid,
    output reg result_we, output reg [7:0] result_waddr, output reg [127:0] result_wdata,
    output wire result_preview_valid, output wire [7:0] result_preview_addr,
    input wire stream_result,product_re,product_we, input wire [7:0] product_raddr,product_waddr,
    input wire [127:0] product_wdata, output wire product_rvalid, output wire [127:0] product_rdata,
    output wire busy,done
);
    // synthesis translate_off
    initial begin
        if(N!=17669 || B!=128 || WORDS!=139 || LOGN!=15 || BANKS!=8 ||
           (TAPS!=2 && TAPS!=4) || ((NATIVE_LOAD || NINE_BANK) && TAPS!=2))
            $fatal(1,"unsupported FIR geometry");
    end
    // synthesis translate_on
    localparam W=1024/TAPS, F=$clog2(W), T=$clog2(TAPS);
    localparam BLOCKS=(N+W-1)/W, WORDS_PER_BLOCK=W/128;
    localparam IDLE=0, LOAD=1, DOT=2, DRAIN=3, FINISH=4;
    reg [2:0] state;
    // group_base 指向本拍首个稀疏项，block_num 选择环乘积的一段最终输出。
    reg [6:0] count, group_base;
    reg [7:0] block_num;
    reg [3:0] idx_fetch,idx_return;
    (* ram_style="distributed" *) reg [119:0] coefficients[0:9];
    assign idx_re=state==LOAD && {idx_fetch,3'b0}<count;
    assign idx_group=idx_fetch;
    assign done=state==FINISH;
    assign busy=state!=IDLE && state!=FINISH;
    // Broadcast consecutive W-bit samples into every read replica. Append the ring head at bit N.
    reg [4:0] fetch_row,return_row;
    reg [T-1:0] request_gap;
    reg [2:0] pending;
    reg loading;
    reg [7:0] write_word;
    reg [1023:0] upload,head;
    wire request=state==LOAD && (NATIVE_LOAD || request_gap==0) && fetch_row<18;
    wire nine_write,nine_ready;
    wire [191:0] nine_pair;
    wire [3:0] nine_column;
    wire [4:0] nine_row;
    generate if(NINE_BANK) begin : g_loader9
        if(TRIPLE) begin : g_three
            hqc_fir9_triple_loader loader(clk,rst_n,start && state==IDLE && weight!=0,src_re,src_row,
                src_rdata,src_rvalid,nine_write,nine_pair,nine_column,nine_row,nine_ready);
        end else begin : g_two
            assign nine_pair[191:128]=64'd0;
            hqc_fir9_loader loader(clk,rst_n,start && state==IDLE && weight!=0,src_re,src_row,
                src_rdata,src_rvalid,nine_write,nine_pair[127:0],nine_column,nine_row,nine_ready);
        end
    end else begin : g_legacy_load
    assign src_re=request ? (fetch_row==17 ? 8'h07 : 8'hff) : 8'd0;
    assign src_row={8{1'b0,fetch_row}};
    end endgenerate
    wire [1023:0] raw;
    genvar b,lane,bit_id,bitno,part;
    generate for(b=0;b<8;b=b+1) begin : g_src
        assign raw[b*128+:128]=src_rdata[(7-b)*128+:128];
    end endgenerate
    // synthesis translate_off
    always @(posedge clk) if(!NINE_BANK && rst_n && pending[2] &&
        (return_row==17 ? src_rvalid[2:0]!==3'b111 : src_rvalid!==8'hff))
        $fatal(1,"missing dense row %0d",return_row);
    // synthesis translate_on
    // 每个抽头读取 A[(block_num*W - exponent + j) mod N]，j 为块内位置。
    reg [W-1:0] dot;
    wire [W-1:0] tap_data[0:TAPS-1];
    localparam STAGES=NINE_BANK ? 5 : 4;
    reg [STAGES-1:0] token, first, last;
    reg [7:0] tag[0:STAGES-1];
    generate for(lane=0;lane<TAPS;lane=lane+1) begin : g_tap
        // A tap reads two adjacent W-bit samples in one clock, one from each parity bank.
        (* ram_style="distributed" *) reg [W-1:0] evens[0:(BLOCKS+2)/2], odds[0:(BLOCKS+2)/2];
        if(NATIVE_LOAD) begin : g_native_load
            // Two 512-bit banks accept the external 1024-bit row on the same edge.
            // At the ring seam only W-1 repeated head bits can reach a valid output.
            wire [1023:0] tail_row={{(1024-261-(W-1)){1'b0}},head[W-2:0],raw[260:0]};
            wire [1023:0] incoming=return_row==17 ? tail_row : raw;
            always @(posedge clk) if(pending[2]) begin
                evens[return_row]<=incoming[W-1:0];
                odds[return_row]<=incoming[2*W-1:W];
            end
        end else begin : g_serial_load
            always @(posedge clk) if(loading) begin
                if(write_word[0]) odds[write_word>>1]<=upload[W-1:0];
                else evens[write_word>>1]<=upload[W-1:0];
            end
        end
        wire [2:0] slot=group_base[2:0]+lane;
        wire [14:0] exponent=coefficients[group_base[6:3]][(7-slot)*15+:15];
        wire [15:0] difference=({8'd0,block_num}<<F)-exponent;
        reg [14:0] position;
        reg enabled0,enabled1,enabled2,enabled3;
        reg [W-1:0] even_q,odd_q;
        reg [F-1:0] shift1;
        reg odd1;
        reg [W+15-1:0] coarse;
        reg [3:0] fine;
        reg [W-1:0] aligned;
        wire [2*W-1:0] window;
        if(SPLICE) begin : g_splice
            wire [W-1:0] joined;
            for(bit_id=0;bit_id<W;bit_id=bit_id+1) begin : g_bit
                wire use_odd=odd1 ^ (bit_id<shift1);
                assign joined[bit_id]=use_odd ? odd_q[bit_id] : even_q[bit_id];
            end
            assign window={joined,joined};
        end else assign window=odd1 ? {even_q,odd_q} : {odd_q,even_q};
        always @(posedge clk) begin
            position<=difference[15] ? difference+16'd17669 : difference;
            enabled0<=group_base+lane<count;
            enabled1<=enabled0; enabled2<=enabled1; enabled3<=enabled2;
            odd1<=position[F];
            shift1<=position[F-1:0];
            even_q<=evens[(position>>(F+1))+position[F]];
            odd_q<=odds[position>>(F+1)];
            coarse<=window>>{shift1[F-1:4],4'b0};
            fine<=shift1[3:0];
            aligned<=coarse>>fine;
        end
        if(NINE_BANK) begin : g_nine
            wire [511:0] result;
            reg enabled4;
            hqc_fir9_tap #(.TRIPLE(TRIPLE)) cache(clk,nine_write,nine_pair,nine_column,nine_row,position,result);
            always @(posedge clk) enabled4<=enabled3;
            assign tap_data[lane]=enabled4 ? result : 512'd0;
        end else assign tap_data[lane]=enabled3 ? aligned : {W{1'b0}};
    end endgenerate
    wire [W-1:0] beat;
    generate for(bitno=0;bitno<W;bitno=bitno+1) begin : g_xor
        wire [TAPS-1:0] bits;
        for(lane=0;lane<TAPS;lane=lane+1) begin : g_lane
            assign bits[lane]=tap_data[lane][bitno];
        end
        assign beat[bitno]=^bits;
    end endgenerate
    // 第一个抽头组覆盖部分和；本块的最后一个抽头组直接提交 RAM。
    wire [W-1:0] accumulated=first[STAGES-1] ? beat : dot^beat;
    reg [7:0] available;
    reg [7:0] stream_word;
    reg streaming,published;
    reg [11:0] age,earliest;
    wire [127:0] replay[0:WORDS_PER_BLOCK-1];
    // A block finishes only once per coefficient group sweep. Serialize its four
    // words while computing the next block so the resident RAM needs one write port.
    wire group_end=group_base+TAPS>=count &&
                   (!SERIAL_RESULT || group_base+TAPS>=TAPS*WORDS_PER_BLOCK);
    wire [127:0] serial_data;
    generate if(SERIAL_RESULT) begin : g_result_fifo
        reg [W-1:0] holding;
        reg [7:0] write_addr;
        reg writing;
        (* ram_style="distributed" *) reg [127:0] mem[0:138];
        wire [127:0] digit=holding[(write_addr%WORDS_PER_BLOCK)*128+:128];
        wire zero_word=count==0 && streaming;
        wire compute_write=writing && write_addr<WORDS;
        wire [7:0] wa=product_we ? product_waddr : zero_word ? stream_word : write_addr;
        always @(posedge clk) begin
            if(product_we || zero_word || compute_write)
                mem[wa]<=product_we ? product_wdata : zero_word ? 128'd0 :
                         write_addr==138 ? {123'd0,digit[4:0]} : digit;
            if(!rst_n) writing<=0;
            else if(token[STAGES-1] && last[STAGES-1]) begin
                holding<=accumulated; write_addr<=tag[STAGES-1]*WORDS_PER_BLOCK; writing<=1;
            end else if(writing) begin
                write_addr<=write_addr+1'b1;
                if(write_addr%WORDS_PER_BLOCK==WORDS_PER_BLOCK-1 || write_addr==138) writing<=0;
            end
        end
        assign serial_data=mem[product_re ? product_raddr : stream_word];
        // synthesis translate_off
        always @(posedge clk) if(rst_n && token[STAGES-1] && last[STAGES-1] && writing &&
               write_addr%WORDS_PER_BLOCK!=WORDS_PER_BLOCK-1 && write_addr!=138)
            $fatal(1,"FIR output block overwritten");
        // synthesis translate_on
    end endgenerate
    generate for(part=0;part<WORDS_PER_BLOCK;part=part+1) begin : g_replay
        (* ram_style="distributed" *) reg [127:0] finished[0:BLOCKS-1];
        // 正式 KEM 在 done 后接管结果。重加密写回与普通读取共用这份 RAM。
        if(SERIAL_RESULT) assign replay[part]=serial_data;
        else if(ONE_STORE) begin : g_owned_result
            wire external_write=product_we && product_waddr%WORDS_PER_BLOCK==part;
            wire clear_word=streaming && count==0 && stream_word%WORDS_PER_BLOCK==part;
            wire compute_write=token[STAGES-1] && last[STAGES-1];
            wire [127:0] computed=accumulated[part*128+:128];
            wire is_tail=tag[STAGES-1]*WORDS_PER_BLOCK+part==WORDS-1;
            always @(posedge clk) if(external_write || clear_word || compute_write)
                finished[external_write ? product_waddr/WORDS_PER_BLOCK :
                         clear_word ? stream_word/WORDS_PER_BLOCK : tag[STAGES-1]]<=
                    external_write ? product_wdata : clear_word ? 128'd0 :
                    is_tail ? {123'd0,computed[4:0]} : computed;
            assign replay[part]=finished[(product_re ? product_raddr : stream_word)/WORDS_PER_BLOCK];
        end else begin : g_buffered_result
            always @(posedge clk) if(token[STAGES-1] && last[STAGES-1])
                finished[tag[STAGES-1]]<=accumulated[part*128+:128];
            assign replay[part]=finished[stream_word/WORDS_PER_BLOCK];
        end
    end endgenerate
    assign result_preview_valid=streaming;
    assign result_preview_addr=stream_word;
    wire [127:0] word_data=count==0 ? 128'd0 : replay[stream_word%WORDS_PER_BLOCK];
    // 从预告到流数据保持四级对齐，FO 比较按连续 139 个字消费。
    reg [3:0] out_valid;
    reg [7:0] address_pipe[0:3];
    reg [127:0] data_pipe[0:3];
    (* ram_style="distributed" *) reg [127:0] resident[0:138];
    reg external_valid;
    reg [127:0] external_data;
    assign product_rvalid=external_valid || (stream_result && out_valid[3]);
    assign product_rdata=stream_result && out_valid[3] ? data_pipe[3] : external_data;
    integer k;
    always @(posedge clk) begin
        if(product_re) external_data<=ONE_STORE ? replay[product_raddr%WORDS_PER_BLOCK] : resident[product_raddr];
        external_valid<=rst_n && product_re;
        if(!ONE_STORE && (product_we || out_valid[3]))
            resident[product_we ? product_waddr : address_pipe[3]]<=product_we ? product_wdata : data_pipe[3];
        result_we<=rst_n && out_valid[3];
        result_waddr<=address_pipe[3]; result_wdata<=data_pipe[3];
        out_valid<=rst_n ? {out_valid[2:0],streaming} : 0;
        address_pipe[0]<=stream_word;
        data_pipe[0]<=stream_word==138 ? {123'b0,word_data[4:0]} : word_data;
        for(k=1;k<4;k=k+1) begin address_pipe[k]<=address_pipe[k-1];data_pipe[k]<=data_pipe[k-1];end
        if(idx_re) begin idx_return<=idx_fetch;idx_fetch<=idx_fetch+1'b1;end
        if(&idx_rvalid) coefficients[idx_return]<=idx_rdata;
        pending<=rst_n ? {pending[1:0],request} : 0;
        if(request) begin fetch_row<=fetch_row+1'b1;request_gap<=TAPS-1;end
        else if(request_gap!=0) request_gap<=request_gap-1'b1;
        if(loading) write_word<=write_word+1'b1;
        if(pending[2]) begin
            if(return_row==0) head<=raw;
            upload<=return_row==17 ? {head[762:0],raw[260:0]} : raw;
            loading<=1; return_row<=return_row+1'b1;
        end else if(loading) begin
            upload<=upload>>W;
            if(write_word%TAPS==TAPS-1) loading<=0;
        end
        token<=rst_n ? {token[STAGES-2:0],state==DOT} : 0;
        first<={first[STAGES-2:0],group_base==0};
        last<={last[STAGES-2:0],group_end};
        tag[0]<=block_num;
        for(k=1;k<STAGES;k=k+1) tag[k]<=tag[k-1];
        if(token[STAGES-1]) begin
            dot<=accumulated;
            if(last[STAGES-1]) available<=tag[STAGES-1]+1'b1;
        end
        if(state!=IDLE && !published) age<=age+1'b1;
        if(!published && (state==DOT || state==DRAIN) &&
           (count==0 || (available>=BLOCKS-(3*TAPS/2) && age>=earliest))) begin
            streaming<=1;published<=1;
        end
        if(streaming) begin
            stream_word<=stream_word+1'b1;
            if(stream_word==138) streaming<=0;
        end
        // synthesis translate_off
        // In the KEM, start transfers ownership of the result to the multiplier until done.
        if(ONE_STORE && rst_n && busy && (product_re || product_we))
            $fatal(1,"resident access before FIR done");
        if(rst_n && streaming && count!=0 && stream_word/WORDS_PER_BLOCK>=available)
            $fatal(1,"FIR output underflow word %0d",stream_word);
        // synthesis translate_on
        if(!rst_n) begin state<=IDLE;loading<=0;streaming<=0;published<=0;end
        else case(state)
            IDLE: if(start) begin
                count<=weight;group_base<=0;block_num<=0;idx_fetch<=0;fetch_row<=0;
                request_gap<=0;return_row<=0;write_word<=0;available<=0;stream_word<=0;published<=0;age<=0;
                // The FO consumer needs its saved operand before the first continuous preview.
                // Preserve the qualified release calendar for weights 67 and 76.
                earliest<=17*weight+(SERIAL_RESULT ? 21 : 24);
                state<=weight==0 ? DRAIN : LOAD;
            end
            LOAD: if(NINE_BANK ? nine_ready : NATIVE_LOAD ? (pending[2] && return_row==17) : (loading && write_word==18*TAPS-1)) state<=DOT;
            DOT: if(group_end) begin
                group_base<=0;block_num<=block_num+1'b1;
                if(block_num==BLOCKS-1) state<=DRAIN;
            end else group_base<=group_base+TAPS;
            DRAIN: if(result_we && result_waddr==138) state<=FINISH;
            FINISH: state<=IDLE;
            default: state<=IDLE;
        endcase
    end
endmodule
