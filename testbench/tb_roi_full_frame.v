module tb_roi_full_frame;

    parameter WIDTH = 320;
    parameter HEIGHT = 240;

    reg clk = 0;
    reg rst = 1;

    reg [7:0] pixel_in;
    reg valid_in;
    reg [8:0] pixel_x;
    reg [8:0] pixel_y;

    wire [7:0] pixel_out;
    wire valid_out;

    reg [7:0] image [0:76799];

    integer i;
    integer output_count;
    integer outfile;

    roi_filter dut (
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

    initial begin

        $readmemh("roi_input.hex", image);

        outfile = $fopen("roi_rtl_output.hex", "w");

        output_count = 0;

        #20;
        rst = 0;

        for (i = 0; i < WIDTH*HEIGHT; i = i + 1) begin

            @(negedge clk);

            pixel_in = image[i];
            pixel_x = i % WIDTH;
            pixel_y = i / WIDTH;
            valid_in = 1;

            @(posedge clk);
            #1;

            if (valid_out) begin
                $fdisplay(outfile, "%02x", pixel_out);
                output_count = output_count + 1;
            end

        end

        @(negedge clk);
        valid_in = 0;

        $fclose(outfile);

        $display("--------------------------------");
        $display("ROI FULL FRAME SIMULATION");
        $display("Input pixels  : %0d", WIDTH*HEIGHT);
        $display("Output pixels : %0d", output_count);

        if (output_count == WIDTH*HEIGHT)
            $display("PASS: ROI full frame simulation");
        else
            $display("FAIL: Output pixel count mismatch");

        $display("--------------------------------");

        $finish;

    end

endmodule
