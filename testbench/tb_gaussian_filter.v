`timescale 1ns/1ps

module gaussian_filter_tb;

    reg clk;
    reg rst;
    reg [7:0] pixel_in;
    reg valid_in;

    wire [7:0] pixel_out;
    wire valid_out;

    integer i;
    integer output_count;

    reg [7:0] image [0:15];
    reg [7:0] expected [0:3];

    gaussian_filter #(
        .IMG_WIDTH(4)
    ) dut (
        .clk(clk),
        .rst(rst),
        .pixel_in(pixel_in),
        .valid_in(valid_in),
        .pixel_out(pixel_out),
        .valid_out(valid_out)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (!rst && valid_out) begin
            $display("Output %0d = %0d", output_count, pixel_out);

            if (pixel_out !== expected[output_count]) begin
                $display("FAIL: Expected %0d, got %0d",
                         expected[output_count], pixel_out);
                $finish;
            end

            output_count = output_count + 1;
        end
    end

    initial begin

        clk = 0;
        rst = 1;
        pixel_in = 0;
        valid_in = 0;
        output_count = 0;

        image[0] = 10;
        image[1] = 20;
        image[2] = 30;
        image[3] = 40;

        image[4] = 50;
        image[5] = 60;
        image[6] = 70;
        image[7] = 80;

        image[8] = 90;
        image[9] = 100;
        image[10] = 110;
        image[11] = 120;

        image[12] = 130;
        image[13] = 140;
        image[14] = 150;
        image[15] = 160;

        expected[0] = 60;
        expected[1] = 70;
        expected[2] = 100;
        expected[3] = 110;

        $display("Starting Gaussian test");

        repeat (3) @(negedge clk);
        rst = 0;

        for (i = 0; i < 16; i = i + 1) begin
            @(negedge clk);
            pixel_in = image[i];
            valid_in = 1;
        end

        @(negedge clk);
        valid_in = 0;
        pixel_in = 0;

        repeat (5) @(negedge clk);

        if (output_count == 4)
            $display("PASS: Gaussian test successful");
        else
            $display("FAIL: Expected 4 outputs, got %0d",
                     output_count);

        $finish;
    end

endmodule