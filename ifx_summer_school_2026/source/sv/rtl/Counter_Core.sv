module Counter_Core(
    input  logic       input_source,
    input  logic       clk_i,
    input  logic       rstn_i,
    input  logic       clear,
    input  logic [1:0] mode,
    input  logic [1:0] prescale_sel,
    input  logic [9:0] dutycycle_limit,
    input  logic [1:0] trigger_sel,
    input  logic [9:0] target_value,
    input  logic [1:0] capture_selection,
    input  logic       output_function,
    output logic       out,
    output logic       timer_running,
    output logic [9:0] counter_value,
    output logic [9:0] capture_value
);
logic pwm_out;
logic [9:0] counter_timer_out;
logic [9:0] counter_value_pwm;
logic timer_running_pwm,timer_running_counter_timer;
always_comb begin
    case(mode)
        2'b01:  begin  
                    timer_running = timer_running_pwm;
                end
        2'b10: begin
                    timer_running = timer_running_counter_timer;
                end
        2'b11: begin
                    timer_running = timer_running_counter_timer;
                end
        default: begin
                    timer_running = 1'b0;
                end
    endcase
end
always_ff @(posedge clk_i or negedge rstn_i) begin
    if (!rstn_i) begin
        out <= 1'b0;
    end
    else if(mode == 2'b01) begin
        out <= pwm_out;
    end
    else  if(mode == 2'b10 || mode == 2'b11) begin
        if(output_function == 1'b0) begin
               out <= (counter_timer_out == target_value && counter_timer_out != 0);
        end
        else begin
            if(counter_timer_out == target_value && counter_timer_out != 0) begin
                out <= ~out;
            end
        end
    end
    else begin
        out <= 1'b0;
    end
end
PWM  pwm_inst(
    .clk_i(clk_i),
    .rstn_i(rstn_i),
    .prescale_sel(prescale_sel),
    .duty_cycle_limit(dutycycle_limit),
    .clear(clear),
    .mode(mode),
    .pwm(pwm_out),
    .counter_value(counter_value_pwm),
    .timer_running(timer_running_pwm)
);
Counter_Timer counter_timer_inst(
    .clk_i(clk_i),
    .rstn_i(rstn_i),
    .input_source(input_source),
    .trigger_sel(trigger_sel),
    .target_value(target_value),
    .clear(clear),
    .mode(mode),
    .capture_selection(capture_selection),
    .counter_value(counter_timer_out),
    .capture_value(capture_value),
    .timer_running(timer_running_counter_timer)
);
always_comb begin
    case(mode)
        2'b01:  begin  
                    counter_value = counter_value_pwm;
                end
        2'b10: begin
                    counter_value = counter_timer_out;
                end
        2'b11: begin
                    counter_value = counter_timer_out;
                end
        default: begin
                    counter_value = 10'b0;
                end
    endcase
end
endmodule