`timescale 1ns/1ps

module counter_tb;
    localparam WIDTH = 8;

    reg              clk;
    reg              rst_n;
    reg              en;
    wire [WIDTH-1:0] q;

    counter #(.WIDTH(WIDTH)) dut (
        .clk  (clk),
        .rst_n(rst_n),
        .en   (en),
        .q    (q)
    );

    // 10 ns clock
    initial clk = 0;
    always #5 clk = ~clk;

    integer errors;

    initial begin
        $dumpfile("counter.vcd");
        $dumpvars(0, counter_tb);

        errors = 0;
        rst_n  = 0;
        en     = 0;
        // Apply async reset away from clock edge to avoid races
        @(negedge clk);
        rst_n = 0;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1;   // release reset between edges
        @(negedge clk);

        // Count 5 times
        en = 1;
        repeat (5) @(posedge clk);
        @(negedge clk);
        if (q !== 8'd5) begin
            $display("FAIL: expected 5, got %0d", q);
            errors = errors + 1;
        end

        // Disabled: should hold
        en = 0;
        repeat (3) @(posedge clk);
        @(negedge clk);
        if (q !== 8'd5) begin
            $display("FAIL: hold expected 5, got %0d", q);
            errors = errors + 1;
        end

        // Reset
        @(negedge clk);
        rst_n = 0;
        @(posedge clk);
        @(negedge clk);
        if (q !== 8'd0) begin
            $display("FAIL: reset expected 0, got %0d", q);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS");
        else
            $display("FAILED with %0d error(s)", errors);

        $finish;
    end
endmodule
