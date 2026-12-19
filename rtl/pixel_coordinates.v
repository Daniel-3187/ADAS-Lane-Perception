module pixel_coordinates #(
    parameter IMG_WIDTH = 320,
    parameter IMG_HEIGHT = 240
)(
    input wire clk,
    input wire rst,
    input wire valid_in,

    output reg [8:0] pixel_x,
    output reg [8:0] pixel_y,
    output reg valid_out,
    output reg eol_out
);

    reg [8:0] x_count;
    reg [8:0] y_count;

    always @(posedge clk) begin
        if (rst) begin
            x_count  <= 0;
            y_count  <= 0;
            pixel_x  <= 0;
            pixel_y  <= 0;
            valid_out <= 0;
            eol_out   <= 0;
        end
        else begin
            valid_out <= valid_in;
            eol_out   <= 0;

            if (valid_in) begin
                // Output the coordinates of the current pixel
                pixel_x <= x_count;
                pixel_y <= y_count;

                if (x_count == IMG_WIDTH - 1) begin
                    x_count <= 0;
                    eol_out <= 1;

                    if (y_count == IMG_HEIGHT - 1)
                        y_count <= 0;
                    else
                        y_count <= y_count + 1'b1;
                end
                else begin
                    x_count <= x_count + 1'b1;
                end
            end
        end
    end

endmodule