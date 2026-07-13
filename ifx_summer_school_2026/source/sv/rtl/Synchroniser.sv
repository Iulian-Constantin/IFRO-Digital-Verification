module Synchroniser(
    input  logic        clk_i,
    input  logic        async_i,
    output logic        sync_o
);
logic ff1;
logic ff2;
always_ff @(posedge clk_i) begin
    ff1 <= async_i;
    ff2 <= ff1;
end
assign sync_o = ff2;
endmodule