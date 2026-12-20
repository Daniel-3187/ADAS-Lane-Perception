
`timescale 1ns/1ps

module canny_tb;

    parameter W = 8;
    parameter H = 6;
    parameter TOTAL = W * H;

    reg clk;
    reg rst;

    reg [10:0] magnitude_in;
    reg [1:0] direction_in;
    reg valid_in;

    wire edge_out;
    wire valid_out;
    wire frame_done;

    integer i;
    integer output_count;
    integer errors;

    reg [7:0] expected [0:TOTAL-1];
    reg frame_done_seen;

    canny #(
        .IMG_WIDTH(W),
        .IMG_HEIGHT(H),
        .LOW_THRESHOLD(11'd200),
        .HIGH_THRESHOLD(11'd500)
    ) dut (
        .clk(clk),
        .rst(rst),
        .magnitude_in(magnitude_in),
        .direction_in(direction_in),
        .valid_in(valid_in),
        .edge_out(edge_out),
        .valid_out(valid_out),
        .frame_done(frame_done)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (rst) begin
            output_count <= 0;
            frame_done_seen <= 0;
        end else begin
            if (valid_out) begin
                if (output_count < TOTAL) begin
                    if (edge_out !== expected[output_count])
                        errors <= errors + 1;

                    output_count <= output_count + 1;
                end
            end

            if (frame_done)
                frame_done_seen <= 1;
        end
    end

    initial begin

        clk = 0;
        rst = 1;

        magnitude_in = 0;
        direction_in = 0;
        valid_in = 0;

        output_count = 0;
        errors = 0;
        frame_done_seen = 0;

        for (i = 0; i < TOTAL; i = i + 1)
            expected[i] = 0;

        // Strong edge
        expected[18] = 1;

        // Weak edge connected to strong edge
        expected[26] = 1;

        #20;
        rst = 0;

        // Send image pixels
        for (i = 0; i < TOTAL; i = i + 1) begin

            @(negedge clk);

            magnitude_in = 0;
            direction_in = 0;
            valid_in = 1;

            if (i == 18)
                magnitude_in = 700;

            if (i == 26)
                magnitude_in = 350;

        end

        @(negedge clk);
        valid_in = 0;
        magnitude_in = 0;

        // Wait for processing
        wait(frame_done_seen == 1);

        #20;

        $display("--------------------------------");
        $display("CANNY PIPELINE TEST RESULTS");
        $display("--------------------------------");

        $display("Expected pixels: %0d", TOTAL);
        $display("Actual pixels:   %0d", output_count);
        $display("Errors:          %0d", errors);

        if (output_count == TOTAL && errors == 0)
            $display("CANNY PIPELINE TEST PASSED");
        else
            $display("CANNY PIPELINE TEST FAILED");

        $finish;

    end

    initial begin
        #1000000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
