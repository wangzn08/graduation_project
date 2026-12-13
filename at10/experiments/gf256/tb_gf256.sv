// 作用：穷举 GF(256) 两个输入的 65,536 种组合，并以逐项移位参考核验。
// 迭代：AT10 Karatsuba 候选独立正确性门禁。
module tb_gf256;
reg [7:0] a,b; wire [7:0] p; reg [7:0] refp,x; reg [7:0] bits;
gf256_mul dut(a,b,p);
initial begin
for(integer i=0;i<256;i++) for(integer j=0;j<256;j++) begin
a=i; b=j; x=i; bits=j; refp=0;
for(integer k=0;k<8;k++) begin
if(bits[0]) refp=refp^x;
x=(x<<1)^(x[7]?8'h1d:0);bits=bits>>1;
end
#1; if(p!==refp) $fatal(1,"GF mismatch a=%0d b=%0d got=%h expected=%h",i,j,p,refp);
end
$display("GF256 EXHAUSTIVE PASS 65536"); $finish;
end
endmodule
