`timescale 1ns/1ps

module canny_nms_tb;

    parameter W = 8;
    parameter H = 6;
    parameter TOTAL = W * H;

    reg clk = 0;
    reg rst = 1;

    reg [10:0] magnitude_in = 0;
    reg [1:0] direction_in = 0;
    reg valid_in = 0;

    wire [10:0] nms_magnitude;
    wire valid_out;
    wire frame_done;

    reg [10:0] image_mag [0:TOTAL-1];
    reg [1:0] image_dir [0:TOTAL-1];
    reg [10:0] expected [0:TOTAL-1];

    integer output_count = 0;
    integer errors = 0;
    integer i;

    reg frame_done_seen = 0;

    canny_nms #(
        .IMG_WIDTH(W),
        .IMG_HEIGHT(H)
    ) dut (
        .clk(clk),
        .rst(rst),
        .magnitude_in(magnitude_in),
        .direction_in(direction_in),
        .valid_in(valid_in),
        .nms_magnitude(nms_magnitude),
        .valid_out(valid_out),
        .frame_done(frame_done)
    );

    always #5 clk = ~clk;

    task send_pixel;
        input [10:0] mag;
        input [1:0] dir;
        begin
            @(negedge clk);
            magnitude_in = mag;
            direction_in = dir;
            valid_in = 1;

            @(negedge clk);
            valid_in = 0;
        end
    endtask

    initial begin

        $display("--------------------------------------");
        $display(" CANNY NMS FOUR-DIRECTION TEST");
        $display("--------------------------------------");

        // Initialize image
        for (i = 0; i < TOTAL; i = i + 1) begin
            image_mag[i] = 0;
            image_dir[i] = 0;
            expected[i] = 0;
        end

        // --------------------------------
        // Direction 0: Horizontal
        // Center: (2,1)
        // --------------------------------

        image_mag[1*W+1] = 300;
        image_mag[1*W+2] = 700;
        image_mag[1*W+3] = 200;

        image_dir[1*W+1] = 0;
        image_dir[1*W+2] = 0;
        image_dir[1*W+3] = 0;

        expected[1*W+2] = 700;

        // --------------------------------
        // Direction 1: Main diagonal
        // Center: (5,1)
        // --------------------------------

        image_mag[0*W+4] = 300;
        image_mag[1*W+5] = 700;
        image_mag[2*W+6] = 200;

        image_dir[0*W+4] = 1;
        image_dir[1*W+5] = 1;
        image_dir[2*W+6] = 1;

        expected[1*W+5] = 700;

        // --------------------------------
        // Direction 2: Vertical
        // Center: (2,4)
        // --------------------------------

        image_mag[3*W+2] = 300;
        image_mag[4*W+2] = 700;
        image_mag[5*W+2] = 200;

        image_dir[3*W+2] = 2;
        image_dir[4*W+2] = 2;
        image_dir[5*W+2] = 2;

        expected[4*W+2] = 700;

        // --------------------------------
        // Direction 3: Opposite diagonal
        // Center: (5,4)
        // --------------------------------

        image_mag[3*W+6] = 300;
        image_mag[4*W+5] = 700;
        image_mag[5*W+4] = 200;

        image_dir[3*W+6] = 3;
        image_dir[4*W+5] = 3;
        image_dir[5*W+4] = 3;

        expected[4*W+5] = 700;

        // Release reset
        repeat (3) @(negedge clk);
        rst = 0;

        $display("Sending test image...");

        // Send complete image
        for (i = 0; i < TOTAL; i = i + 1)
            send_pixel(image_mag[i], image_dir[i]);

        $display("Input transmission complete.");

        wait(frame_done_seen == 1'b1);

        #2;

        $display("--------------------------------------");
        $display("Expected pixels: %0d", TOTAL);
        $display("Actual pixels:   %0d", output_count);
        $display("Errors:          %0d", errors);

        if (output_count == TOTAL && errors == 0)
            $display("ALL FOUR NMS DIRECTIONS PASSED");
        else
            $display("NMS FOUR-DIRECTION TEST FAILED");

        $display("--------------------------------------");

        $finish;

    end

    // Output monitor
    always @(posedge clk) begin
        #1;

        if (frame_done)
            frame_done_seen = 1;

        if (valid_out) begin

            if (output_count < TOTAL) begin

                if (nms_magnitude !== expected[output_count]) begin

                    $display(
                        "FAIL pixel %0d: expected=%0d actual=%0d",
                        output_count,
                        expected[output_count],
                        nms_magnitude
                    );

                    errors = errors + 1;

                end

                output_count = output_count + 1;

            end
            else begin
                errors = errors + 1;
                $display("ERROR: Extra output pixel");
            end

        end

    end

    // Timeout
    initial begin
        #200000;

        if (!frame_done_seen) begin
            $display("ERROR: NMS simulation timeout");
            $finish;
        end
    end

endmodule