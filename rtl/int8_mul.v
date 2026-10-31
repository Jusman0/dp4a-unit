`timescale 1ns/1ps
// int8_mul: one dp4a lane; each byte is int8 or uint8 per its *_signed flag.
// Both widen to 9-bit signed (int8 sign-extends, uint8 gets a 0 on top), so one signed
// multiplier covers all four signed/unsigned mixes.
//   9b x 9b -> 18b signed. Range: -32640 (-128 * 255) .. 65025 (255 * 255)

module int8_mul (
    input  wire        [7:0]  a,
    input  wire        [7:0]  b,
    input  wire               a_signed,
    input  wire               b_signed,
    output wire signed [17:0] p
);
    wire signed [8:0] ax = {a_signed & a[7], a};
    wire signed [8:0] bx = {b_signed & b[7], b};
    assign p = ax * bx;
endmodule
