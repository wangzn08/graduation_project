// 第三十四轮：继承第十四轮的逐字节和地址检查，逐帧扣除紧密输入留下的排队拍数。
`timescale 1ns/1ps
module tb_rs;
    reg clk=0,rst_n=0,start=0,give=0;
    always #5 clk=~clk;
    reg [1:0] mode;
    reg [7:0] symbol;
    wire valid,last;
    wire [4:0] address;
    wire [7:0] octet;
    hqc_rs_forward dut(.*);
    reg [719:0] word_in;
    reg [255:0] message;
    integer f,l,n,k,i,j,rc,frames,checks,tail,counts[0:2],aborted;
    integer stride,delay,backlog;
    task launch;
        begin
            start=1;mode=(l-1)/2;
            @(negedge clk);start=0;mode=3;
        end
    endtask
    initial begin
        repeat(5)@(negedge clk);rst_n=1;frames=0;checks=0;aborted=0;
        counts[0]=0;counts[1]=0;counts[2]=0;
        f=$fopen("input.txt","r");
        if(!f)$fatal(1,"input");
        while($fscanf(f,"%d %h %h",l,word_in,message)==3)begin
            n=l==1?46:l==3?56:90;
            k=l==1?16:l==3?24:32;
            stride=l==5?8:4;
            backlog=0;
            if(frames%19==4)begin
                launch();
                give=1;
                for(i=0;i<n;i=i+1)begin symbol=word_in[8*i+:8];@(negedge clk);end
                give=0;
                repeat(80)@(negedge clk);rst_n=0;
                repeat(2)@(negedge clk);rst_n=1;aborted=aborted+1;
                if(valid||last)$fatal(1,"reset");
            end
            launch();
            for(i=0;i<n;i=i+1)begin
                give=0;symbol=0;
                delay=frames%4==0 ? 0 : frames%4==1 ? 15 : (i+frames)%11;
                if(i>0) begin
                    backlog=backlog+stride-delay-1;
                    if(backlog<0)backlog=0;
                end
                repeat(delay)@(negedge clk);
                give=1;symbol=word_in[8*(n-1-i)+:8];
                @(negedge clk);
                if(valid || last)$fatal(1,"early");
            end
            give=0;j=0;tail=0;
            while(!last)begin
                @(negedge clk);tail=tail+1;
                if(tail>3000)$fatal(1,"timeout");
                if(valid)begin
                    if(address!==k-1-j || octet!==message[j*8+:8] || last!==(j==k-1))
                       $fatal(1,"frame %d j %d addr %d got %h want %h",frames,j,address,octet,message[j*8+:8]);
                    j=j+1;checks=checks+1;
                end else if(j)$fatal(1,"gap");
            end
            if(j!=k)$fatal(1,"short");
            tail=tail-backlog;
            if(counts[(l-1)/2] && counts[(l-1)/2]!=tail)$fatal(1,"variable");
            counts[(l-1)/2]=tail;frames=frames+1;
        end
        $display("PASS frames=%0d bytes=%0d aborts=%0d tail=%0d/%0d/%0d",frames,checks,aborted,counts[0],counts[1],counts[2]);
        $finish;
    end
endmodule
