`timescale 1ns/1ps

module sync_fifo_tb;
    localparam WIDTH = 8;
    localparam DEPTH = 8;

    reg              clk;
    reg              rst_n;
    reg              wr_en;
    reg              rd_en;
    reg  [WIDTH-1:0] din;
    wire [WIDTH-1:0] dout;
    wire             full;
    wire             empty;

    sync_fifo #(.WIDTH(WIDTH), .DEPTH(DEPTH)) dut (
        .clk  (clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din  (din),
        .dout (dout),
        .full (full),
        .empty(empty)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer i;
    integer errors;

    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, sync_fifo_tb);

        errors = 0;
        rst_n  = 0;
        wr_en  = 0;
        rd_en  = 0;
        din    = 0;
        repeat (2) @(posedge clk);
        rst_n = 1;
        @(posedge clk);

        if (!empty) begin
            $display("FAIL: should start empty");
            errors = errors + 1;
        end

        // Fill
        for (i = 0; i < DEPTH; i = i + 1) begin
            wr_en = 1;
            din   = i[7:0] + 8'h10;
            @(posedge clk);
        end
        wr_en = 0;
        #1;
        if (!full) begin
            $display("FAIL: should be full");
            errors = errors + 1;
        end

        // Read all
        for (i = 0; i < DEPTH; i = i + 1) begin
            rd_en = 1;
            @(posedge clk);
            #1;
            if (dout !== (i[7:0] + 8'h10)) begin
                $display("FAIL: dout mismatch at %0d: got %h", i, dout);
                errors = errors + 1;
            end
        end
        rd_en = 0;
        #1;
        if (!empty) begin
            $display("FAIL: should be empty after reads");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS");
        else
            $display("FAILED with %0d error(s)", errors);

        $finish;
    end
endmodule
