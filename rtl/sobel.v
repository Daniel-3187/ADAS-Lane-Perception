module sobel(
    input wire clk,
    input wire rst,

    input wire [71:0] window_data,
    input wire window_valid,

    output reg [10:0] magnitude,
    output reg [1:0] direction,
    output reg valid_out
);

    // Extract the 3x3 pixel window
    wire [7:0] p00 = window_data[71:64];
    wire [7:0] p01 = window_data[63:56];
    wire [7:0] p02 = window_data[55:48];

    wire [7:0] p10 = window_data[47:40];
    wire [7:0] p11 = window_data[39:32];
    wire [7:0] p12 = window_data[31:24];

    wire [7:0] p20 = window_data[23:16];
    wire [7:0] p21 = window_data[15:8];
    wire [7:0] p22 = window_data[7:0];

    // Signed gradient calculations
    reg signed [11:0] gx_calc;
    reg signed [11:0] gy_calc;

    reg [11:0] abs_gx;
    reg [11:0] abs_gy;

    reg [23:0] gy_x1000;
    reg [23:0] gx_x1000;
    reg [23:0] gy_x414;
    reg [23:0] gx_x414;

    reg [11:0] magnitude_calc;
    reg [1:0] direction_calc;

    always @(*) begin

        // Horizontal Sobel gradient (Gx)
        gx_calc =
              -$signed({4'b0000, p00})
              + $signed({4'b0000, p02})
              - ($signed({4'b0000, p10}) <<< 1)
              + ($signed({4'b0000, p12}) <<< 1)
              - $signed({4'b0000, p20})
              + $signed({4'b0000, p22});

        // Vertical Sobel gradient (Gy)
        gy_calc =
              $signed({4'b0000, p00})
              + ($signed({4'b0000, p01}) <<< 1)
              + $signed({4'b0000, p02})
              - $signed({4'b0000, p20})
              - ($signed({4'b0000, p21}) <<< 1)
              - $signed({4'b0000, p22});

        // Absolute gradient values
        if (gx_calc < 0)
            abs_gx = -gx_calc;
        else
            abs_gx = gx_calc;

        if (gy_calc < 0)
            abs_gy = -gy_calc;
        else
            abs_gy = gy_calc;

        // Approximate gradient magnitude
        magnitude_calc = abs_gx + abs_gy;

        // Direction comparison
        gy_x1000 = abs_gy * 1000;
        gx_x1000 = abs_gx * 1000;

        gy_x414 = abs_gy * 414;
        gx_x414 = abs_gx * 414;

        // Direction encoding:
        // 0 = 0 degrees
        // 1 = 45 degrees
        // 2 = 90 degrees
        // 3 = 135 degrees

        if (abs_gx == 0 && abs_gy == 0)
            direction_calc = 2'd0;

        else if (gy_x1000 < gx_x414)
            direction_calc = 2'd0;

        else if (gy_x414 > gx_x1000)
            direction_calc = 2'd2;

        else if ((gx_calc < 0) == (gy_calc < 0))
            direction_calc = 2'd1;

        else
            direction_calc = 2'd3;
    end

    // Register outputs
    always @(posedge clk) begin
        if (rst) begin
            magnitude <= 0;
            direction <= 0;
            valid_out <= 0;
        end
        else begin
            valid_out <= window_valid;

            if (window_valid) begin
                magnitude <= magnitude_calc[10:0];
                direction <= direction_calc;
            end
        end
    end

endmodule