
module canny #(
    parameter IMG_WIDTH = 316,
    parameter IMG_HEIGHT = 236,
    parameter LOW_THRESHOLD = 11'd200,
    parameter HIGH_THRESHOLD = 11'd500
)(
    input wire clk,
    input wire rst,

    // Input from Sobel
    input wire [10:0] magnitude_in,
    input wire [1:0] direction_in,
    input wire valid_in,

    // Final Canny output
    output wire edge_out,
    output wire valid_out,
    output wire frame_done
);

    // NMS signals
    wire [10:0] nms_magnitude;
    wire nms_valid;
    wire nms_frame_done;

    // Threshold signals
    wire [1:0] edge_class;
    wire threshold_valid;

    // ---------------------------------
    // Stage 1: Non-Maximum Suppression
    // ---------------------------------

    canny_nms #(
        .IMG_WIDTH(IMG_WIDTH),
        .IMG_HEIGHT(IMG_HEIGHT)
    ) nms_inst (
        .clk(clk),
        .rst(rst),

        .magnitude_in(magnitude_in),
        .direction_in(direction_in),
        .valid_in(valid_in),

        .nms_magnitude(nms_magnitude),
        .valid_out(nms_valid),
        .frame_done(nms_frame_done)
    );

    // ---------------------------------
    // Stage 2: Double Thresholding
    // ---------------------------------

    canny_threshold #(
        .LOW_THRESHOLD(LOW_THRESHOLD),
        .HIGH_THRESHOLD(HIGH_THRESHOLD)
    ) threshold_inst (
        .clk(clk),
        .rst(rst),

        .magnitude_in(nms_magnitude),
        .valid_in(nms_valid),

        .edge_class(edge_class),
        .valid_out(threshold_valid)
    );

    // ---------------------------------
    // Stage 3: Edge Tracking by Hysteresis
    // ---------------------------------

    canny_hysteresis #(
        .IMG_WIDTH(IMG_WIDTH),
        .IMG_HEIGHT(IMG_HEIGHT)
    ) hysteresis_inst (
        .clk(clk),
        .rst(rst),

        .edge_class(edge_class),
        .valid_in(threshold_valid),

        .edge_out(edge_out),
        .valid_out(valid_out),
        .frame_done(frame_done)
    );

endmodule
