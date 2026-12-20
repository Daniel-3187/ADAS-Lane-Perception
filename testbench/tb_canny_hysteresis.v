
`timescale 1ns/1ps

module canny_hysteresis_tb;

    parameter W = 5;
    parameter H = 5;
    parameter TOTAL = W * H;

    reg clk = 0;
    reg rst = 1;
    reg [1:0] edge_class = 0;
    reg valid_in = 0;

    wire edge_out;
    wire valid_out;
    wire frame_done;

    reg expected [0:TOTAL-1];

    integer output_count = 0;
    integer errors = 0;
    integer i;

    canny_hysteresis #(
        .IMG_WIDTH(W),
        .IMG_HEIGHT(H)
    ) dut (
        .clk(clk),
        .rst(rst),
        .edge_class(edge_class),
        .valid_in(valid_in),
        .edge_out(edge_out),
        .valid_out(valid_out),
        .frame_done(frame_done)
    );

    always #5 clk = ~clk;

    // Send one pixel
    task send_pixel;
        input [1:0] pixel_class;
        begin
            @(negedge clk);
            edge_class = pixel_class;
            valid_in = 1'b1;

            @(negedge clk);
            valid_in = 1'b0;
            edge_class = 2'b00;
        end
    endtask

    // Initialize and send test frame
    initial begin

        $display("--------------------------------");
        $display("CANNY HYSTERESIS TEST");
        $display("--------------------------------");

        for (i = 0; i < TOTAL; i = i + 1)
            expected[i] = 1'b0;

        // Strong edge and connected weak-edge chain
        expected[6]  = 1'b1;
        expected[7]  = 1'b1;
        expected[8]  = 1'b1;
        expected[12] = 1'b1;
        expected[17] = 1'b1;

        repeat (3) @(negedge clk);
        rst = 0;

        // Row 0
        send_pixel(2'b00);
        send_pixel(2'b00);
        send_pixel(2'b00);
        send_pixel(2'b00);
        send_pixel(2'b00);

        // Row 1
        send_pixel(2'b00);
        send_pixel(2'b10);
        send_pixel(2'b01);
        send_pixel(2'b01);
        send_pixel(2'b00);

        // Row 2
        send_pixel(2'b00);
        send_pixel(2'b00);
        send_pixel(2'b01);
        send_pixel(2'b00);
        send_pixel(2'b00);

        // Row 3
        send_pixel(2'b00);
        send_pixel(2'b00);
        send_pixel(2'b01);
        send_pixel(2'b00);
        send_pixel(2'b00);

        // Row 4: isolated weak edge
        send_pixel(2'b00);
        send_pixel(2'b00);
        send_pixel(2'b00);
        send_pixel(2'b00);
        send_pixel(2'b01);

        // Wait for all outputs
        wait(frame_done);
        #2;

        $display("--------------------------------");
        $display("Expected pixels: %0d", TOTAL);
        $display("Actual pixels:   %0d", output_count);
        $display("Errors:          %0d", errors);

        if ((output_count == TOTAL) && (errors == 0))
            $display("ALL HYSTERESIS TESTS PASSED");
        else
            $display("HYSTERESIS TEST FAILED");

        $display("--------------------------------");

        $finish;
    end

    // Monitor output pixels
    always @(posedge clk) begin
        #1;

        if (valid_out) begin

            if (output_count < TOTAL) begin

                if (edge_out !== expected[output_count]) begin

                    $display(
                        "FAIL pixel %0d: expected=%b actual=%b",
                        output_count,
                        expected[output_count],
                        edge_out
                    );

                    errors = errors + 1;

                end
                else begin

                    $display(
                        "PASS pixel %0d: value=%b",
                        output_count,
                        edge_out
                    );

                end

                output_count = output_count + 1;

            end
            else begin

                $display("ERROR: Extra output pixel");
                errors = errors + 1;

            end

        end
    end

    // Simulation timeout
    initial begin
        #100000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
