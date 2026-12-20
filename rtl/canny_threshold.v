module canny_threshold #(
    parameter LOW_THRESHOLD  = 11'd200,
    parameter HIGH_THRESHOLD = 11'd500
)(
    input wire clk,
    input wire rst,

    input wire [10:0] magnitude_in,
    input wire valid_in,

    output reg [1:0] edge_class,
    output reg valid_out
);

    always @(posedge clk) begin
        if (rst) begin
            edge_class <= 2'd0;
            valid_out  <= 1'b0;
        end
        else begin
            valid_out <= valid_in;

            if (valid_in) begin
                if (magnitude_in >= HIGH_THRESHOLD)
                    edge_class <= 2'd2;  // Strong edge

                else if (magnitude_in >= LOW_THRESHOLD)
                    edge_class <= 2'd1;  // Weak edge

                else
                    edge_class <= 2'd0;  // Non-edge
            end
        end
    end

endmodule
