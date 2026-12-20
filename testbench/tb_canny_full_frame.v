`timescale 1ns/1ps

module canny_full_frame_tb;

    parameter W = 316;
    parameter H = 236;
    parameter TOTAL = W * H;

    reg clk;
    reg rst;

    reg [10:0] magnitude_in;
    reg [1:0] direction_in;
    reg valid_in;

    wire edge_out;
    wire valid_out;
    wire frame_done;

    integer file;
    integer scan_result;
    integer mag;
    integer dir;
    integer i;

    integer input_count;
    integer output_count;
    integer edge_count;
    integer timeout_count;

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
            output_count = 0;
            edge_count = 0;
            frame_done_seen = 0;
        end
        else begin
            if (valid_out) begin
                output_count = output_count + 1;

                if (edge_out)
                    edge_count = edge_count + 1;
            end

            if (frame_done)
                frame_done_seen = 1;
        end
    end

    initial begin

        clk = 0;
        rst = 1;

        magnitude_in = 0;
        direction_in = 0;
        valid_in = 0;

        input_count = 0;
        output_count = 0;
        edge_count = 0;
        timeout_count = 0;
        frame_done_seen = 0;

        file = $fopen("sobel_rtl_output.txt", "r");

        if (file == 0) begin
            $display("ERROR: Cannot open Sobel input file.");
            $finish;
        end

        #20;
        rst = 0;

        $display("Starting full-frame Canny simulation...");
        $display("Image dimensions: %0d x %0d", W, H);

        for (i = 0; i < TOTAL; i = i + 1) begin

            scan_result = $fscanf(file, "%d %d\n", mag, dir);

            if (scan_result != 2) begin
                $display("ERROR: Invalid input at pixel %0d", i);
                $finish;
            end

            @(negedge clk);

            magnitude_in = mag;
            direction_in = dir;
            valid_in = 1;

            input_count = input_count + 1;

        end

        @(negedge clk);

        valid_in = 0;
        magnitude_in = 0;
        direction_in = 0;

        $fclose(file);

        $display("Input pixels loaded: %0d", input_count);
        $display("Waiting for Canny processing...");

        while (!frame_done_seen && timeout_count < 100000000) begin
            @(posedge clk);
            timeout_count = timeout_count + 1;
        end

        #20;

        $display("------------------------------------");
        $display("FULL-FRAME CANNY RESULTS");
        $display("------------------------------------");

        $display("Input pixels  : %0d", input_count);
        $display("Output pixels : %0d", output_count);
        $display("Detected edges: %0d", edge_count);
        $display("Timeout cycles: %0d", timeout_count);

        if (frame_done_seen && input_count == TOTAL &&
            output_count == TOTAL) begin
            $display("FULL-FRAME CANNY TEST PASSED");
        end
        else begin
            $display("FULL-FRAME CANNY TEST FAILED");
        end

        $finish;
    end

endmodule