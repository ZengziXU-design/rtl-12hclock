`timescale 1ns/1ps

module clock12h_tb;

  logic clk;
  logic reset;
  logic ena;

  logic pm;
  logic [7:0] hh, mm, ss;

  // temp var
  logic pm_before;

  // DUT
  clock12h dut (
    .clk   (clk),
    .reset (reset),
    .ena   (ena),
    .pm    (pm),
    .hh    (hh),
    .mm    (mm),
    .ss    (ss)
  );

  // clock: 100MHz
  initial clk = 0;
  always #5 clk = ~clk;

  // helpers
  task automatic step(input integer n);
    integer i;
    begin
      for (i = 0; i < n; i = i + 1) @(posedge clk);
    end
  endtask

  task automatic wait_time(
    input logic exp_pm,
    input logic [7:0] exp_hh,
    input logic [7:0] exp_mm,
    input logic [7:0] exp_ss
  );
    begin
      ena = 1;
      while (!(pm===exp_pm && hh===exp_hh && mm===exp_mm && ss===exp_ss)) begin
        @(posedge clk);
      end
      ena = 0;
    end
  endtask

  initial begin
    // init
    reset = 1;
    ena   = 0;

    // reset for a few cycles
    step(3);
    reset = 0;
    @(posedge clk);

    // 1) Check reset state (expected: 12:00:00 AM)
    if (!(pm===1'b0 && hh===8'h12 && mm===8'h00 && ss===8'h00)) begin
      $display("[FAIL] reset state wrong: pm=%0b hh=%0h mm=%0h ss=%0h", pm, hh, mm, ss);
      $finish;
    end
    $display("[PASS] reset state: %0b %0h:%0h:%0h", pm, hh, mm, ss);

    // 2) 11:59:59 -> 12:00:00 and toggle pm
    wait_time(pm, 8'h11, 8'h59, 8'h59);
    pm_before = pm;

    ena = 1;
    @(posedge clk);
    ena = 0;

    if (!(hh===8'h12 && mm===8'h00 && ss===8'h00)) begin
      $display("[FAIL] 11:59:59 -> not 12:00:00 : got %0h:%0h:%0h", hh, mm, ss);
      $finish;
    end
    if (pm !== ~pm_before) begin
      $display("[FAIL] pm did not toggle at 11:59:59 -> 12:00:00, before=%0b after=%0b", pm_before, pm);
      $finish;
    end
    $display("[PASS] pm toggles at 11:59:59 -> 12:00:00");

    // 3) 12:59:59 -> 01:00:00 (pm should NOT toggle)
    wait_time(pm, 8'h12, 8'h59, 8'h59);
    pm_before = pm;

    ena = 1;
    @(posedge clk);
    ena = 0;

    if (!(hh===8'h01 && mm===8'h00 && ss===8'h00)) begin
      $display("[FAIL] 12:59:59 -> not 01:00:00 : got %0h:%0h:%0h", hh, mm, ss);
      $finish;
    end
    if (pm !== pm_before) begin
      $display("[FAIL] pm toggled at 12:59:59 (should not). before=%0b after=%0b", pm_before, pm);
      $finish;
    end
    $display("[PASS] 12:59:59 -> 01:00:00, pm stable");

    $display("All tests passed.");
    $finish;
  end

  initial begin
    $dumpfile("clock12_tb.vcd");
    $dumpvars(0, clock12h_tb);
  end

endmodule