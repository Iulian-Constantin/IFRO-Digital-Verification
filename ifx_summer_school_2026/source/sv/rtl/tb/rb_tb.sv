`timescale 1ns/1ps
module rb_tb();
logic         clk_i_tb;
logic         rstn_i_tb;
logic         acc_en_i_tb;
logic         wr_en_i_tb;
logic  [2:0]  addr_i_tb;
logic  [15:0] wdata_i_tb;
logic  [15:0] rdata_o_tb;
logic  [3:0]  input_selection_tb;
logic         sw_trigger_tb;
register_block dut (
    .clk_i(clk_i_tb),
    .rstn_i(rstn_i_tb),
    .acc_en_i(acc_en_i_tb),
    .wr_en_i(wr_en_i_tb),
    .addr_i(addr_i_tb),
    .wdata_i(wdata_i_tb),
    .input_selection(input_selection_tb),
    .sw_trigger(sw_trigger_tb),
    .rdata_o(rdata_o_tb)
);
initial begin
    clk_i_tb=0;
    forever #1 clk_i_tb=~clk_i_tb;
end
initial begin
    rstn_i_tb   = 0;
    acc_en_i_tb = 0;
    wr_en_i_tb  = 0;
    addr_i_tb   = 0;
    wdata_i_tb  = 0;
    
    #2;
    rstn_i_tb=1;
    acc_en_i_tb=1;
    wr_en_i_tb=1;
    for(int i=0;i<7;i++)begin
        addr_i_tb=i;
        wdata_i_tb=16'b1000011000000000;
        #2;
    end
    wr_en_i_tb = 0;
    #2;
    $stop();
end
endmodule
