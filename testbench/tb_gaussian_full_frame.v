`timescale 1ns/1ps

module tb_gaussian_full_frame;

    parameter IMG_WIDTH  = 320;
    parameter IMG_HEIGHT = 240;
    parameter TOTAL_PIXELS = IMG_WIDTH * IMG_HEIGHT;

    reg clk;
    reg rst;
    reg [7:0] pixel_in;
    reg valid_in;

    wire [7:0] pixel_out;
    wire valid_out;

    reg [7:0] image [0:TOTAL_PIXELS-1];

    integer i;
    integer output_count;
    integer output_file;

    gaussian_filter #(
        .IMG_WIDTH(IMG_WIDTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .pixel_in(pixel_in),
        .valid_in(valid_in),
        .pixel_out(pixel_out),
        .valid_out(valid_out)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    // Capture Gaussian output pixels
    always @(posedge clk) begin
        #1;

        if (!rst && valid_out) begin
            $fdisplay(output_file, "%02x", pixel_out);
            output_count = output_count + 1;
        end
    end

    initial begin

        clk = 0;
        rst = 1;
        pixel_in = 0;
        valid_in = 0;
        output_count = 0;

        // Read original image pixels
        $readmemh("frame_00.hex", image);

        // Create output file
        output_file = $fopen("gaussian_rtl_output.hex", "w");

        if (output_file == 0) begin
            $display("ERROR: Cannot create output file");
            $finish;
        end

        // Reset
        repeat (3) @(negedge clk);
        rst = 0;

        // Feed all 76800 pixels
        for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin
            @(negedge clk);
            pixel_in = image[i];
            valid_in = 1;
        end

        // Stop input
        @(negedge clk);
        valid_in = 0;
        pixel_in = 0;

        // Allow pipeline to finish
        repeat (5) @(negedge clk);

        $fclose(output_file);

        $display("--------------------------------");
        $display("GAUSSIAN FULL FRAME SIMULATION");
        $display("Input pixels  : %0d", TOTAL_PIXELS);
        $display("Output pixels : %0d", output_count);
        $display("Expected      : %0d",
                 (IMG_WIDTH-2)*(IMG_HEIGHT-2));

        if (output_count == (IMG_WIDTH-2)*(IMG_HEIGHT-2))
            $display("PASS: Full frame Gaussian simulation");
        else
            $display("FAIL: Output pixel count mismatch");

        $display("--------------------------------");

        $finish;
    end

endmodule