module edge_coordinates #(
    parameter IMG_WIDTH = 316,
    parameter IMG_HEIGHT = 236
)(
    input wire clk,
    input wire rst,
    input wire valid_in,

    output reg [8:0] pixel_x,
    output reg [8:0] pixel_y,
    output reg valid_out
);

    reg [8:0] x_count;
    reg [8:0] y_count;

    always @(posedge clk) begin
        if (rst) begin
            x_count <= 0;
            y_count <= 0;
            pixel_x <= 0;
            pixel_y <= 0;
            valid_out <= 0;
        end
        else begin
            valid_out <= valid_in;

            if (valid_in) begin
                // Map Sobel coordinates to original image coordinates
                pixel_x <= x_count + 2;
                pixel_y <= y_count + 2;

                if (x_count == IMG_WIDTH - 1) begin
                    x_count <= 0;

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