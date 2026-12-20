module roi_filter #(
    parameter IMG_WIDTH  = 320,
    parameter IMG_HEIGHT = 240
)(
    input wire clk,
    input wire rst,

    input wire [7:0] pixel_in,
    input wire valid_in,

    input wire [8:0] pixel_x,
    input wire [8:0] pixel_y,

    output reg [7:0] pixel_out,
    output reg valid_out
);

    // Fixed trapezoid coordinates
    localparam integer TOP_Y        = 85;
    localparam integer BOTTOM_Y     = 215;

    localparam integer TOP_LEFT     = 105;
    localparam integer TOP_RIGHT    = 215;

    localparam integer BOTTOM_LEFT  = 15;
    localparam integer BOTTOM_RIGHT = 305;

    integer left_boundary;
    integer right_boundary;
    integer y_offset;

    always @(*) begin

        y_offset = $signed({1'b0, pixel_y}) - TOP_Y;

        left_boundary = TOP_LEFT +
            (y_offset * (BOTTOM_LEFT - TOP_LEFT)) /
            (BOTTOM_Y - TOP_Y);

        right_boundary = TOP_RIGHT +
            (y_offset * (BOTTOM_RIGHT - TOP_RIGHT)) /
            (BOTTOM_Y - TOP_Y);

    end

    always @(posedge clk) begin

        if (rst) begin
            pixel_out <= 0;
            valid_out <= 0;
        end

        else begin

            valid_out <= valid_in;
            pixel_out <= 0;

            if (valid_in) begin

                if ((pixel_y >= TOP_Y) &&
                    (pixel_y <= BOTTOM_Y) &&
                    ($signed({1'b0, pixel_x}) >= left_boundary) &&
                    ($signed({1'b0, pixel_x}) <= right_boundary)) begin

                    pixel_out <= pixel_in;

                end

            end

        end

    end

endmodule
