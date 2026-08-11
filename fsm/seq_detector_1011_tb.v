`timescale 1ns/1ps

module seq_detector_1011_tb;
    reg  clk;
    reg  rst_n;
    reg  in;
    wire detected;

    seq_detector_1011 dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .in      (in),
        .detected(detected)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task send_bit;
        input b;
        begin
            in = b;
            @(posedge clk);
            #1;
        end
    endtask

    integer errors;

    initial begin
        $dumpfile("fsm.vcd");
        $dumpvars(0, seq_detector_1011_tb);

        errors = 0;
        rst_n  = 0;
        in     = 0;
        repeat (2) @(posedge clk);
        rst_n  = 1;
        @(posedge clk);

        // Stream: 1 0 1 1  -> detect
        send_bit(1);
        send_bit(0);
        send_bit(1);
        send_bit(1);
        if (!detected) begin
            $display("FAIL: expected detect after 1011");
            errors = errors + 1;
        end

        // Next bit 0 -> leave detect state
        send_bit(0);
        if (detected) begin
            $display("FAIL: detected should be low after leaving S1011");
            errors = errors + 1;
        end

        // Overlapping-ish check: 1011011
        rst_n = 0;
        @(posedge clk);
        rst_n = 1;
        @(posedge clk);
        send_bit(1);
        send_bit(0);
        send_bit(1);
        send_bit(1); // first detect
        if (!detected) begin
            $display("FAIL: first detect");
            errors = errors + 1;
        end
        send_bit(0);
        send_bit(1);
        send_bit(1); // second detect via overlap handling
        if (!detected) begin
            $display("FAIL: second detect");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS");
        else
            $display("FAILED with %0d error(s)", errors);

        $finish;
    end
endmodule
