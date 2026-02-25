module clock12h (
    input logic clk,
    input logic reset,
    input logic ena,
    output logic pm,
    output logic [7:0] hh,
    output logic [7:0] mm,
    output logic [7:0] ss
); 
    
    logic mm_up, hh_up;
    assign mm_up = ena && (ss == 8'h59);
    assign hh_up = ena && (mm == 8'h59) && (ss == 8'h59);
    
    always @(posedge clk) begin
        if (reset) pm <= 0;
        else begin
            if (ena && (hh==8'h11) && (mm==8'h59) && (ss==8'h59)) pm <= ~pm;
        end
    end
    
    
    bcd59 bcd_ss (
        .clk(clk),
        .reset(reset),
        .enable(ena),
        .q(ss)
    );

    bcd59 bcd_mm (
        .clk(clk),
        .reset(reset),
        .enable(mm_up),
        .q(mm)
    );
    
    bcd12 bcd_hh (
        .clk(clk),
        .reset(reset),
        .enable(hh_up),
        .q(hh)
    );
    
endmodule


module bcd59(
    input logic clk,
    input logic reset,
    input logic enable,
    output logic [7:0] q
);
    
    always @(posedge clk) begin
        if (reset) q <= 0;
        else begin
            if (enable) begin
                if (q[3:0]<9) q[3:0] <= q[3:0] + 1;
                else begin
                    q[3:0] <= 0;
                    if (q[7:4]<5) q[7:4] <= q[7:4] + 1;
                    else q[7:4] <= 0;
                end
            end
        end
    end
    
endmodule


module bcd12(
    input logic clk,
    input logic reset,
    input logic enable,
    output logic [7:0] q
);
    
    always @(posedge clk) begin
        if (reset) q <= 8'h12;
        else begin
            if (enable) begin
                if (q == 8'h12) q <= 8'h01;
                else begin
                    if (q[3:0] < 9) q[3:0] <= q[3:0] + 1;
                    else begin
                        q[3:0] <= 0;
                        q[7:4] <= 4'h1;
                    end
                end
            end
        end
    end
    
endmodule
