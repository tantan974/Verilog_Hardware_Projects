module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);
    wire [63:0] im [9:0];
    wire [63:0] keys [9:0];
    AddRoundKey prt(.currentState(plaintext),.roundKey(secretKey),.nextState(im[0]));
    genvar i;
    generate
        for(i=0;i<10;i=i+1) begin : rk
            if(i==0) begin
                NextKey nk(.currentKey(secretKey),.nextKey(keys[i]));
            end else begin
                NextKey nk(.currentKey(keys[i-1]),.nextKey(keys[i]));
            end
            if(i==9) begin
                Round r(.currentState(im[i]),.roundKey(keys[i]),.nextState(ciphertext));
            end else begin
                Round r(.currentState(im[i]),.roundKey(keys[i]),.nextState(im[i+1]));
            end
        end
    endgenerate
endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    wire [63:0] i1;
    wire [63:0] i2;
    genvar i;
    generate
        for(i=0;i<61;i=i+4) begin : subbox
            SBox sb(.in(currentState[i+3:i]), .out(i1[i+3:i]));
        end
    endgenerate
    ShiftRows sr1(.currentState(i1),.nextState(i2));
    AddRoundKey ark1(.currentState(i2),.roundKey(roundKey),.nextState(nextState));
endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);
    assign out[3] = (in[3] & ~in[2] & ~in[1] & ~in[0]) | (~in[3] & ~in[2] & ~in[1] & in[0]) | (~in[3] & in[2] & ~in[0]) | (~in[3] & in[2] & in[1]) | (in[3] & in[2] & in[0]) | (in[3] & in[1] & in[0]);
    assign out[2] = (in[3] & ~in[2] & in[1]) | (~in[2] & in[1] & in[0]) | (~in[3] & in[2] & ~in[0]) | (~in[3] & ~in[1] & ~in[0]) | (in[3] & in[2] & ~in[1]);
    assign out[1] = (~in[2] & ~in[1]) | (~in[1] & in[0]) | (in[3] & ~in[2] & ~in[0]) | (~in[3] & in[2] & in[1] & ~in[0]);
    assign out[0] = (in[2] & ~in[0]) | (~in[3] & ~in[1] & in[0]) | (in[3] & in[2] & in[1]) | (in[3] & in[1] & ~in[0]);
endmodule

module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);
    assign nextKey[63:4]=currentKey[59:0];
    assign nextKey[3:0]=currentKey[63:60];
endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);
    assign nextState[15:0] = currentState[15:0];
    assign nextState[27:16] = currentState[31:20];
    assign nextState[31:28] = currentState[19:16];
    assign nextState[39:32] = currentState[47:40];
    assign nextState[47:40] = currentState[39:32];
    assign nextState[63:52] = currentState[59:48];
    assign nextState[51:48] = currentState[63:60];
endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    assign nextState[63:0]=currentState[63:0]^roundKey[63:0];
endmodule
