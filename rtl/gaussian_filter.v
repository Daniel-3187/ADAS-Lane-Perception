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
    reg [7:0] line_buffer_1 [0:IMG_WIDTH-1];
    reg [7:0] line_buffer_2 [0:IMG_WIDTH-1];

    // Row and column counters
    reg [15:0] row_count;
    reg [15:0] col_count;

    // Horizontal window registers
    reg [7:0] top_1, top_2;
    reg [7:0] mid_1, mid_2;
    reg [7:0] bot_1, bot_2;

    // Current 3x3 Gaussian window sum
    wire [11:0] gaussian_sum;

    assign gaussian_sum =
          {4'b0, top_1}
        + {3'b0, top_2, 1'b0}
        + {4'b0, line_buffer_2[col_count]}
        + {3'b0, mid_1, 1'b0}
        + {2'b0, mid_2, 2'b0}
        + {3'b0, line_buffer_1[col_count], 1'b0}
        + {4'b0, bot_1}
        + {3'b0, bot_2, 1'b0}
        + {4'b0, pixel_in};

    integer i;

    always @(posedge clk) begin

        if (rst) begin

            row_count <= 0;
            col_count <= 0;

            pixel_out <= 0;
            valid_out <= 0;

            top_1 <= 0;
            top_2 <= 0;

            mid_1 <= 0;
            mid_2 <= 0;

            bot_1 <= 0;
            bot_2 <= 0;

            for (i = 0; i < IMG_WIDTH; i = i + 1) begin
                line_buffer_1[i] <= 0;
                line_buffer_2[i] <= 0;
            end

        end

        else begin

            valid_out <= 0;

            if (valid_in) begin

                // Update line buffers
                line_buffer_2[col_count] <= line_buffer_1[col_count];
                line_buffer_1[col_count] <= pixel_in;

                // Generate output only for complete 3x3 windows
                if (row_count >= 2 && col_count >= 2) begin

                   if (gaussian_sum[3:0] == 4'd8) begin
    if (gaussian_sum[4])
        pixel_out <= (gaussian_sum + 12'd8) >> 4;
    else
        pixel_out <= (gaussian_sum - 12'd8) >> 4;
end
else begin
    pixel_out <= (gaussian_sum + 12'd8) >> 4;
end


                    valid_out <= 1'b1;

                end

                // Shift horizontal window registers
                top_1 <= top_2;
                top_2 <= line_buffer_2[col_count];

                mid_1 <= mid_2;
                mid_2 <= line_buffer_1[col_count];

                bot_1 <= bot_2;
                bot_2 <= pixel_in;

                // End of image row
                if (col_count == IMG_WIDTH - 1) begin

                    col_count <= 0;
                    row_count <= row_count + 1;

                    // Clear horizontal window for next row
                    top_1 <= 0;
                    top_2 <= 0;

                    mid_1 <= 0;
                    mid_2 <= 0;

                    bot_1 <= 0;
                    bot_2 <= 0;

                end

                else begin
                    col_count <= col_count + 1;
                end

            end

        end

    end

endmodule