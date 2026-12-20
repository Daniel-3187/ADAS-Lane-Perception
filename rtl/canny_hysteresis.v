
`timescale 1ns/1ps

module canny_hysteresis #(
    parameter IMG_WIDTH  = 316,
    parameter IMG_HEIGHT = 236
)(
    input wire clk,
    input wire rst,

    input wire [1:0] edge_class,
    input wire valid_in,

    output reg edge_out,
    output reg valid_out,
    output reg frame_done
);

    localparam TOTAL_PIXELS = IMG_WIDTH * IMG_HEIGHT;

    localparam IDLE      = 3'd0;
    localparam CAPTURE   = 3'd1;
    localparam INIT      = 3'd2;
    localparam PROPAGATE = 3'd3;
    localparam COMMIT    = 3'd4;
    localparam FINISHED  = 3'd5;

    reg [2:0] state;

    // Frame memories
    reg [1:0] class_mem [0:TOTAL_PIXELS-1];
    reg connected [0:TOTAL_PIXELS-1];
    reg next_connected [0:TOTAL_PIXELS-1];

    integer capture_count;
    integer process_count;
    integer output_count;

    integer x, y;
    integer nx, ny;
    integer dx, dy;
    integer nidx;
    integer i;

    reg neighbor_found;
    reg new_value;
    reg changed;

    // Neighbour search
    always @(*) begin

        neighbor_found = 1'b0;
        new_value = 1'b0;

        x = 0;
        y = 0;
        nx = 0;
        ny = 0;
        nidx = 0;

        if (process_count >= 0 &&
            process_count < TOTAL_PIXELS) begin

            x = process_count % IMG_WIDTH;
            y = process_count / IMG_WIDTH;

            // Strong edges are always retained
            if (class_mem[process_count] == 2'b10) begin

                new_value = 1'b1;

            end

            // Weak edges are retained if connected
            // to an already connected neighbour
            else if (class_mem[process_count] == 2'b01) begin

                for (dy = -1; dy <= 1; dy = dy + 1) begin

                    for (dx = -1; dx <= 1; dx = dx + 1) begin

                        if ((dx != 0) || (dy != 0)) begin

                            nx = x + dx;
                            ny = y + dy;

                            if ((nx >= 0) && (nx < IMG_WIDTH) &&
                                (ny >= 0) && (ny < IMG_HEIGHT)) begin

                                nidx = ny * IMG_WIDTH + nx;

                                if (connected[nidx])
                                    neighbor_found = 1'b1;

                            end

                        end

                    end

                end

                new_value = neighbor_found;

            end

        end

    end

    // Sequential FSM
    always @(posedge clk) begin

        if (rst) begin

            state         <= IDLE;
            capture_count <= 0;
            process_count <= 0;
            output_count  <= 0;

            edge_out   <= 1'b0;
            valid_out  <= 1'b0;
            frame_done <= 1'b0;

            changed <= 1'b0;

        end

        else begin

            valid_out  <= 1'b0;
            frame_done <= 1'b0;

            case (state)

                // IDLE
                IDLE: begin

                    capture_count <= 0;
                    process_count <= 0;
                    output_count  <= 0;
                    changed       <= 1'b0;

                    if (valid_in) begin

                        class_mem[0] <= edge_class;

                        capture_count <= 1;
                        state <= CAPTURE;

                    end

                end

                // Capture complete frame
                CAPTURE: begin

                    if (valid_in) begin

                        class_mem[capture_count] <= edge_class;

                        if (capture_count == TOTAL_PIXELS-1) begin

                            process_count <= 0;
                            state <= INIT;

                        end

                        else begin

                            capture_count <= capture_count + 1;

                        end

                    end

                end

                // Initialize connectivity
                INIT: begin

                    for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin

                        if (class_mem[i] == 2'b10) begin

                            connected[i] <= 1'b1;
                            next_connected[i] <= 1'b1;

                        end

                        else begin

                            connected[i] <= 1'b0;
                            next_connected[i] <= 1'b0;

                        end

                    end

                    process_count <= 0;
                    changed <= 1'b0;

                    state <= PROPAGATE;

                end

                // Propagate connectivity
                PROPAGATE: begin

                    next_connected[process_count] <= new_value;

                    if (new_value && !connected[process_count])
                        changed <= 1'b1;

                    if (process_count == TOTAL_PIXELS-1) begin

                        process_count <= 0;
                        state <= COMMIT;

                    end

                    else begin

                        process_count <= process_count + 1;

                    end

                end

                // Commit propagation results
                COMMIT: begin

                    for (i = 0; i < TOTAL_PIXELS; i = i + 1)
                        connected[i] <= next_connected[i];

                    if (changed) begin

                        changed <= 1'b0;
                        process_count <= 0;

                        state <= PROPAGATE;

                    end

                    else begin

                        output_count <= 0;
                        state <= FINISHED;

                    end

                end

                // Output final edge image
                FINISHED: begin

                    edge_out <= connected[output_count];
                    valid_out <= 1'b1;

                    if (output_count == TOTAL_PIXELS-1) begin

                        frame_done <= 1'b1;
                        state <= IDLE;

                    end

                    else begin

                        output_count <= output_count + 1;

                    end

                end

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule