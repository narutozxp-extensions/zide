module test(
input clk,
input rst_n,
input d,
output reg q
);

endmodule



module test2();

    test test (
        .clk  (clk),
        .rst_n(rst_n),
        .d    (d),
        .q    (q)
    );

    always @() begin
        if() begin

        end
        
    end




endmodule
