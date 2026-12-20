`timescale 1ns/1ps

module tb_sobel_full_frame;

    parameter WIDTH = 318;
    parameter HEIGHT = 238;
    parameter TOTAL = WIDTH * HEIGHT;

    reg clk = 0;
    reg rst = 1;
    reg [71:0] window_data = 0;
    reg window_valid = 0;

    wire [10:0] magnitude;
    wire [1:0] direction;
    wire valid_out;

    reg [7:0] image [0:TOTAL-1];

    integer x, y;
    integer output_count = 0;
    integer output_file;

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

   always @(posedge clk) begin
    #1;
    if (!rst && valid_out) begin

        $fdisplay(output_file, "%0d %0d", magnitude, direction);

        if (output_count < 10) begin
            $display(
                "Pixel %0d | Gx=%0d | Gy=%0d | AbsGx=%0d | AbsGy=%0d | Magnitude=%0d | Direction=%0d",
                output_count,
                dut.gx_calc,
                dut.gy_calc,
                dut.abs_gx,
                dut.abs_gy,
                magnitude,
                direction
            );
        end

        output_count = output_count + 1;
    end
end

    initial begin
        $readmemh("gaussian_rtl_output.hex", image);

        output_file = $fopen("sobel_rtl_output.txt", "w");

        repeat (3) @(negedge clk);
        rst = 0;

        for (y = 0; y < HEIGHT-2; y = y+1) begin
            for (x = 0; x < WIDTH-2; x = x+1) begin

                @(negedge clk);

                window_data = {
                    image[y*WIDTH+x],
                    image[y*WIDTH+x+1],
                    image[y*WIDTH+x+2],

                    image[(y+1)*WIDTH+x],
                    image[(y+1)*WIDTH+x+1],
                    image[(y+1)*WIDTH+x+2],

                    image[(y+2)*WIDTH+x],
                    image[(y+2)*WIDTH+x+1],
                    image[(y+2)*WIDTH+x+2]
                };

                window_valid = 1;
            end
        end

        @(negedge clk);
        window_valid = 0;

        repeat (3) @(negedge clk);

        $fclose(output_file);

        $display("--------------------------------");
        $display("SOBEL FULL FRAME SIMULATION");
        $display("Input image: %0d x %0d", WIDTH, HEIGHT);
        $display("Output pixels: %0d", output_count);
        $display("Expected pixels: %0d",
                 (WIDTH-2)*(HEIGHT-2));

        if (output_count == (WIDTH-2)*(HEIGHT-2))
            $display("PASS: Sobel full frame simulation");
        else
            $display("FAIL: Sobel output count mismatch");

        $display("--------------------------------");

        $finish;
    end

endmodule