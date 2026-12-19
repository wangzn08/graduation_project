// 作用：按 RM 交付顺序计算缩放伴随式，输出纠正后的消息字节，地址从 K−1 到 0。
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
    reg [7:0] synd[0:57];
    reg [7:0] message[0:31];
    wire receiving=phase==INPUTS && give;
    wire roll=(phase==INIT || phase==APPLY || phase==ZNEXT);
    genvar j;
    // 每次收到符号，伴随式向左递推一次。最后得到原 S_i 乘以 α^(-(i+1)(N-1))。
    generate for(j=0;j<58;j=j+1)begin: forward
        localparam [7:0] INV=power(254-j);
        wire [7:0] after=reduce(raw(synd[j],INV))^symbol;
        wire [7:0] successor;
        if(j==57)assign successor=synd[0];
        else if(j==29 || j==31)assign successor=(parity==j+1) ? synd[0] : synd[j+1];
        else assign successor=synd[j+1];
        always @(posedge clk)begin
            if(start)synd[j]<=0;
            else if(receiving)synd[j]<=after;
            else if(roll)synd[j]<=successor;
        end
    end endgenerate
    // 收齐校验段之后只存消息段，非法码字也执行全部轮次。
    wire [6:0] msg_addr=index-parity;
    always @(posedge clk)if(receiving && index>=parity)message[msg_addr[4:0]]<=symbol;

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
    wire bypass=phase==APPLY;
    wire issuing=phase==DOT || phase==UPDATE || bypass;
    wire update=phase==UPDATE;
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
    always @(posedge clk)begin
        // APPLY 时 fresh 的最低 8 个系数均在三档有效范围内。
        // 最后一次 BM 的下一轮改求 Z，窗口只保留第一个伴随式。
        lhs<=bypass ? fresh[63:0] : left;
        rhs<=bypass ? {mu+1==parity ? 56'd0 : window[55:0],synd[0]} : right;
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
                INPUTS: if(give)begin
                    index<=index+1'b1;
                    if(index==last_symbol)phase<=INIT;
                end
                INIT:begin
                    phase<=DOT; group_no<=0; mu<=0; zphase<=0; window<={248'b0,synd[0]};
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
                    ratio<=reduce(ratio_raw);group_no<=0;phase<=UPDATE;
                end
                APPLY:begin
                    sigma<=fresh&mask;
                    aux<=(promote ? sigma : aux)<<8;
                    if(promote)begin deg<=trial;rho<=discrepancy;trial<=deg+1'b1;end
                    else trial<=trial+1'b1;
                    if(mu+1==parity)begin
                        zphase<=1;mu<=0;window<={248'b0,synd[0]};
                    end else begin
                        mu<=mu+1'b1;window<={window[247:0],synd[0]};
                    end
                    group_no<=1;phase<=DOT;
                end
                ZNEXT:begin
                    auxpoly[mu+1]<=dot_sum^sigma[8*(mu+1)+:8];
                    window<={window[247:0],synd[0]};
                    mu<=mu+1'b1;group_no<=0;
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
        m0<=message[point];m1<=m0;m2<=m1;
        s0q<=s0;s1q<=s1;nq<=numerator;
        num2<=nq;den2<=s0q==s1q ? reciprocal : 8'd0;
        mag<=raw(num2,den2);
        octet<=m2^reduce(mag);address<=a2;
    end
    // synthesis translate_off
    always @(posedge clk)if(rst_n && !start)begin
        if(give && phase!=INPUTS)$fatal(1,"RS input outside frame");
        if(phase==WAIT_LAST && pipe==0)$fatal(1,"RS empty pipeline");
    end
    // synthesis translate_on
endmodule
