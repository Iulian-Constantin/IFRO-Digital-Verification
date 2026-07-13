module TOP(
    input  logic         clk_i,
    input  logic         rstn_i,
    input  logic         acc_en_i,
    input  logic         wr_en_i,
    input  logic  [2:0]  addr_i,
    input  logic  [15:0] wdata_i,
    input  logic         input1_i,
    input  logic         input2_i,
    input  logic         input3_i,
    input  logic         input4_i,
    input  logic         input5_i,
    input  logic         input6_i,
    input  logic         input7_i,
    input  logic         input8_i,
    input  logic         input9_i,
    input  logic         input10_i,
    input  logic         input11_i,
    input  logic         input12_i,
    input  logic         input13_i,
    input  logic         input14_i,
    input  logic         input15_i,
    output logic [15:0]  rdata_o,
    output logic         out_o
);
logic [3:0]  input_selection;
logic        out_mux16;
logic        sync_out;
logic        input_source;
logic        clear;
logic [15:0] ctrl0;
logic [15:0] pwm_mode;
logic [15:0] cnt_mode0;
logic [15:0] cnt_mode1;
logic        timer_running;
logic [9:0]  capture_value;
logic [9:0]  counter_value;
logic        sw_trigger;

register_block register_block_inst(
    .clk_i(clk_i),
    .rstn_i(rstn_i),
    .acc_en_i(acc_en_i),
    .wr_en_i(wr_en_i),
    .addr_i(addr_i),
    .wdata_i(wdata_i),
    .timer_running(timer_running),
    .counter_value(counter_value),
    .capture_value(capture_value),
    .ctrl0(ctrl0), 
    .pwm_mode(pwm_mode),
    .cnt_mode0(cnt_mode0),
    .cnt_mode1(cnt_mode1),
    .input_selection(input_selection),
    .sw_trigger(sw_trigger),
    .clear(clear),
    .rdata_o(rdata_o)
);

MUX16 mux16_inst(
    .input1_i(input1_i),
    .input2_i(input2_i),
    .input3_i(input3_i),
    .input4_i(input4_i),
    .input5_i(input5_i),
    .input6_i(input6_i),
    .input7_i(input7_i),
    .input8_i(input8_i),
    .input9_i(input9_i),
    .input10_i(input10_i),
    .input11_i(input11_i),
    .input12_i(input12_i),
    .input13_i(input13_i),
    .input14_i(input14_i),
    .input15_i(input15_i),
    .input_selection(input_selection),
    .out(out_mux16)
);
Synchroniser synchroniser_inst(
    .clk_i(clk_i),
    .async_i(out_mux16),
    .sync_o(sync_out)
);
Counter_Core counter_core_inst(
    .input_source(input_source),
    .clk_i(clk_i),
    .rstn_i(rstn_i),
    .clear(clear),
    .mode(ctrl0[1:0]),
    .prescale_sel(pwm_mode[13:12]),
    .dutycycle_limit(pwm_mode[9:0]),
    .trigger_sel(cnt_mode0[5:4]),
    .target_value(cnt_mode1[9:0]),
    .capture_selection(cnt_mode0[13:12]),
    .output_function(cnt_mode0[8]),
    .out(out_o),
    .timer_running(timer_running),
    .counter_value(counter_value),
    .capture_value(capture_value)
);

always_comb begin
    if(input_selection == 4'b0000) begin
        input_source = sw_trigger;
    end
    else begin
        input_source = sync_out;
    end
end
endmodule