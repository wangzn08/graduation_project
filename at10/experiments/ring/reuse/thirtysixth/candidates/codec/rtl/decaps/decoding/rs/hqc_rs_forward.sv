// 第三十六轮。BM 与 Forney 复用域乘和倒数表，Z 沿用辅助存储，原位读改写定位式。
// 作用：按 RM 交付顺序计算缩放伴随式，输出纠正后的消息字节，地址从 K−1 到 0。
// 第三十四轮紧凑候选：伴随式、关键方程和 Chien 求值共用八个乘法通道。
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
            for(i=0;i<exponent;i=i+1)
                power=power^{power[6:0],1'b0}^(power[7] ? 8'h1b : 8'd0);
        end
    endfunction
    localparam IDLE=0, INPUTS=1, INIT=2, DOT=3, WAIT_LAST=4, RATIO=5,
               FACTOR=6, UPDATE=7, APPLY=8, ZNEXT=9, SEED=10, LOC=11, EVAL=12, WAIT_EVAL=13, SEND=14;
    reg [3:0] phase;
    reg [6:0] index,last_symbol;
    reg [5:0] parity,mu,last_mu;
    reg [4:0] t,last_byte,point;
    reg [1:0] groups, row;
    // 同一缓冲保留最多 90 个输入符号，解码末尾从系统码段倒序读出。
    // 允许每拍给一个字节。上游八路 RM 的正常符号间隔至少 16 拍。
    (* ram_style="distributed" *) reg [7:0] symbols[0:127];
    reg [6:0] consumed;
    wire receiving=phase==INPUTS && give;
    always @(posedge clk) if(receiving) symbols[index]<=symbol;
    wire [7:0] stored=symbols[consumed];

    // F[j] <- F[j] * α^(-j-1) + symbol。每拍八项，4/4/8 拍完成一个符号。
    // 两次同地址发射至少隔 4 拍，首次写回只需 3 拍，因而无写后读冲突。
    (* ram_style="distributed" *) reg [63:0] bank[0:7];
    reg [2:0] part, part0, part1, part2;
    reg [2:0] fill, finish;
    reg [7:0] sym0, sym1, sym2;
    wire feeding=phase==INPUTS && consumed!=index;
    wire boundary=part==(parity==58 ? 7 : 3);
    wire dot=phase==DOT || phase==APPLY || (phase==ZNEXT && mu!=t);
    wire update=phase==UPDATE || phase==FACTOR;
    wire roll=dot && row==0;
    reg [5:0] scan;
    wire [63:0] packed_row=bank[phase==INPUTS ? part : scan[5:3]];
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
            end else if(phase==SEED) consumed<=last_symbol;
            else if(phase==EVAL && row==groups) consumed<=consumed-1'b1;
            if(roll) scan<=scan==parity-1'b1 ? 0 : scan+1'b1;
        end
        sym0<=stored;sym1<=sym0;sym2<=sym1;
        part0<=part;part1<=part0;part2<=part1;
        slice<=packed_row;
        head<=slice[8*scan[2:0]+:8];
    end

    // 系数按 8 个字节一排。逐排读取并就地更新，避免为每个系数装设反馈多路器。
    (* ram_style="distributed" *) reg [63:0] sigma[0:3],aux[0:3],window[0:3];
    reg [63:0] zbuf;
    reg [1:0] zaddr;
    reg zpending,zphase,promote;
    reg [5:0] deg,trial;
    reg [7:0] discrepancy,rho,ratio,inverse;
    reg [14:0] ratio_raw;
    wire [7:0] inverse_raw;
    hqc_rs_inverse inv0(rho,inverse_raw);

    reg first_pass,empty_window;
    wire [63:0] current=first_pass ? (row==0 ? 64'd1 : 64'd0) : sigma[row];
    wire [63:0] shifted=first_pass ? (row==0 ? 64'h100 : 64'd0) : aux[row];
    wire [63:0] previous=empty_window ? 0 : window[row];
    wire [63:0] source_poly=promote ? current : shifted;
    reg [7:0] win_carry,aux_carry;
    wire [63:0] win_data={previous[55:0],row==0 ? head : win_carry};
    wire [63:0] aux_data={source_poly[55:0],row==0 ? 8'd0 : aux_carry};
    always @(posedge clk) begin
        if(dot) begin
            window[row]<=win_data;
            win_carry<=previous[63:56];
        end
        if(update) aux_carry<=source_poly[63:56];
    end

    // 第 j 项在下一求值点乘 α^j。每点先扫定位式，再扫 Z。
    // 同一组两次出现至少相隔 4 拍，足够将 3 拍流水的乘积写回原位置。
    wire [63:0] powers[0:3];
    generate for(j=0;j<32;j=j+1)begin: factors
        localparam [7:0] ALPHA=power(j);
        assign powers[j/8][8*(j%8)+:8]=ALPHA;
    end endgenerate
    reg [63:0] lhs,rhs;
    reg [2:0] first_pipe;
    reg [2:0] pending,fin,modify,locpipe,zpipe;
    reg [1:0] row0,row1,row2;
    // 每轮每行只更新一次，写回沿直接读该行旧值。首轮从常数 1 开始。
    wire [63:0] old2=first_pipe[2] ? (row2==0 ? 64'd1 : 64'd0) : sigma[row2];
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
    wire [63:0] new_sigma=vector^old2;
    wire [63:0] trimmed=(parity==32 && row2==2) ? {56'd0,new_sigma[7:0]} :
                        (row2==3) ? {16'd0,new_sigma[47:0]} : new_sigma;
    reg [7:0] dot_sum,sigma_z;
    reg [4:0] zidx;
    always @(posedge clk)begin
        if(phase==INPUTS) begin
            lhs<=consumed==0 ? 0 : packed_row;
            rhs<=weights[part];
        end else if(update)begin
            lhs<=shifted;
            rhs<={8{phase==FACTOR ? reduce(ratio_raw) : ratio}};
        end else begin
            lhs<=phase==EVAL ? aux[row] : current;
            rhs<=dot ? win_data : powers[row];
        end
        first_pipe<={first_pipe[1:0],first_pass};
        row0<=row;row1<=row0;row2<=row1;
        if(!rst_n || start) begin
            pending<=0;modify<=0;locpipe<=0;zpipe<=0;zpending<=0;
        end else begin
            pending<={pending[1:0],dot || update};
            modify<={modify[1:0],update};
            locpipe<={locpipe[1:0],phase==LOC};
            zpipe<={zpipe[1:0],phase==EVAL};
            zpending<=phase==ZNEXT && (&mu[2:0] || mu==t);
        end
        fin<={fin[1:0],row==groups};
        if(fill[2]) bank[part2]<=vector^{8{sym2}};
        if(modify[2] || locpipe[2]) sigma[row2]<=modify[2] ? trimmed : vector;
        if(dot && zphase && row==zidx[4:3]) sigma_z<=current[8*zidx[2:0]+:8];
        if(phase==ZNEXT) zaddr<=mu[4:3];
        // BM 完成后不再读取辅助多项式，Z 按行覆盖同一小存储。
        if(update) aux[row]<=aux_data;
        else if(zpending) aux[zaddr]<=zbuf;
        else if(zpipe[2]) aux[row2]<=vector;
    end

    // 每个字节使用固定写片和三位行内译码，避免可变位移器进入写回路径。
    generate for(j=0;j<8;j=j+1)begin: collect_z
        always @(posedge clk) begin
            if(phase==INIT) zbuf[8*j+:8]<=j==0 ? 8'd1 : 8'd0;
            else if(phase==ZNEXT && mu[2:0]==j) zbuf[8*j+:8]<=dot_sum^sigma_z;
            else if(zpending) zbuf[8*j+:8]<=0;
        end
    end endgenerate

    // 累加奇、偶次项和分子。仅用一个小域乘执行 Forney 修正。
    // 相邻消息字节至少间隔四拍，足够让末次修正与下一个位置重叠。
    wire [7:0] even_part=lhs[7:0]^lhs[23:16]^lhs[39:32]^lhs[55:48];
    wire [7:0] odd_part=lhs[15:8]^lhs[31:24]^lhs[47:40]^lhs[63:56];
    reg [7:0] even,saved;
    // Chien 求值从第 0 行重新累加奇项，此时 BM 已结束，复用 rho 及倒数表。
    wire [7:0] odd=rho;
    reg [3:0] correction;
    reg [4:0] saved_addr;
    (* ram_style="distributed" *) reg [7:0] corrected[0:31];
    always @(posedge clk)begin
        if(!rst_n || start) correction<=0;
        else correction<={correction[2:0],phase==EVAL && row==groups};
        if(phase==EVAL && row==groups)begin
            saved<=stored;
            saved_addr<=point;
        end
        if(locpipe[0]) even<=(row0==0 ? 8'd0 : even)^even_part;
        // 关键方程与 Forney 修正分时使用点积寄存器、倒数表和多项式乘法。
        if(zpipe[0]) dot_sum<=(row0==0 ? 8'd0 : dot_sum)^even_part^odd_part;
        else if(pending[2] && !modify[2]) dot_sum<=(row2==0 ? 8'd0 : dot_sum)^sum;
        inverse<=correction[1] && even!=odd ? 8'd0 : inverse_raw;
        if(phase==RATIO || correction[2]) ratio_raw<=raw(dot_sum,inverse);
        if(correction[3]) corrected[saved_addr]<=saved^reduce(ratio_raw);
        valid<=rst_n && !start && phase==SEND;
        last<=rst_n && !start && phase==SEND && point==0;
        address<=point;
        octet<=corrected[point];
    end

    always @(posedge clk)begin
        if(!rst_n || start)begin
            phase<=rst_n ? INPUTS : IDLE;
            index<=0;row<=0;
            parity<=mode==0 ? 30 : mode==1 ? 32 : 58;
            last_mu<=mode==0 ? 29 : mode==1 ? 31 : 57;
            t<=mode==0 ? 15 : mode==1 ? 16 : 29;
            groups<=mode==0 ? 1 : mode==1 ? 2 : 3;
            last_symbol<=mode==0 ? 45 : mode==1 ? 55 : 89;
            last_byte<=mode==0 ? 15 : mode==1 ? 23 : 31;
        end else begin
            if(locpipe[0]) rho<=(row0==0 ? 8'd0 : rho)^odd_part;
            if(pending[2] && fin[2]) phase<=modify[2] ? APPLY : zphase ? ZNEXT : RATIO;
            if(dot || update || phase==LOC || phase==EVAL) row<=row==groups ? 0 : row+1'b1;
            case(phase)
                INPUTS:begin
                    if(give)index<=index+1'b1;
                    if(finish[2])phase<=INIT;
                end
                INIT:begin
                    phase<=DOT;mu<=0;zphase<=0;rho<=1;deg<=0;trial<=1;
                    first_pass<=1;empty_window<=1;zidx<=1;
                end
                DOT:if(row==groups)begin
                    if(zphase)begin mu<=mu+1'b1;zidx<=zidx+1'b1;end
                    empty_window<=0;
                    phase<=WAIT_LAST;
                end
                RATIO:begin
                    discrepancy<=dot_sum;
                    promote<=dot_sum!=0 && trial>deg;
                    phase<=FACTOR;
                end
                FACTOR:begin ratio<=reduce(ratio_raw);phase<=UPDATE;end
                UPDATE:if(row==groups)begin
                    first_pass<=0;
                    empty_window<=mu==last_mu;
                    if(promote)begin deg<=trial;rho<=discrepancy;trial<=deg+1'b1;end
                    else trial<=trial+1'b1;
                    if(mu==last_mu)begin zphase<=1;mu<=0;end
                    else mu<=mu+1'b1;
                    phase<=WAIT_LAST;
                end
                APPLY:phase<=DOT;
                ZNEXT:phase<=mu==t ? SEED : DOT;
                SEED:begin point<=last_byte;phase<=LOC;end
                LOC:if(row==groups)phase<=EVAL;
                EVAL:if(row==groups)begin
                    point<=point-1'b1;phase<=point==0 ? WAIT_EVAL : LOC;
                end
                WAIT_EVAL:if(correction[3])begin point<=last_byte;phase<=SEND;end
                SEND:begin point<=point-1'b1;if(!point)phase<=IDLE;end
                default:begin end
            endcase
        end
    end
    // synthesis translate_off
    // 保留旧版延迟链作仿真对照，逐次确认原位读回值与发射沿一致。
    reg [63:0] check0,check1,check2;
    always @(posedge clk) begin
        check0<=current;check1<=check0;check2<=check1;
    end
    always @(posedge clk)if(rst_n && !start)begin
        if(modify[2] && old2!==check2)$fatal(1,"RS locator old value");
        if(update && (zpending || zpipe[2]))$fatal(1,"RS shared auxiliary RAM");
        if(phase==RATIO && correction[2])$fatal(1,"RS shared multiplier");
        if(give && (phase!=INPUTS || index>last_symbol))$fatal(1,"RS input outside frame");
        if(feeding && fill[2] && part==part2)$fatal(1,"RS syndrome hazard");
        if(phase==WAIT_LAST && pending==0)$fatal(1,"RS empty pipeline");
        if(phase==LOC && locpipe[2] && row==row2)$fatal(1,"RS locator hazard");
        if(phase==EVAL && zpipe[2] && row==row2)$fatal(1,"RS Z hazard");
    end
    // synthesis translate_on
endmodule
