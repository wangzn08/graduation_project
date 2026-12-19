// 第三十七轮 wide。读窗扩至 1024 位，保持原 736 位步长、流水时刻和延拓边界。
// 第三十六轮。保留末端 102 位作为跨行余数，尾字屏蔽放在输出寄存器。
// 第三十六轮。resident 跳过稠密装载，沿用上次同档已延拓的向量。keep 独立控制位置表。
// 作用：单时钟 HQC-1/3/5 六库双读稀疏环乘。按原始顺序收发 128 位字。
// 第三十四轮。复用第 29 轮六桶调度和共享细移。一次配置一张位置表，第二乘可复用。
// 每行有效 736 位。三档末行分别取 741、523、229 位，拼接前三种尾字。
module hqc_six_product(
    input wire clk,rst_n,start,keep,resident,input wire [1:0] mode,input wire [7:0] weight,
    input wire put,input wire [15:0] position,output wire put_ready,
    input wire in_valid,input wire [127:0] in_word,output wire in_ready,
    output reg out_valid,output reg [8:0] out_addr,output reg [127:0] out_word,
    output reg busy,done
);
    localparam integer WIDTH=742;
    wire rst=!rst_n;
    wire accept=start && (!busy || done);
    reg [1:0] family;
    reg [15:0] length,last_origin;
    reg [8:0] number,tail;
    reg [7:0] left;
    reg [6:0] last_step,index;
    reg [15:0] origin;
    reg writing,primed,extending;
    reg [2:0] part;
    wire planned;
    assign put_ready=rst_n && busy && left!=0;
    wire position_fire=put && put_ready;
    assign in_ready=rst_n && writing && !extending;
    wire word_fire=in_valid && in_ready;
    wire store=word_fire || (rst_n && extending);
    wire launch=busy && planned && !writing && !primed && rst_n;
    // 只延拓从末字到最后读窗的部分。填充位不参与环乘。
    (* ram_style="distributed" *) reg [127:0] prefix[0:7];
    reg [36:0] seam;
    wire [127:0] head=prefix[part];
    wire [36:0] edge_bits=extending ? seam : in_word[36:0];
    wire [127:0] joined=family==0 ? {head[122:0],edge_bits[4:0]} :
                         family==1 ? {head[116:0],edge_bits[10:0]} : {head[90:0],edge_bits};
    wire [127:0] payload=(extending || number==tail) ? joined : in_word;
    wire [36:0] rest=family==0 ? {32'd0,head[127:123]} :
                     family==1 ? {26'd0,head[127:117]} : head[127:91];
    always @(posedge clk)begin
        if(word_fire && number<7)prefix[number[2:0]]<=in_word;
        if(rst)begin
            busy<=0; left<=0; writing<=0; primed<=0; extending<=0; number<=0; part<=0;
        end else if(accept)begin
            family<=mode;
            length<=mode==0 ? 17669 : mode==1 ? 35851 : 57637;
            last_origin<=mode==0 ? 16928 : mode==1 ? 35328 : 57408;
            tail<=mode==0 ? 138 : mode==1 ? 280 : 450;
            left<=keep ? 0 : weight;
            // 奇数最多五个单项，偶数至多四个。发射拍数和位置分布无关。
            last_step<=weight[7:1]+7'd1+weight[0];
            busy<=1; primed<=0; number<=0; writing<=!resident; extending<=0; part<=0;
        end else begin
            if(done)busy<=0;
            if(position_fire)left<=left-1'b1;
            if(launch)primed<=1;
            if(store)begin
                number<=number+1'b1;
                if(number==tail || extending)begin
                    part<=part+1'b1;
                    seam<=rest;
                    extending<=1;
                    if(part==(family==2 ? 6 : 5))begin writing<=0; extending<=0; end
                end
            end
        end
    end

    reg stream;
    reg [6:0] valid_pipe,last_pipe;
    wire running=launch || stream;
    wire boundary=index==last_step;
    wire issue=valid_pipe[6];
    wire [15:0] pos_a,pos_b;
    wire active_a,active_b;
    hqc_six_plan plan(.clk(clk),.rst(rst),.start(accept && !keep),.reverse_tie(family==1),
        .weight(weight),.pos(position),.pos_valid(position_fire),.index(index),
        .a(pos_a),.b(pos_b),.done(planned),.a_valid(active_a),.b_valid(active_b));
    always @(posedge clk)begin
        if(rst || accept)begin
            stream<=0; index<=0; origin<=0; valid_pipe<=0; last_pipe<=0;
        end else begin
            valid_pipe<={valid_pipe[5:0],running};
            last_pipe<={last_pipe[5:0],boundary};
            if(running)begin
                index<=boundary ? 0 : index+1'b1;
                stream<=!(boundary && origin==last_origin);
                if(boundary)origin<=origin+16'd736;
            end
        end
    end
    wire [19:0] addr_a,addr_b;
    wire [1023:0] data_a,data_b;
    hqc_six_fetch mem(.clk(clk),.rst(rst),.start(accept),.wr_valid(store),.wr_data(payload),
        .cache_addr_a(addr_a),.cache_addr_b(addr_b),.cache_data_a(data_a),.cache_data_b(data_b));
    wire [WIDTH-1:0] pair_xor;
    hqc_six_select joint(
        .clk(clk),.rst(rst),.valid(running),.length(length),.origin(origin),.pos_a(pos_a),.pos_b(pos_b),
        .active_a(active_a),.active_b(active_b),.addr_a(addr_a),.addr_b(addr_b),
        .data_a(data_a),.data_b(data_b),.aligned(pair_xor));
    reg [4:0] live;
    reg [3:0] final_pair;
    reg [WIDTH-1:0] acc;
    wire [WIDTH-1:0] sum;
    // 偶数级 S 固定为 0，进位输出直接等于 DI。奇数级 O 为 S 与其输入进位的异或。
    // 第 2 级再次用 DI 强制选通另一位旧累加值，隔离第 1 级的进位。
    generate for(genvar g=0;g<WIDTH;g=g+2)begin: combine
        wire [3:0] mix;
        CARRY4 xor_acc(
            .CI(1'b0),.CYINIT(1'b0),
            .S({pair_xor[g+1],1'b0,pair_xor[g],1'b0}),
            .DI({1'b0,acc[g+1],1'b0,acc[g]}),
            .O(mix),.CO());
        assign sum[g+:2]={mix[3],mix[1]};
    end endgenerate
    (* max_fanout=48 *) reg clear_acc;
    (* max_fanout=48 *) reg finish_row;
    // 每组共用一个写使能触发器，与 live[4] 一样从 live[3] 同拍采样。
    // 23 组各 32 位，尾组 6 位。同步清零仍高于写使能，保留原累加反馈时序。
    localparam integer ACC_GROUP=32;
    for(genvar group_id=0;group_id<(WIDTH+ACC_GROUP-1)/ACC_GROUP;group_id=group_id+1)begin: acc_group
        localparam integer LO=group_id*ACC_GROUP;
        localparam integer N=(WIDTH-LO<ACC_GROUP) ? WIDTH-LO : ACC_GROUP;
        (* DONT_TOUCH="TRUE", KEEP="TRUE", SHREG_EXTRACT="NO" *) reg load_acc;
        always @(posedge clk)begin
            if(rst || accept)load_acc<=0;
            else load_acc<=live[3];
            if(clear_acc)acc[LO+:N]<=0;
            else if(load_acc)acc[LO+:N]<=sum[LO+:N];
        end
        // synthesis translate_off
        always @(posedge clk)if(!rst && load_acc!==live[4])
            $fatal(1,"acc group %0d enable differs from live[4]",group_id);
        // synthesis translate_on
    end
    always @(posedge clk)begin
        clear_acc<=rst || accept || (live[3] && final_pair[3]);
        finish_row<=!rst && !accept && live[3] && final_pair[3];
        if(rst || accept)begin
            live<=0;final_pair<=0;
        end else begin
            live<={live[3:0],issue};
            final_pair<={final_pair[2:0],last_pipe[6]};
        end
    end

    // 以 32 位为单位跨行拼接。每行结余依次 96、64、32、0 位。
    reg [767:0] tile;
    reg [95:0] carry_word;
    reg [8:0] dest;
    reg [2:0] segment;
    reg [1:0] row_mod,align_mod;
    wire emit=segment!=7;
    wire end_row=segment==(align_mod==0 ? 4 : 5);
    // 仅 HQC-1 的第七字会到 segment=6，align_mod=3 且只保留 carry_word 中的 5 位。
    wire [127:0] chunk=tile[127:0];
    reg [127:0] combined;
    always @* begin
        case(align_mod)
            0:combined=chunk;
            1:combined={chunk[31:0],carry_word};
            2:combined={chunk[63:0],carry_word[95:32]};
            3:combined={chunk[95:0],carry_word[95:64]};
        endcase
    end
    wire [127:0] mask=family==0 ? 128'h1f : family==1 ? 128'h7ff : 128'h1fffffffff;
    wire write_result=!rst && !accept && !finish_row && emit;
    wire final_result=write_result && dest==tail;
    for(genvar lane=0;lane<128;lane=lane+1)begin: output_lane
        always @(posedge clk)begin
            if(final_result && !mask[lane])out_word[lane]<=0;
            else if(write_result)out_word[lane]<=combined[lane];
        end
    end
    always @(posedge clk)begin
        if(rst || accept)begin
            dest<=0; segment<=7; row_mod<=0; out_valid<=0; done<=0;
        end else begin
            out_valid<=emit;
            done<=emit && dest==tail;
            if(finish_row)begin
                tile<={26'b0,sum};
                // 高 102 位在本行内保持原值。装入新行的沿取得前一行的 96 位结余。
                carry_word<=tile[735:640];
                align_mod<=row_mod;
                row_mod<=row_mod+1'b1;
                segment<=0;
            end else if(emit)begin
                out_addr<=dest;
                dest<=dest+1'b1;
                tile[639:0]<=tile[767:128];
                carry_word<=chunk[127:32];
                if(dest==tail || (end_row && !(family==0 && dest==137)))segment<=7;
                else segment<=segment+1'b1;
            end
        end
    end
    // synthesis translate_off
    always @(posedge clk)if(!rst)begin
        if(emit && segment==6 && (family!=0 || dest!=tail || align_mod!=3))
            $fatal(1,"unexpected seventh word");
        if(accept && (mode==3 || weight<66 || weight>150))$fatal(1,"mode/weight");
        if(accept && keep && (!planned || family!=mode || last_step!=weight[7:1]+7'd1+weight[0]))
            $fatal(1,"stale plan");
        if(position_fire && position>=length)$fatal(1,"position");
        if(running && (writing || !planned || origin>last_origin || index>last_step))$fatal(1,"range");
        if(finish_row && (!live[4] || !clear_acc || emit))$fatal(1,"row alignment");
        if(out_valid && (^out_word===1'bx || out_addr>tail))$fatal(1,"output");
    end
    // synthesis translate_on
endmodule
