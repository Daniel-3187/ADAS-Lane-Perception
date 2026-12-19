
module gaussian_filter #(
    parameter IMG_WIDTH = 320
)(
    input wire clk,
    input wire rst,

    input wire [7:0] pixel_in,
    input wire valid_in,

    output reg [7:0] pixel_out,
    output reg valid_out,
    output reg eol_out
);

    // Two line buffers
    reg [7:0] linebuf0 [0:IMG_WIDTH-1];
    reg [7:0] linebuf1 [0:IMG_WIDTH-1];

    // Horizontal taps for the 3 rows
    reg [7:0] top_d1, top_d2;
    reg [7:0] mid_d1, mid_d2;
    reg [7:0] bot_d1, bot_d2;

    // Pixel position
    reg [15:0] row_count;
    reg [15:0] col_count;

    // Current vertical column pixels
    wire [7:0] top_pixel = linebuf1[col_count];
    wire [7:0] mid_pixel = linebuf0[col_count];

    // 3x3 Gaussian weighted sum
    wire [11:0] gaussian_sum =
          top_d2
        + (top_d1 << 1)
        + top_pixel
        + (mid_d2 << 1)
        + (mid_d1 << 2)
        + (mid_pixel << 1)
        + bot_d2
        + (bot_d1 << 1)
        + pixel_in;

    always @(posedge clk) begin
        if (rst) begin
            row_count <= 0;
            col_count <= 0;

            top_d1 <= 0;
            top_d2 <= 0;
            mid_d1 <= 0;
            mid_d2 <= 0;
            bot_d1 <= 0;
            bot_d2 <= 0;

            pixel_out <= 0;
            valid_out <= 0;
            eol_out <= 0;
        end
        else begin
            valid_out <= 0;
            eol_out <= 0;

            if (valid_in) begin

                // Vertical line buffer update
                linebuf1[col_count] <= linebuf0[col_count];
                linebuf0[col_count] <= pixel_in;

                // Produce filtered output only when
                // a complete 3x3 window is available
                if (row_count >= 2 && col_count >= 2) begin
                    pixel_out <= gaussian_sum >> 4;
                    valid_out <= 1;

                    // Mark the final filtered pixel of each row
                    if (col_count == IMG_WIDTH-1)
                        eol_out <= 1;
                end

                // Horizontal window shift
                top_d2 <= top_d1;
                top_d1 <= top_pixel;

                mid_d2 <= mid_d1;
                mid_d1 <= mid_pixel;

                bot_d2 <= bot_d1;
                bot_d1 <= pixel_in;

                // End of input line
                if (col_count == IMG_WIDTH-1) begin
                    col_count <= 0;
                    row_count <= row_count + 1;

                    top_d1 <= 0;
                    top_d2 <= 0;
                    mid_d1 <= 0;
                    mid_d2 <= 0;
                    bot_d1 <= 0;
                    bot_d2 <= 0;
                end
                else begin
                    col_count <= col_count + 1;
                end
            end
        end
    end

endmodule
