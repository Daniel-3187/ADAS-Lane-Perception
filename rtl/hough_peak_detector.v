module hough_peak_detector #(
    parameter THETA_BINS = 180,
    parameter RHO_BINS = 801
)(
    input wire clk,
    input wire rst,
    input wire start,

    output wire read_enable,
    output wire [17:0] read_address,
    input wire [15:0] read_data,

    output reg busy,
    output reg done,
    output reg [7:0] peak_theta,
    output reg signed [10:0] peak_rho,
    output reg [15:0] peak_votes
);

    localparam TOTAL_BINS = THETA_BINS * RHO_BINS;

    localparam IDLE    = 2'd0;
    localparam ISSUE   = 2'd1;
    localparam CAPTURE = 2'd2;
    localparam FINISH  = 2'd3;

    reg [1:0] state;
    reg [17:0] address_count;
    reg [7:0] theta_count;
    reg [9:0] rho_count;

    assign read_enable = (state == ISSUE);
    assign read_address = address_count;

    always @(posedge clk) begin
        if (rst) begin
            state         <= IDLE;
            address_count <= 0;
            theta_count   <= 0;
            rho_count     <= 0;
            peak_theta    <= 0;
            peak_rho      <= 0;
            peak_votes    <= 0;
            busy          <= 0;
            done          <= 0;
        end
        else begin
            done <= 0;

            case (state)

                IDLE: begin
                    busy <= 0;

                    if (start) begin
                        address_count <= 0;
                        theta_count   <= 0;
                        rho_count     <= 0;
                        peak_theta    <= 0;
                        peak_rho      <= 0;
                        peak_votes    <= 0;
                        busy          <= 1;
                        state         <= ISSUE;
                    end
                end

                ISSUE: begin
                    // Request one accumulator bin.
                    // The accumulator returns its data synchronously.
                    state <= CAPTURE;
                end

                CAPTURE: begin
                    // Compare the returned accumulator value.
                    if (read_data > peak_votes) begin
                        peak_votes <= read_data;
                        peak_theta <= theta_count;
                        peak_rho   <= $signed({1'b0, rho_count}) - 11'sd400;
                    end

                    if (address_count == TOTAL_BINS - 1) begin
                        state <= FINISH;
                    end
                    else begin
                        address_count <= address_count + 1'b1;

                        if (rho_count == RHO_BINS - 1) begin
                            rho_count   <= 0;
                            theta_count <= theta_count + 1'b1;
                        end
                        else begin
                            rho_count <= rho_count + 1'b1;
                        end

                        state <= ISSUE;
                    end
                end

                FINISH: begin
                    busy  <= 0;
                    done  <= 1;
                    state <= IDLE;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule