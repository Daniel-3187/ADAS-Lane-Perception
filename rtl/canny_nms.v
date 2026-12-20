`timescale 1ns/1ps

module canny_nms #(
    parameter IMG_WIDTH  = 316,
    parameter IMG_HEIGHT = 236
)(
    input wire clk,
    input wire rst,

    input wire [10:0] magnitude_in,
    input wire [1:0] direction_in,
    input wire valid_in,

    output reg [10:0] nms_magnitude,
    output reg valid_out,
    output reg frame_done
);

    localparam TOTAL_PIXELS = IMG_WIDTH * IMG_HEIGHT;

    localparam IDLE    = 2'd0;
    localparam CAPTURE = 2'd1;
    localparam PROCESS = 2'd2;

    reg [1:0] state;

    // Full-frame storage
    reg [10:0] magnitude_mem [0:TOTAL_PIXELS-1];
    reg [1:0] direction_mem [0:TOTAL_PIXELS-1];

    integer capture_count;
    integer process_count;

    integer x, y;
    integer idx1, idx2;

    reg [10:0] center;
    reg [10:0] neighbor1;
    reg [10:0] neighbor2;

    reg keep_pixel;

    // ------------------------------------------
    // NMS neighbour selection and comparison
    // ------------------------------------------

    always @(*) begin

        center = 0;
        neighbor1 = 0;
        neighbor2 = 0;
        keep_pixel = 0;

        x = 0;
        y = 0;
        idx1 = 0;
        idx2 = 0;

        if (process_count >= 0 &&
            process_count < TOTAL_PIXELS) begin

            x = process_count % IMG_WIDTH;
            y = process_count / IMG_WIDTH;

            center = magnitude_mem[process_count];

            // Direction 0: Left and Right
            if (direction_mem[process_count] == 2'd0) begin

                if (x > 0 && x < IMG_WIDTH-1) begin

                    idx1 = process_count - 1;
                    idx2 = process_count + 1;

                    neighbor1 = magnitude_mem[idx1];
                    neighbor2 = magnitude_mem[idx2];

                    if (center >= neighbor1 &&
                        center >= neighbor2 &&
                        center != 0)
                        keep_pixel = 1'b1;

                end

            end

            // Direction 1: Top-left and Bottom-right
            else if (direction_mem[process_count] == 2'd1) begin

                if (x > 0 && x < IMG_WIDTH-1 &&
                    y > 0 && y < IMG_HEIGHT-1) begin

                    idx1 = process_count - IMG_WIDTH - 1;
                    idx2 = process_count + IMG_WIDTH + 1;

                    neighbor1 = magnitude_mem[idx1];
                    neighbor2 = magnitude_mem[idx2];

                    if (center >= neighbor1 &&
                        center >= neighbor2 &&
                        center != 0)
                        keep_pixel = 1'b1;

                end

            end

            // Direction 2: Top and Bottom
            else if (direction_mem[process_count] == 2'd2) begin

                if (y > 0 && y < IMG_HEIGHT-1) begin

                    idx1 = process_count - IMG_WIDTH;
                    idx2 = process_count + IMG_WIDTH;

                    neighbor1 = magnitude_mem[idx1];
                    neighbor2 = magnitude_mem[idx2];

                    if (center >= neighbor1 &&
                        center >= neighbor2 &&
                        center != 0)
                        keep_pixel = 1'b1;

                end

            end

            // Direction 3: Top-right and Bottom-left
            else if (direction_mem[process_count] == 2'd3) begin

                if (x > 0 && x < IMG_WIDTH-1 &&
                    y > 0 && y < IMG_HEIGHT-1) begin

                    idx1 = process_count - IMG_WIDTH + 1;
                    idx2 = process_count + IMG_WIDTH - 1;

                    neighbor1 = magnitude_mem[idx1];
                    neighbor2 = magnitude_mem[idx2];

                    if (center >= neighbor1 &&
                        center >= neighbor2 &&
                        center != 0)
                        keep_pixel = 1'b1;

                end

            end

        end

    end

    // ------------------------------------------
    // Sequential FSM
    // ------------------------------------------

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            capture_count <= 0;
            process_count <= 0;

            nms_magnitude <= 0;
            valid_out <= 0;
            frame_done <= 0;

        end

        else begin

            valid_out <= 0;
            frame_done <= 0;

            case (state)

                // IDLE
                IDLE: begin

                    capture_count <= 0;
                    process_count <= 0;

                    if (valid_in) begin

                        magnitude_mem[0] <= magnitude_in;
                        direction_mem[0] <= direction_in;

                        capture_count <= 1;
                        state <= CAPTURE;

                    end

                end

                // Capture complete frame
                CAPTURE: begin

                    if (valid_in) begin

                        magnitude_mem[capture_count] <= magnitude_in;
                        direction_mem[capture_count] <= direction_in;

                        if (capture_count == TOTAL_PIXELS-1) begin

                            process_count <= 0;
                            state <= PROCESS;

                        end

                        else begin

                            capture_count <= capture_count + 1;

                        end

                    end

                end

                // Process pixels using NMS
                PROCESS: begin

                    nms_magnitude <= keep_pixel ? center : 11'd0;

                    valid_out <= 1'b1;

                    if (process_count == TOTAL_PIXELS-1) begin

                        frame_done <= 1'b1;
                        state <= IDLE;

                    end

                    else begin

                        process_count <= process_count + 1;

                    end

                end

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule