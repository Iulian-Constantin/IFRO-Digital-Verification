`timescale 1ns/1ps
module TOP_TB();
logic         clk_i_tb;
logic         rstn_i_tb;
logic         acc_en_i_tb;
logic         wr_en_i_tb;
logic  [2:0]  addr_i_tb;
logic  [15:0] wdata_i_tb;
logic         input1_i_tb;
logic         input2_i_tb;
logic         input3_i_tb;
logic         input4_i_tb;
logic         input5_i_tb;
logic         input6_i_tb;
logic         input7_i_tb;
logic         input8_i_tb;
logic         input9_i_tb;
logic         input10_i_tb;
logic         input11_i_tb;
logic         input12_i_tb;
logic         input13_i_tb;
logic         input14_i_tb;
logic         input15_i_tb;
logic [15:0]  rdata_o_tb;
logic         out_o_tb;
TOP DUT (
    .clk_i(clk_i_tb),
    .rstn_i(rstn_i_tb),
    .acc_en_i(acc_en_i_tb),
    .wr_en_i(wr_en_i_tb),
    .addr_i(addr_i_tb),
    .wdata_i(wdata_i_tb),
    .input1_i(input1_i_tb),
    .input2_i(input2_i_tb),
    .input3_i(input3_i_tb),
    .input4_i(input4_i_tb),
    .input5_i(input5_i_tb),
    .input6_i(input6_i_tb),
    .input7_i(input7_i_tb),
    .input8_i(input8_i_tb),
    .input9_i(input9_i_tb),
    .input10_i(input10_i_tb),
    .input11_i(input11_i_tb),
    .input12_i(input12_i_tb),
    .input13_i(input13_i_tb),
    .input14_i(input14_i_tb),
    .input15_i(input15_i_tb),
    .rdata_o(rdata_o_tb),
    .out_o(out_o_tb)
);
initial begin
    clk_i_tb = 0;
    forever #1 clk_i_tb = ~clk_i_tb;
end
initial begin
    // --- Inițializare semnale ---
    rstn_i_tb   = 0;
    acc_en_i_tb = 0;
    wr_en_i_tb  = 0;
    addr_i_tb   = 3'd0;
    wdata_i_tb  = 16'd0;
    
    input1_i_tb = 0; input2_i_tb = 0; input3_i_tb = 0; input4_i_tb = 0; input5_i_tb = 0;
    input6_i_tb = 0; input7_i_tb = 0; input8_i_tb = 0; input9_i_tb = 0; input10_i_tb = 0;
    input11_i_tb = 0; input12_i_tb = 0; input13_i_tb = 0; input14_i_tb = 0; input15_i_tb = 0;
    
    @(posedge clk_i_tb);
    @(posedge clk_i_tb);
    rstn_i_tb = 1; // Scoatere din reset
    @(posedge clk_i_tb);

    // Activare magistrală pentru scrieri
    acc_en_i_tb = 1;
    wr_en_i_tb  = 1;

    // // --- SECȚIUNE COMENTATĂ: CTRL0-PWM_MODE ---
    // addr_i_tb  = 3'd0; 
    // wdata_i_tb = 16'h0001; 
    // @(posedge clk_i_tb);
    //
    // // Adresa 1: DUTY 50% 100Hz
    // addr_i_tb  = 3'd1; 
    // wdata_i_tb = {2'b00, 2'b00, 2'b00, 10'd512}; 
    // @(posedge clk_i_tb);
    // #15000000;
    //
    // // Adresa 1: DUTY 50% 200Hz
    // addr_i_tb  = 3'd1; 
    // wdata_i_tb = {2'b00, 2'b01, 2'b00, 10'd512}; 
    // @(posedge clk_i_tb);
    // #10000000;
    //
    // // Adresa 1: DUTY 50% 320Hz
    // addr_i_tb  = 3'd1; 
    // wdata_i_tb = {2'b00, 2'b10, 2'b00, 10'd512}; 
    // @(posedge clk_i_tb);
    // #6000000;
    //
    // // Adresa 1: DUTY 50% 400Hz
    // addr_i_tb  = 3'd1; 
    // wdata_i_tb = {2'b00, 2'b11, 2'b00, 10'd512}; 
    // @(posedge clk_i_tb);
    // #5000000;

    // --- SECȚIUNE ACTIVĂ: CTRL0-COUNTER_MODE ---
    @(posedge clk_i_tb);
    addr_i_tb  = 3'd0; 
    wdata_i_tb = 16'h0002; // Trecere în Mod Counter
    
    @(posedge clk_i_tb);
    addr_i_tb  = 3'd2; 
    wdata_i_tb = {2'b00, 2'b00, 3'b000, 1'b1, 2'b00, 2'b00, 4'b0001}; // Configurare CNT_MODE0
    
    @(posedge clk_i_tb);
    addr_i_tb  = 3'd3;
    wdata_i_tb = 16'd3;    // Target value = 3
    
    @(posedge clk_i_tb);
    // Dezactivăm scrierea și trecem pe citire (opțional, pentru monitorizare)
    acc_en_i_tb = 1;
    wr_en_i_tb  = 0;
    addr_i_tb   = 3'd6;    // Adresa registrului de Capture/Stare

    // Simulăm manual trenul de impulsuri asincrone pe input1_i_tb
    for(int i = 0; i < 16; i++) begin
        @(negedge clk_i_tb);
        @(negedge clk_i_tb);
        @(negedge clk_i_tb);
        @(negedge clk_i_tb);
        input1_i_tb = ~input1_i_tb; // Toggle pe semnalul de intrare
    end

    // Închidem accesul la magistrală înainte de oprire
    acc_en_i_tb = 0;
    
    #100;
    $stop();
end
endmodule