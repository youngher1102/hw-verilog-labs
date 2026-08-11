// Synchronous FIFO (fall-through / first-word-fall-through style not required).
// DEPTH must be a power of 2 for simple pointer wrap with AND mask.

module sync_fifo #(
    parameter WIDTH = 8,
    parameter DEPTH = 8  // power of 2
) (
    input  wire             clk,
    input  wire             rst_n,
    input  wire             wr_en,
    input  wire             rd_en,
    input  wire [WIDTH-1:0] din,
    output reg  [WIDTH-1:0] dout,
    output wire             full,
    output wire             empty
);

    localparam ADDR_W = $clog2(DEPTH);

    reg [WIDTH-1:0] mem [0:DEPTH-1];
    reg [ADDR_W:0]  wr_ptr; // extra bit to distinguish full/empty
    reg [ADDR_W:0]  rd_ptr;

    wire [ADDR_W:0] wr_ptr_next = wr_ptr + 1'b1;
    wire [ADDR_W:0] rd_ptr_next = rd_ptr + 1'b1;

    assign empty = (wr_ptr == rd_ptr);
    assign full  = (wr_ptr[ADDR_W] != rd_ptr[ADDR_W]) &&
                   (wr_ptr[ADDR_W-1:0] == rd_ptr[ADDR_W-1:0]);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            dout   <= {WIDTH{1'b0}};
        end else begin
            if (wr_en && !full) begin
                mem[wr_ptr[ADDR_W-1:0]] <= din;
                wr_ptr <= wr_ptr_next;
            end
            if (rd_en && !empty) begin
                dout   <= mem[rd_ptr[ADDR_W-1:0]];
                rd_ptr <= rd_ptr_next;
            end
        end
    end

endmodule
