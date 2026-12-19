// 作用：按 RM 交付顺序计算缩放伴随式，输出纠正后的消息字节，地址从 K−1 到 0。
// 第三十四轮折叠候选：伴随式复用 BM 八路乘法，首组前递覆盖 UPDATE、APPLY、ZNEXT。
// 第三十四轮：移出倒数表的组合路径，直接从回写向量前递下一轮第 0 组。
// 第十四轮：三档共用 58 个常数乘反馈、八路分组域乘、定长 BM 和消息位求值。
// 输入无反压，start 后才允许首个符号。只有 last 交付后才允许下次启动。
module hqc_rs_forward(
    input wire clk,rst_n,start,input wire [1:0] mode,
    input wire give,input wire [7:0] symbol,
    output reg valid,output reg [4:0] address,output reg [7:0] octet,output reg last
);
    // 原 C 采用 0x11b 和本原元 3。
    function automatic [14:0] raw(input [7:0] a,b);
        integer i;
        begin
            raw=0;
            for(i=0;i<8;i=i+1)raw=raw^({15{b[i]}}&({7'd0,a}<<i));
        end
    endfunction
    function automatic [7:0] reduce(input [14:0] a);
        reg [14:0] v;
        integer i;
        begin
            v=a;
            for(i=14;i>=8;i=i-1)v=v^({15{v[i]}}&(15'h11b<<(i-8)));
            reduce=v[7:0];
        end
    endfunction
    function automatic [7:0] power(input integer exponent);
        integer i;
        begin
            power=1;
            for(i=0;i<exponent;i=i+1)power=reduce(raw(power,8'd3));
        end
    endfunction
    localparam IDLE=0, INPUTS=1, INIT=2, DOT=3, WAIT_LAST=4, RATIO=5,
               FACTOR=6, UPDATE=7, APPLY=8, ZNEXT=9, SEED=10, EVAL=11;
    reg [3:0] phase;
    reg [6:0] index,last_symbol;
    reg [5:0] parity,mu;
    reg [4:0] t,last_byte,point;
    reg [255:0] mask;
    // 同一缓冲保留最多 90 个输入符号，解码末尾从系统码段倒序读出。
    // 允许每拍给一个字节。上游八路 RM 的正常符号间隔至少 16 拍。
    (* ram_style="distributed" *) reg [7:0] symbols[0:127];
    reg [6:0] consumed;
    wire receiving=phase==INPUTS && give;
    always @(posedge clk) if(receiving) symbols[index]<=symbol;
    wire [6:0] read_addr=phase==EVAL ? {1'b0,parity}+point : consumed;
    wire [7:0] stored=symbols[read_addr];

    // F[j] <- F[j] * α^(-j-1) + symbol。每拍八项，4/4/8 拍完成一个符号。
    // 两次同地址发射至少隔 4 拍，首次写回只需 3 拍，因而无写后读冲突。
    (* ram_style="distributed" *) reg [63:0] bank[0:7];
    reg [2:0] part, part0, part1, part2;
    reg [2:0] fill, finish;
    reg [7:0] sym0, sym1, sym2;
    wire feeding=phase==INPUTS && consumed!=index;
    wire boundary=part==(parity==58 ? 7 : 3);
    wire roll=phase==INIT || phase==APPLY || phase==ZNEXT;
    reg [5:0] scan;
    wire [63:0] packed_row=bank[feeding ? part : scan[5:3]];
    reg [63:0] slice;
    reg [7:0] head;
    wire [63:0] weights[0:7];
    genvar j;
    generate for(j=0;j<64;j=j+1) begin: forward
        localparam [7:0] INV=power(254-j);
        assign weights[j/8][8*(j%8)+:8]=INV;
    end endgenerate
    always @(posedge clk) begin
        if(!rst_n || start) begin consumed<=0;part<=0;scan<=0;fill<=0;finish<=0;end
        else begin
            fill<={fill[1:0],feeding};
            finish<={finish[1:0],feeding && boundary && consumed==last_symbol};
            if(feeding)begin
                part<=boundary ? 0 : part+1'b1;
                if(boundary) consumed<=consumed+1'b1;
            end
            if(roll) scan<=scan==parity-1'b1 ? 0 : scan+1'b1;
        end
        sym0<=stored;sym1<=sym0;sym2<=sym1;
        part0<=part;part1<=part0;part2<=part1;
        slice<=packed_row;
        head<=slice[8*scan[2:0]+:8];
    end

    reg [255:0] sigma,aux,window,fresh;
    reg [7:0] auxpoly[0:29];
    reg [5:0] deg,trial;
    reg [7:0] discrepancy,rho,ratio;
    reg [14:0] ratio_raw;
    wire [7:0] inverse_raw;
    reg [7:0] inverse;
    hqc_rs_inverse inv0(rho,inverse_raw);
    always @(posedge clk) inverse<=inverse_raw;
    wire promote=discrepancy!=0 && trial>deg;
    reg zphase;
    reg [1:0] group_no;
    wire bypass=phase==APPLY || phase==FACTOR || (phase==ZNEXT && mu+1!=t);
    wire issuing=phase==DOT || phase==UPDATE || bypass;
    wire update=phase==UPDATE || phase==FACTOR;
    wire [63:0] left=(update ? aux[group_no*64+:64] : sigma[group_no*64+:64]);
    wire [63:0] right=(update ? {8{ratio}} : window[group_no*64+:64]);
    reg [2:0] pipe,fin,modify;
    reg [1:0] row0,row1,row2;
    reg [63:0] lhs,rhs;
    reg [14:0] raw_prod[0:7];
    reg [7:0] product[0:7];
    wire [63:0] vector;
    generate for(j=0;j<8;j=j+1) begin: lane
        always @(posedge clk) begin
            raw_prod[j]<=raw(lhs[8*j+:8],rhs[8*j+:8]);
            product[j]<=reduce(raw_prod[j]);
        end
        assign vector[8*j+:8]=product[j];
    end endgenerate
    wire [7:0] sum=product[0]^product[1]^product[2]^product[3]^
                   product[4]^product[5]^product[6]^product[7];
    reg [7:0] dot_sum;
    always @(posedge clk) if(fill[2]) bank[part2]<=vector^{8{sym2}};
    always @(posedge clk)begin
        // 让发射与前一阶段的寄存器写回重叠。每次只旁路固定的最低八项。
        case(phase)
            INPUTS:begin lhs<=consumed==0 ? 0 : packed_row;rhs<=weights[part];end
            FACTOR:begin lhs<=aux[63:0];rhs<={8{reduce(ratio_raw)}};end
            APPLY:begin lhs<=fresh[63:0];rhs<={mu+1==parity ? 56'd0 : window[55:0],head};end
            ZNEXT:begin lhs<=sigma[63:0];rhs<={window[55:0],head};end
            default:begin lhs<=left;rhs<=right;end
        endcase
        row0<=bypass ? 0 : group_no;row1<=row0;row2<=row1;
        if(!rst_n || start)pipe<=0;
        else pipe<={pipe[1:0],issuing};
        modify<={modify[1:0],update};
        fin<={fin[1:0],!bypass && group_no==t[4:3]};
        if(pipe[2] && modify[2])fresh[row2*64+:64]<=vector^sigma[row2*64+:64];
        if(pipe[2] && !modify[2])dot_sum<=(row2==0 ? 8'd0 : dot_sum)^sum;
    end

    // 每轮计算差值，再更新截断至 t 的定位多项式；最后重用相同点积求 Z。
    always @(posedge clk)begin
        if(!rst_n || start)begin
            phase<=rst_n ? INPUTS : IDLE;
            index<=0;
            parity<=mode==0 ? 30 : mode==1 ? 32 : 58;
            t<=mode==0 ? 15 : mode==1 ? 16 : 29;
            last_symbol<=mode==0 ? 45 : mode==1 ? 55 : 89;
            last_byte<=mode==0 ? 15 : mode==1 ? 23 : 31;
            mask<=mode==0 ? {128'b0,{128{1'b1}}} :
                  mode==1 ? {120'b0,{136{1'b1}}} : {16'b0,{240{1'b1}}};
        end else begin
            if(pipe[2] && fin[2])phase<=modify[2] ? APPLY : zphase ? ZNEXT : RATIO;
            case(phase)
                INPUTS:begin
                    if(give) index<=index+1'b1;
                    if(finish[2]) phase<=INIT;
                end
                INIT:begin
                    phase<=DOT; group_no<=0; mu<=0; zphase<=0; window<={248'b0,head};
                    sigma<=1;aux<=256'h100;rho<=1;deg<=0;trial<=1;auxpoly[0]<=1;
                end
                DOT,UPDATE:begin
                    group_no<=group_no+1'b1;
                    if(group_no==t[4:3])phase<=WAIT_LAST;
                end
                RATIO:begin
                    discrepancy<=dot_sum;ratio_raw<=raw(dot_sum,inverse);phase<=FACTOR;
                end
                FACTOR:begin
                    ratio<=reduce(ratio_raw);group_no<=1;phase<=UPDATE;
                end
                APPLY:begin
                    sigma<=fresh&mask;
                    aux<=(promote ? sigma : aux)<<8;
                    if(promote)begin deg<=trial;rho<=discrepancy;trial<=deg+1'b1;end
                    else trial<=trial+1'b1;
                    if(mu+1==parity)begin
                        zphase<=1;mu<=0;window<={248'b0,head};
                    end else begin
                        mu<=mu+1'b1;window<={window[247:0],head};
                    end
                    group_no<=1;phase<=DOT;
                end
                ZNEXT:begin
                    auxpoly[mu+1]<=dot_sum^sigma[8*(mu+1)+:8];
                    window<={window[247:0],head};
                    mu<=mu+1'b1;group_no<=1;
                    phase<=(mu+1==t) ? SEED : DOT;
                end
                SEED:begin point<=last_byte;phase<=EVAL;end
                EVAL:begin point<=point-1'b1;if(!point)phase<=IDLE;end
                default:begin end
            endcase
        end
    end

    // 反向遍历消息位，求值点从 1 开始每次乘 3。奇次项保留原次数。
    reg [7:0] locator[0:29],eval_z[0:29];
    generate for(j=0;j<30;j=j+1) begin: chien
        localparam [7:0] ALPHA=power(j);
        always @(posedge clk)begin
            if(phase==SEED)begin
                locator[j]<=sigma[8*j+:8];
                eval_z[j]<=j<=t ? auxpoly[j] : 8'd0;
            end else if(phase==EVAL)begin
                locator[j]<=reduce(raw(locator[j],ALPHA));
                eval_z[j]<=reduce(raw(eval_z[j],ALPHA));
            end
        end
    end endgenerate
    reg [7:0] s0,s1,numerator;
    integer i;
    always @* begin
        s0=0;s1=0;numerator=0;
        for(i=0;i<30;i=i+1)begin
            if(i%2)s1=s1^locator[i];else s0=s0^locator[i];
            numerator=numerator^eval_z[i];
        end
    end
    reg [7:0] s0q,s1q,nq,num2,den2,m0,m1,m2;
    wire [7:0] reciprocal;
    hqc_rs_inverse inv1(s1q,reciprocal);
    reg [14:0] mag;
    reg [4:0] a0,a1,a2;
    reg [2:0] vpipe;
    always @(posedge clk)begin
        if(!rst_n || start)begin vpipe<=0;valid<=0;last<=0;end
        else begin
            vpipe<={vpipe[1:0],phase==EVAL};
            valid<=vpipe[2];last<=vpipe[2] && a2==0;
        end
        a0<=point;a1<=a0;a2<=a1;
        m0<=stored;m1<=m0;m2<=m1;
        s0q<=s0;s1q<=s1;nq<=numerator;
        num2<=nq;den2<=s0q==s1q ? reciprocal : 8'd0;
        mag<=raw(num2,den2);
        octet<=m2^reduce(mag);address<=a2;
    end
    // synthesis translate_off
    always @(posedge clk)if(rst_n && !start)begin
        if(give && (phase!=INPUTS || index>last_symbol))$fatal(1,"RS input outside frame");
        if(feeding && fill[2] && part==part2)$fatal(1,"RS hazard");
        if(phase==WAIT_LAST && pipe==0)$fatal(1,"RS empty pipeline");
    end
    // synthesis translate_on
endmodule
