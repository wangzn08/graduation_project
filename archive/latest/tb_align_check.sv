module tb_align_check; localparam B=128;
function automatic [B - 1:0] shift_0;
		input reg [B - 1:0] low_word;
		input reg [B - 1:0] high_word;
		input reg [6:0] shift;
		reg [(2 * B) - 1:0] joined_words;
		begin
			joined_words = {high_word, low_word};
			shift_0 = joined_words >> shift;
		end
	endfunction
function automatic [B - 1:0] shift_1;
		input reg [B - 1:0] low_word;
		input reg [B - 1:0] high_word;
		input reg [6:0] shift;
		reg [(2 * B) - 1:0] joined_words;
		reg [B + 3 - 1:0] coarse_word;
		begin
			joined_words = {high_word, low_word};
			coarse_word = joined_words >> {shift[6:2], 2'b0};
			shift_1 = coarse_word >> shift[1:0];
		end
	endfunction
function automatic [B - 1:0] shift_2;
		input reg [B - 1:0] low_word;
		input reg [B - 1:0] high_word;
		input reg [6:0] shift;
		reg [(2 * B) - 1:0] joined_words;
		reg [B + 15 - 1:0] coarse_word;
		begin
			joined_words = {high_word, low_word};
			coarse_word = joined_words >> {shift[6:4], 4'b0};
			shift_2 = coarse_word >> shift[3:0];
		end
	endfunction
function automatic [B - 1:0] shift_3;
		input reg [B - 1:0] low_word;
		input reg [B - 1:0] high_word;
		input reg [6:0] shift;
		reg [(2 * B) - 1:0] joined_words;
		reg [B + 63 - 1:0] coarse_word;
		begin
			joined_words = {high_word, low_word};
			coarse_word = joined_words >> {shift[6:6], 6'b0};
			shift_3 = coarse_word >> shift[5:0];
		end
	endfunction

reg [255:0] x;
reg [127:0] expected;
integer p, k;
initial begin
    for (k=0;k<128;k=k+1) begin
        for (p=0;p<256;p=p+1) begin
            x=256'b1 << p;
            expected=shift_0(x[127:0],x[255:128],k[6:0]);
            if (shift_1(x[127:0],x[255:128],k[6:0]) !== expected ||
                shift_2(x[127:0],x[255:128],k[6:0]) !== expected ||
                shift_3(x[127:0],x[255:128],k[6:0]) !== expected)
                $fatal(1,"alignment mismatch shift=%0d position=%0d",k,p);
        end
    end
    $display("PASS all 3 candidates: 128 shifts x 256 bit positions");
    $finish;
end
endmodule
