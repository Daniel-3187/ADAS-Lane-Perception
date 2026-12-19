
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
    localparam TOP_Y       = 85;
    localparam BOTTOM_Y    = 215;

    localparam TOP_LEFT    = 105;
    localparam TOP_RIGHT   = 215;

    localparam BOTTOM_LEFT = 15;
    localparam BOTTOM_RIGHT = 305;

    reg inside_roi;

    always @(posedge clk) begin

        if (rst) begin
            pixel_out <= 0;
            valid_out <= 0;
            inside_roi <= 0;
        end

        else begin

            valid_out <= valid_in;
            pixel_out <= 0;

            if (valid_in) begin

                // Check vertical ROI limits
                if ((pixel_y >= TOP_Y) &&
                    (pixel_y <= BOTTOM_Y)) begin

                    // Check trapezoid boundaries
                    if ((pixel_x >=
                         (TOP_LEFT +
                         ((pixel_y - TOP_Y) *
                         (BOTTOM_LEFT - TOP_LEFT)) /
                         (BOTTOM_Y - TOP_Y))) &&

                        (pixel_x <=
                         (TOP_RIGHT +
                         ((pixel_y - TOP_Y) *
                         (BOTTOM_RIGHT - TOP_RIGHT)) /
                         (BOTTOM_Y - TOP_Y)))) begin

                        pixel_out <= pixel_in;

                    end

                end

            end

        end
    end

endmodule
