module vga_controller (
    input clk, // 25MHz for 640x480 @ 60Hz
    input reset,
    output reg hsync,
    output reg vsync,
    output reg [7:0] red, green, blue,
    output reg video_on,
    output reg [9:0] pixel_x, pixel_y
);
    // 640x480 @ 60Hz Timings
    localparam H_VISIBLE = 640, H_FRONT = 16, H_SYNC = 96, H_BACK = 48;
    localparam V_VISIBLE = 480, V_FRONT = 10, V_SYNC = 2,  V_BACK = 33;
    
    localparam H_TOTAL = H_VISIBLE + H_FRONT + H_SYNC + H_BACK; // 800
    localparam V_TOTAL = V_VISIBLE + V_FRONT + V_SYNC + V_BACK; // 525

    reg [9:0] h_count, v_count;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            h_count <= 0; v_count <= 0;
        end else begin
            if (h_count == H_TOTAL - 1) begin
                h_count <= 0;
                if (v_count == V_TOTAL - 1) v_count <= 0;
                else v_count <= v_count + 1;
            end else h_count <= h_count + 1;
        end
    end

    // Sync Signals (Active Low)
    always @(*) begin
        hsync = (h_count >= (H_VISIBLE + H_FRONT) && h_count < (H_VISIBLE + H_FRONT + H_SYNC)) ? 1'b0 : 1'b1;
        vsync = (v_count >= (V_VISIBLE + V_FRONT) && v_count < (V_VISIBLE + V_FRONT + V_SYNC)) ? 1'b0 : 1'b1;
    end

    // Video On and Pixel Coordinates
    always @(posedge clk) begin
        video_on <= (h_count < H_VISIBLE && v_count < V_VISIBLE) ? 1'b1 : 1'b0;
        pixel_x <= h_count;
        pixel_y <= v_count;
    end

    // Simple Color Pattern (e.g., borders)
    always @(*) begin
        if (video_on) begin
            if (pixel_x < 10 || pixel_x > 630 || pixel_y < 10 || pixel_y > 470)
                {red, green, blue} = 24'hFF0000; // Red Border
            else
                {red, green, blue} = 24'h000000; // Black Background
        end else begin
            {red, green, blue} = 24'h000000; // Blanking
        end
    end
endmodule
