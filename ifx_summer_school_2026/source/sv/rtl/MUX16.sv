module MUX16(
    input  logic       input1_i,
    input  logic       input2_i,
    input  logic       input3_i,
    input  logic       input4_i,
    input  logic       input5_i,
    input  logic       input6_i,
    input  logic       input7_i,
    input  logic       input8_i,
    input  logic       input9_i,
    input  logic       input10_i,
    input  logic       input11_i,
    input  logic       input12_i,
    input  logic       input13_i,
    input  logic       input14_i,
    input  logic       input15_i,
    input  logic [3:0] input_selection,
    output logic       out
);
always_comb begin
    case(input_selection)
        0:out=0;
        1:out=input1_i;
        2:out=input2_i;
        3:out=input3_i;
        4:out=input4_i;
        5:out=input5_i;
        6:out=input6_i;
        7:out=input7_i;
        8:out=input8_i;
        9:out=input9_i;
        10:out=input10_i;
        11:out=input11_i;
        12:out=input12_i;
        13:out=input13_i;
        14:out=input14_i;
        15:out=input15_i;
        default:out=0;
    endcase
end
endmodule