
module window_generator #(
    parameter IMG_WIDTH = 318
)(
    input wire clk,
    input wire rst,

    input wire [7:0] pixel_in,
    input wire valid_in,
    input wire eol_in,

    output reg [71:0] window_data,
    output reg window_valid
);

    // Two previous image rows
    reg [7:0] linebuf0 [0:IMG_WIDTH-1];
    reg [7:0] linebuf1 [0:IMG_WIDTH-1];

    // Previous two horizontal pixels for each row
    reg [7:0] top_d1, top_d2;
    reg [7:0] mid_d1, mid_d2;
    reg [7:0] bot_d1, bot_d2;

    reg [15:0] row_count;
    reg [15:0] col_count;

    // Pixels from the two line buffers
    wire [7:0] top_pixel = linebuf1[col_count];
    wire [7:0] mid_pixel = linebuf0[col_count];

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

            window_data <= 0;
            window_valid <= 0;
        end
        else begin
            window_valid <= 0;

            if (valid_in) begin

                // Update vertical line buffers
                linebuf1[col_count] <= linebuf0[col_count];
                linebuf0[col_count] <= pixel_in;

                // Emit a complete 3x3 window
                if (row_count >= 2 && col_count >= 2) begin
                    window_data <= {
                        top_d2, top_d1, top_pixel,
                        mid_d2, mid_d1, mid_pixel,
                        bot_d2, bot_d1, pixel_in
                    };

                    window_valid <= 1;
                end

                // Shift horizontal pixels
                top_d2 <= top_d1;
                top_d1 <= top_pixel;

                mid_d2 <= mid_d1;
                mid_d1 <= mid_pixel;

                bot_d2 <= bot_d1;
                bot_d1 <= pixel_in;

                // End of filtered input row
                if (eol_in) begin
                    col_count <= 0;
                    row_count <= row_count + 1;

                    // Clear horizontal taps for next row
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
