`timescale 1ns/1ps

module roi_filter_tb;

    reg clk = 0;
    reg rst = 1;

    reg [7:0] pixel_in = 0;
    reg valid_in = 0;

    reg [8:0] pixel_x = 0;
    reg [8:0] pixel_y = 0;

    wire [7:0] pixel_out;
    wire valid_out;

    integer pass_count = 0;
    integer fail_count = 0;

    roi_filter #(
        .IMG_WIDTH(320),
        .IMG_HEIGHT(240)
    ) dut (
        .clk(clk),
        .rst(rst),
        .pixel_in(pixel_in),
        .valid_in(valid_in),
        .pixel_x(pixel_x),
        .pixel_y(pixel_y),
        .pixel_out(pixel_out),
        .valid_out(valid_out)
    );

    always #5 clk = ~clk;

    task check_pixel;
        input [8:0] x;
        input [8:0] y;
        input [7:0] expected;
        begin
            @(negedge clk);
            pixel_x = x;
            pixel_y = y;
            pixel_in = 8'd100;
            valid_in = 1;

            @(posedge clk);
            #1;

            if (pixel_out === expected) begin
                $display(
                    "PASS: x=%0d y=%0d output=%0d",
                    x, y, pixel_out
                );
                pass_count = pass_count + 1;
            end
            else begin
                $display(
                    "FAIL: x=%0d y=%0d expected=%0d actual=%0d",
                    x, y, expected, pixel_out
                );
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $display("Starting ROI filter test");

        rst = 1;
        repeat(3) @(negedge clk);
        rst = 0;

        // Inside ROI
        check_pixel(160, 150, 100);

        // Outside left boundary
        check_pixel(10, 150, 0);

        // Above ROI
        check_pixel(160, 50, 0);

        // Below ROI
        check_pixel(160, 220, 0);

        // Inside near bottom
        check_pixel(160, 200, 100);

        // Outside right boundary
        check_pixel(310, 150, 0);

        @(negedge clk);
        valid_in = 0;

        $display("--------------------------------");
        $display("Passed = %0d", pass_count);
        $display("Failed = %0d", fail_count);
        $display("--------------------------------");

        $finish;
    end

endmodule
