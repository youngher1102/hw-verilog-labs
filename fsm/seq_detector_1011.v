// Moore FSM: detect the bit sequence 1-0-1-1 on serial input `in`.
// Asserts `detected` for one cycle when the sequence completes.
//
// States encode how much of "1011" we have matched so far.

module seq_detector_1011 (
    input  wire clk,
    input  wire rst_n,
    input  wire in,
    output reg  detected
);

    localparam S0    = 3'd0; // nothing matched
    localparam S1    = 3'd1; // got 1
    localparam S10   = 3'd2; // got 10
    localparam S101  = 3'd3; // got 101
    localparam S1011 = 3'd4; // got 1011 (pulse detect)

    reg [2:0] state, next_state;

    // State register
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= S0;
        else
            state <= next_state;
    end

    // Next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            S0:    next_state = in ? S1   : S0;
            S1:    next_state = in ? S1   : S10;
            S10:   next_state = in ? S101 : S0;
            // Overlap: final 1 of 1011 can start a new sequence
            S101:  next_state = in ? S1011: S10;
            S1011: next_state = in ? S1   : S10;
            default: next_state = S0;
        endcase
    end

    // Moore output: depends only on state
    always @(*) begin
        detected = (state == S1011);
    end

endmodule
