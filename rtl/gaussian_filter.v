
module gaussian_filter #(
    parameter IMG_WIDTH = 320
)(
    input wire clk,
    input wire rst,

    input wire [7:0] pixel_in,
    input wire valid_in,

    output reg [7:0] pixel_out,
    output reg valid_out
);

    // Two line buffers
    reg [7:0] linebuf0 [0:IMG_WIDTH-1];
    reg [7:0] linebuf1 [0:IMG_WIDTH-1];

    // Horizontal taps
    reg [7:0] top_d1, top_d2;
    reg [7:0] mid_d1, mid_d2;
    reg [7:0] bot_d1, bot_d2;

    reg [15:0] row_count;
    reg [15:0] col_count;

    wire [7:0] top_pixel = linebuf1[col_count];
    wire [7:0] mid_pixel = linebuf0[col_count];

    wire [11:0] gaussian_sum =
          {4'b0, top_d2}
        + {3'b0, top_d1, 1'b0}
        + {4'b0, top_pixel}
        + {3'b0, mid_d2, 1'b0}
        + {2'b0, mid_d1, 2'b0}
        + {3'b0, mid_pixel, 1'b0}
        + {4'b0, bot_d2}
        + {3'b0, bot_d1, 1'b0}
        + {4'b0, pixel_in};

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
        end
        else begin
            valid_out <= 0;

            if (valid_in) begin
                linebuf1[col_count] <= linebuf0[col_count];
                linebuf0[col_count] <= pixel_in;

                if (row_count >= 2 && col_count >= 2) begin
                    pixel_out <= gaussian_sum >> 4;
                    valid_out <= 1;
                end

                top_d2 <= top_d1;
                top_d1 <= top_pixel;

                mid_d2 <= mid_d1;
                mid_d1 <= mid_pixel;

                bot_d2 <= bot_d1;
                bot_d1 <= pixel_in;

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
