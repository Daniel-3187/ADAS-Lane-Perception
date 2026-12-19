module lane_pipeline #(
    parameter IMG_WIDTH = 320,
    parameter IMG_HEIGHT = 240
)(
    input wire clk,
    input wire rst,
    input wire [7:0] pixel_in,
    input wire valid_in,

    output wire [10:0] edge_magnitude,
    output wire [1:0] edge_direction,
    output wire edge_valid,

    output wire [7:0] roi_edge,
    output wire roi_valid
);

    wire [7:0] gaussian_pixel;
    wire gaussian_valid;
    wire gaussian_eol;

    wire [71:0] window_data;
    wire window_valid;

    wire [10:0] sobel_magnitude;
    wire [1:0] sobel_direction;
    wire sobel_valid;

    wire [8:0] edge_x;
    wire [8:0] edge_y;
    wire coordinate_valid;

    reg [10:0] magnitude_delayed;
    reg [1:0] direction_delayed;
    reg sobel_valid_delayed;

    // Gaussian filter
    gaussian_filter #(
        .IMG_WIDTH(IMG_WIDTH)
    ) gaussian_inst (
        .clk(clk),
        .rst(rst),
        .pixel_in(pixel_in),
        .valid_in(valid_in),
        .pixel_out(gaussian_pixel),
        .valid_out(gaussian_valid),
        .eol_out(gaussian_eol)
    );

    // 3x3 window generator
    window_generator #(
        .IMG_WIDTH(IMG_WIDTH-2)
    ) window_inst (
        .clk(clk),
        .rst(rst),
        .pixel_in(gaussian_pixel),
        .valid_in(gaussian_valid),
        .eol_in(gaussian_eol),
        .window_data(window_data),
        .window_valid(window_valid)
    );

    // Sobel edge detector
    sobel sobel_inst (
        .clk(clk),
        .rst(rst),
        .window_data(window_data),
        .window_valid(window_valid),
        .magnitude(sobel_magnitude),
        .direction(sobel_direction),
        .valid_out(sobel_valid)
    );

    // Delay Sobel results to align with registered coordinates
    always @(posedge clk) begin
        if (rst) begin
            magnitude_delayed <= 0;
            direction_delayed <= 0;
            sobel_valid_delayed <= 0;
        end
        else begin
            magnitude_delayed <= sobel_magnitude;
            direction_delayed <= sobel_direction;
            sobel_valid_delayed <= sobel_valid;
        end
    end

    // Coordinates for Sobel output pixels
    edge_coordinates #(
        .IMG_WIDTH(IMG_WIDTH-4),
        .IMG_HEIGHT(IMG_HEIGHT-4)
    ) coordinates_inst (
        .clk(clk),
        .rst(rst),
        .valid_in(sobel_valid),
        .pixel_x(edge_x),
        .pixel_y(edge_y),
        .valid_out(coordinate_valid)
    );

    // ROI mask
    roi_filter #(
        .IMG_WIDTH(IMG_WIDTH),
        .IMG_HEIGHT(IMG_HEIGHT)
    ) roi_inst (
        .clk(clk),
        .rst(rst),
        .pixel_in(magnitude_delayed[10:3]),
        .valid_in(sobel_valid_delayed && coordinate_valid),
        .pixel_x(edge_x),
        .pixel_y(edge_y),
        .pixel_out(roi_edge),
        .valid_out(roi_valid)
    );

    assign edge_magnitude = magnitude_delayed;
    assign edge_direction = direction_delayed;
    assign edge_valid = sobel_valid_delayed;

endmodule