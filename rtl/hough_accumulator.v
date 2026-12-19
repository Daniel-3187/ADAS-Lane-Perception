module hough_accumulator #(
    parameter IMG_WIDTH = 320,
    parameter IMG_HEIGHT = 240,
    parameter THETA_BINS = 180,
    parameter RHO_BINS = 801
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  edge_pixel,
    input  wire [8:0]  pixel_x,
    input  wire [8:0]  pixel_y,
    input  wire        valid_in,
    output wire        ready,
    output reg         busy,
    output reg         done,
    input  wire        read_enable,
    input  wire [17:0] read_address,
    output reg  [15:0] read_data
);

    reg [15:0] accumulator [0:(THETA_BINS * RHO_BINS)-1];

    reg [8:0] held_x, held_y;
    reg [7:0] theta_count;

    reg [19:0] trig_value;
    reg signed [9:0] cos_value, sin_value;
    reg signed [9:0] x_signed, y_signed;
    reg signed [19:0] x_product, y_product;
    reg signed [20:0] rho_sum, rho_value;

    integer rho_index;
    integer accumulator_address;
    integer init_i;

    assign ready = ~busy;

    function [19:0] trig_lookup;
        input [7:0] angle_index;
        begin
            case (angle_index)
                8'd0: trig_lookup = 20'h00300;
                8'd1: trig_lookup = 20'h01300;
                8'd2: trig_lookup = 20'h02700;
                8'd3: trig_lookup = 20'h03700;
                8'd4: trig_lookup = 20'h04B01;
                8'd5: trig_lookup = 20'h05B01;
                8'd6: trig_lookup = 20'h06F01;
                8'd7: trig_lookup = 20'h07F02;
                8'd8: trig_lookup = 20'h09302;
                8'd9: trig_lookup = 20'h0A303;
                8'd10: trig_lookup = 20'h0B304;
                8'd11: trig_lookup = 20'h0C705;
                8'd12: trig_lookup = 20'h0D706;
                8'd13: trig_lookup = 20'h0EB07;
                8'd14: trig_lookup = 20'h0FB08;
                8'd15: trig_lookup = 20'h10B09;
                8'd16: trig_lookup = 20'h11F0A;
                8'd17: trig_lookup = 20'h12F0B;
                8'd18: trig_lookup = 20'h13F0D;
                8'd19: trig_lookup = 20'h14F0E;
                8'd20: trig_lookup = 20'h1630F;
                8'd21: trig_lookup = 20'h17311;
                8'd22: trig_lookup = 20'h18313;
                8'd23: trig_lookup = 20'h19314;
                8'd24: trig_lookup = 20'h1A316;
                8'd25: trig_lookup = 20'h1B318;
                8'd26: trig_lookup = 20'h1C31A;
                8'd27: trig_lookup = 20'h1D31C;
                8'd28: trig_lookup = 20'h1E31E;
                8'd29: trig_lookup = 20'h1F320;
                8'd30: trig_lookup = 20'h20322;
                8'd31: trig_lookup = 20'h21325;
                8'd32: trig_lookup = 20'h22327;
                8'd33: trig_lookup = 20'h22F29;
                8'd34: trig_lookup = 20'h23F2C;
                8'd35: trig_lookup = 20'h24F2E;
                8'd36: trig_lookup = 20'h25B31;
                8'd37: trig_lookup = 20'h26B34;
                8'd38: trig_lookup = 20'h27B36;
                8'd39: trig_lookup = 20'h28739;
                8'd40: trig_lookup = 20'h2973C;
                8'd41: trig_lookup = 20'h2A33F;
                8'd42: trig_lookup = 20'h2AF42;
                8'd43: trig_lookup = 20'h2BF45;
                8'd44: trig_lookup = 20'h2CB48;
                8'd45: trig_lookup = 20'h2D74B;
                8'd46: trig_lookup = 20'h2E34E;
                8'd47: trig_lookup = 20'h2EF51;
                8'd48: trig_lookup = 20'h2FB55;
                8'd49: trig_lookup = 20'h30758;
                8'd50: trig_lookup = 20'h3135B;
                8'd51: trig_lookup = 20'h31F5F;
                8'd52: trig_lookup = 20'h32B62;
                8'd53: trig_lookup = 20'h33366;
                8'd54: trig_lookup = 20'h33F6A;
                8'd55: trig_lookup = 20'h34B6D;
                8'd56: trig_lookup = 20'h35371;
                8'd57: trig_lookup = 20'h35F75;
                8'd58: trig_lookup = 20'h36778;
                8'd59: trig_lookup = 20'h36F7C;
                8'd60: trig_lookup = 20'h37B80;
                8'd61: trig_lookup = 20'h38384;
                8'd62: trig_lookup = 20'h38B88;
                8'd63: trig_lookup = 20'h3938C;
                8'd64: trig_lookup = 20'h39B90;
                8'd65: trig_lookup = 20'h3A394;
                8'd66: trig_lookup = 20'h3AB98;
                8'd67: trig_lookup = 20'h3B39C;
                8'd68: trig_lookup = 20'h3B7A0;
                8'd69: trig_lookup = 20'h3BFA4;
                8'd70: trig_lookup = 20'h3C7A8;
                8'd71: trig_lookup = 20'h3CBAD;
                8'd72: trig_lookup = 20'h3CFB1;
                8'd73: trig_lookup = 20'h3D7B5;
                8'd74: trig_lookup = 20'h3DBB9;
                8'd75: trig_lookup = 20'h3DFBE;
                8'd76: trig_lookup = 20'h3E3C2;
                8'd77: trig_lookup = 20'h3E7C6;
                8'd78: trig_lookup = 20'h3EBCB;
                8'd79: trig_lookup = 20'h3EFCF;
                8'd80: trig_lookup = 20'h3F3D4;
                8'd81: trig_lookup = 20'h3F7D8;
                8'd82: trig_lookup = 20'h3FBDC;
                8'd83: trig_lookup = 20'h3FBE1;
                8'd84: trig_lookup = 20'h3FFE5;
                8'd85: trig_lookup = 20'h3FFEA;
                8'd86: trig_lookup = 20'h3FFEE;
                8'd87: trig_lookup = 20'h403F3;
                8'd88: trig_lookup = 20'h403F7;
                8'd89: trig_lookup = 20'h403FC;
                8'd90: trig_lookup = 20'h40000;
                8'd91: trig_lookup = 20'h40004;
                8'd92: trig_lookup = 20'h40009;
                8'd93: trig_lookup = 20'h4000D;
                8'd94: trig_lookup = 20'h3FC12;
                8'd95: trig_lookup = 20'h3FC16;
                8'd96: trig_lookup = 20'h3FC1B;
                8'd97: trig_lookup = 20'h3F81F;
                8'd98: trig_lookup = 20'h3F824;
                8'd99: trig_lookup = 20'h3F428;
                8'd100: trig_lookup = 20'h3F02C;
                8'd101: trig_lookup = 20'h3EC31;
                8'd102: trig_lookup = 20'h3E835;
                8'd103: trig_lookup = 20'h3E43A;
                8'd104: trig_lookup = 20'h3E03E;
                8'd105: trig_lookup = 20'h3DC42;
                8'd106: trig_lookup = 20'h3D847;
                8'd107: trig_lookup = 20'h3D44B;
                8'd108: trig_lookup = 20'h3CC4F;
                8'd109: trig_lookup = 20'h3C853;
                8'd110: trig_lookup = 20'h3C458;
                8'd111: trig_lookup = 20'h3BC5C;
                8'd112: trig_lookup = 20'h3B460;
                8'd113: trig_lookup = 20'h3B064;
                8'd114: trig_lookup = 20'h3A868;
                8'd115: trig_lookup = 20'h3A06C;
                8'd116: trig_lookup = 20'h39870;
                8'd117: trig_lookup = 20'h39074;
                8'd118: trig_lookup = 20'h38878;
                8'd119: trig_lookup = 20'h3807C;
                8'd120: trig_lookup = 20'h37880;
                8'd121: trig_lookup = 20'h36C84;
                8'd122: trig_lookup = 20'h36488;
                8'd123: trig_lookup = 20'h35C8B;
                8'd124: trig_lookup = 20'h3508F;
                8'd125: trig_lookup = 20'h34893;
                8'd126: trig_lookup = 20'h33C96;
                8'd127: trig_lookup = 20'h3309A;
                8'd128: trig_lookup = 20'h3289E;
                8'd129: trig_lookup = 20'h31CA1;
                8'd130: trig_lookup = 20'h310A5;
                8'd131: trig_lookup = 20'h304A8;
                8'd132: trig_lookup = 20'h2F8AB;
                8'd133: trig_lookup = 20'h2ECAF;
                8'd134: trig_lookup = 20'h2E0B2;
                8'd135: trig_lookup = 20'h2D4B5;
                8'd136: trig_lookup = 20'h2C8B8;
                8'd137: trig_lookup = 20'h2BCBB;
                8'd138: trig_lookup = 20'h2ACBE;
                8'd139: trig_lookup = 20'h2A0C1;
                8'd140: trig_lookup = 20'h294C4;
                8'd141: trig_lookup = 20'h284C7;
                8'd142: trig_lookup = 20'h278CA;
                8'd143: trig_lookup = 20'h268CC;
                8'd144: trig_lookup = 20'h258CF;
                8'd145: trig_lookup = 20'h24CD2;
                8'd146: trig_lookup = 20'h23CD4;
                8'd147: trig_lookup = 20'h22CD7;
                8'd148: trig_lookup = 20'h220D9;
                8'd149: trig_lookup = 20'h210DB;
                8'd150: trig_lookup = 20'h200DE;
                8'd151: trig_lookup = 20'h1F0E0;
                8'd152: trig_lookup = 20'h1E0E2;
                8'd153: trig_lookup = 20'h1D0E4;
                8'd154: trig_lookup = 20'h1C0E6;
                8'd155: trig_lookup = 20'h1B0E8;
                8'd156: trig_lookup = 20'h1A0EA;
                8'd157: trig_lookup = 20'h190EC;
                8'd158: trig_lookup = 20'h180ED;
                8'd159: trig_lookup = 20'h170EF;
                8'd160: trig_lookup = 20'h160F1;
                8'd161: trig_lookup = 20'h14CF2;
                8'd162: trig_lookup = 20'h13CF3;
                8'd163: trig_lookup = 20'h12CF5;
                8'd164: trig_lookup = 20'h11CF6;
                8'd165: trig_lookup = 20'h108F7;
                8'd166: trig_lookup = 20'h0F8F8;
                8'd167: trig_lookup = 20'h0E8F9;
                8'd168: trig_lookup = 20'h0D4FA;
                8'd169: trig_lookup = 20'h0C4FB;
                8'd170: trig_lookup = 20'h0B0FC;
                8'd171: trig_lookup = 20'h0A0FD;
                8'd172: trig_lookup = 20'h090FE;
                8'd173: trig_lookup = 20'h07CFE;
                8'd174: trig_lookup = 20'h06CFF;
                8'd175: trig_lookup = 20'h058FF;
                8'd176: trig_lookup = 20'h048FF;
                8'd177: trig_lookup = 20'h03500;
                8'd178: trig_lookup = 20'h02500;
                8'd179: trig_lookup = 20'h01100;
                default: trig_lookup = 20'd0;
            endcase
        end
    endfunction

    // FPGA configuration-time initialization; rst does not clear this RAM.
    initial begin
        for (init_i = 0; init_i < THETA_BINS * RHO_BINS; init_i = init_i + 1)
            accumulator[init_i] = 16'd0;
    end

    // Synchronous debug/read port. Default valid address range: 0..144179.
    always @(posedge clk) begin
        if (read_enable) begin
            if (read_address < THETA_BINS * RHO_BINS)
                read_data <= accumulator[read_address];
            else
                read_data <= 16'd0;
        end
    end

    // Accept one nonzero edge pixel, then process all angle bins.
    always @(posedge clk) begin
        if (rst) begin
            held_x      <= 9'd0;
            held_y      <= 9'd0;
            theta_count <= 8'd0;
            busy        <= 1'b0;
            done        <= 1'b0;
        end
        else begin
            done <= 1'b0;

            if (!busy) begin
                if (valid_in && (edge_pixel != 8'd0)) begin
                    held_x      <= pixel_x;
                    held_y      <= pixel_y;
                    theta_count <= 8'd0;
                    busy        <= 1'b1;
                end
                else if (valid_in) begin
                    done <= 1'b1;
                end
            end
            else begin
                trig_value = trig_lookup(theta_count);
                cos_value = $signed(trig_value[19:10]);
                sin_value = $signed(trig_value[9:0]);

                x_signed = $signed({1'b0, held_x});
                y_signed = $signed({1'b0, held_y});

                x_product = x_signed * cos_value;
                y_product = y_signed * sin_value;
                rho_sum = x_product + y_product;
                rho_value = rho_sum >>> 8;
                rho_index = rho_value + 400;

                if ((rho_index >= 0) && (rho_index < RHO_BINS)) begin
                    accumulator_address = (theta_count * RHO_BINS) + rho_index;
                    accumulator[accumulator_address] <=
                        accumulator[accumulator_address] + 16'd1;
                end

                if (theta_count == THETA_BINS - 1) begin
                    theta_count <= 8'd0;
                    busy        <= 1'b0;
                    done        <= 1'b1;
                end
                else begin
                    theta_count <= theta_count + 1'b1;
                end
            end
        end
    end

endmodule
