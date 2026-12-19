
module lane_pipeline #(
    parameter IMG_WIDTH = 320
)(
    input wire clk,
    input wire rst,

    input wire [7:0] pixel_in,
    input wire valid_in,

    output wire [10:0] edge_magnitude,
    output wire [1:0] edge_direction,
    output wire edge_valid
);

    // Gaussian filter outputs
    wire [7:0] gaussian_pixel;
    wire gaussian_valid;
    wire gaussian_eol;

    // Window generator outputs
    wire [71:0] window_data;
    wire window_valid;

    // Stage 1: Gaussian filter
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

    // Stage 2: 3x3 window generator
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

    // Stage 3: Sobel edge detector
    sobel sobel_inst (
        .clk(clk),
        .rst(rst),
        .window_data(window_data),
        .window_valid(window_valid),
        .magnitude(edge_magnitude),
        .direction(edge_direction),
        .valid_out(edge_valid)
    );

endmodule
