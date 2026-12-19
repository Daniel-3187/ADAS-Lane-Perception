
`timescale 1ns/1ps

module sobel_tb;

    reg clk = 0;
    reg rst = 1;

    reg [71:0] window_data = 0;
    reg window_valid = 0;

    wire [10:0] magnitude;
    wire [1:0] direction;
    wire valid_out;

    integer errors = 0;

    sobel dut (
        .clk(clk),
        .rst(rst),
        .window_data(window_data),
        .window_valid(window_valid),
        .magnitude(magnitude),
        .direction(direction),
        .valid_out(valid_out)
    );

    always #5 clk = ~clk;

    task test_window;
        input [71:0] test_data;
        input [10:0] expected_magnitude;
        input [1:0] expected_direction;
        input [8*24-1:0] test_name;
        begin
            @(negedge clk);
            window_data = test_data;
            window_valid = 1;

            @(negedge clk);
            window_valid = 0;

            #1;

            if (valid_out !== 1'b1) begin
                $display("FAIL: %0s - valid_out not asserted", test_name);
                errors = errors + 1;
            end
            else if (magnitude !== expected_magnitude ||
                     direction !== expected_direction) begin
                $display("FAIL: %0s", test_name);
                $display("Expected magnitude=%0d direction=%0d",
                         expected_magnitude, expected_direction);
                $display("Actual   magnitude=%0d direction=%0d",
                         magnitude, direction);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s | Magnitude=%0d Direction=%0d",
                         test_name, magnitude, direction);
            end
        end
    endtask

    initial begin

        repeat (3) @(negedge clk);
        rst = 0;

        // Test 1: Vertical intensity edge
        // Gx = 1020, Gy = 0
        test_window({
            8'd0, 8'd0, 8'd255,
            8'd0, 8'd0, 8'd255,
            8'd0, 8'd0, 8'd255
        }, 11'd1020, 2'd0, "Vertical edge");

        // Test 2: Horizontal intensity edge
        // Gx = 0, Gy = -1020
        test_window({
            8'd0, 8'd0, 8'd0,
            8'd0, 8'd0, 8'd0,
            8'd255, 8'd255, 8'd255
        }, 11'd1020, 2'd2, "Horizontal edge");

        // Test 3: Uniform image
        test_window({
            8'd100, 8'd100, 8'd100,
            8'd100, 8'd100, 8'd100,
            8'd100, 8'd100, 8'd100
        }, 11'd0, 2'd0, "Uniform image");

        // Test 4: Diagonal edge
        test_window({
            8'd0, 8'd0, 8'd255,
            8'd0, 8'd255, 8'd255,
            8'd255, 8'd255, 8'd255
        }, 11'd1530, 2'd3, "Diagonal edge");

        repeat (2) @(negedge clk);

        if (errors == 0)
            $display("\nALL SOBEL TESTS PASSED");
        else
            $display("\nSOBEL TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
