module PWM (
    input  logic        clk_i,
    input  logic        rstn_i,
    input  logic [1:0]  prescale_sel,
    input  logic [9:0]  duty_cycle_limit,
    input  logic        clear,
    input  logic [1:0]  mode,
    output logic        pwm,
    output logic [9:0]  counter_value,
    output logic        timer_running
);
logic [9:0] limit_f1;
localparam [9:0] limit_f2 =1024;
//mux4
always_comb begin
    case(prescale_sel)
        0: limit_f1 = 10'd392;
        1: limit_f1 = 10'd196;
        2: limit_f1 = 10'd122;
        3: limit_f1 = 10'd98;
        default: limit_f1 = 10'd392;
    endcase
end

logic [9:0] out;
logic counter_reached;
//prescaler counter
always_ff @(posedge clk_i or negedge rstn_i) begin
    if (!rstn_i) begin
        out<= 10'b0;
    end
    else if (mode != 2'b01) begin
        out <= 10'b0; 
    end
    else begin
        if(counter_reached)begin
            out<=0;
        end
        else begin
            out<=out+1;
        end
    end
end
assign counter_reached = (out==limit_f1);
logic [9:0] outreg;
//pwm counter
always_ff @(posedge clk_i or negedge rstn_i) begin
    if (!rstn_i) begin
        outreg <= 10'b0;
    end
    else if(clear)begin
        outreg<=0;
    end else if(mode!=2'b01)begin
            outreg <= 10'b0;
        end
        else if(counter_reached) begin
            if (outreg == limit_f2 - 1) begin 
                outreg <= 10'b0;
            end 
            else begin
                outreg <= outreg + 1'b1;
            end
        end
end
assign counter_value = outreg;
assign timer_running = (outreg != 10'b0);
assign pwm = (outreg<duty_cycle_limit);
endmodule
