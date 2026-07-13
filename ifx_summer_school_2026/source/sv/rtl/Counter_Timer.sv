module Counter_Timer(
    input  logic  clk_i,
    input  logic  rstn_i,
    input  logic  input_source,
    input  logic  [1:0] trigger_sel,
    input  logic  [9:0] target_value,
    input  logic        clear,
    input  logic  [1:0] mode,
    input  logic  [1:0] capture_selection,
    output logic  [9:0] counter_value,
    output logic  [9:0] capture_value,
    output logic        timer_running
);
logic Q,rise_event,fall_event;
always_ff @(posedge clk_i or negedge rstn_i) begin
    if (!rstn_i) begin
        Q<= 1'b0;
    end
    else begin
        Q<=input_source;
    end
end
assign rise_event = input_source & ~Q;
assign fall_event = ~input_source & Q;
logic event_syg;
always_comb begin
    case(trigger_sel)
        2'b00: event_syg = rise_event;
        2'b01: event_syg = fall_event;
        2'b10: event_syg = rise_event || fall_event;
        default: event_syg = 2'b00;
    endcase
end
always_ff @(posedge clk_i or negedge rstn_i) begin
    if (!rstn_i) begin
        counter_value <= 10'b0;
    end
    else if(clear)begin
        counter_value<=0;
    end
    else if(mode == 2'b10) begin
        if (event_syg) begin
            if (counter_value == target_value) begin 
                counter_value <= 10'b0;
            end 
            else begin
                counter_value <= counter_value + 1;
            end
        end
    end
    else if(mode == 2'b11) begin
        if (event_syg) begin
            counter_value <= 10'd1; 
        end
        else if (counter_value != 0) begin
            if (counter_value == target_value) begin
                counter_value <= 0; 
            end 
            else begin
                counter_value <= counter_value + 1;
            end
        end
    end
    else begin
        counter_value <= 10'b0;
    end
end
assign timer_running = (counter_value != 0);
logic event_capture;
always_comb begin
    case(capture_selection)
        2'b00: event_capture = rise_event;
        2'b01: event_capture = fall_event;
        2'b10: event_capture = rise_event || fall_event;
        default: event_capture = 2'b00;
    endcase
end
always_ff @(posedge clk_i or negedge rstn_i) begin
    if (!rstn_i) begin
        capture_value <= 10'b0;
    end 
    else if(event_capture) begin
        capture_value <= counter_value;
    end
end
endmodule