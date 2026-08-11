// Simple enable counter: counts on rising clk when en=1.
// CS-friendly: think of this as a register that does q <= q+1.

module counter #(
    parameter WIDTH = 8
) (
    input  wire             clk,
    input  wire             rst_n,  // active-low reset
    input  wire             en,
    output reg  [WIDTH-1:0] q
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            q <= {WIDTH{1'b0}};
        else if (en)
            q <= q + 1'b1;
    end

endmodule
