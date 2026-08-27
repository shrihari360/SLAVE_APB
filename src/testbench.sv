`timescale 1ns/100ps
`include "defines.svh"
`include "slave_if.sv"
`include "apb_pkg.sv"

module top;
  import apb_pkg::*;

  bit clk;

  initial clk = 0;
  always #5 clk = ~clk;

  slave_if intf(clk);

  initial begin
    intf.rstn = 1'b0;
    repeat (5) @(posedge clk);
    intf.rstn = 1'b1;
  end

  apb_slave #(
    .ADDR_WIDTH(`ADDR_WIDTH),
    .DATA_WIDTH(`DATA_WIDTH),
    .MEM_DEPTH (`DATA_DEPTH)
  ) DUV (
    .PCLK    (clk),
    .PRESETn (intf.rstn),
    .PADDR   (intf.paddr),
    .PSEL    (intf.psel),
    .PENABLE (intf.penable),
    .PWRITE  (intf.pwrite),
    .PWDATA  (intf.pwdata),
    .PSTRB   (intf.pstrb),
    .PRDATA  (intf.prdata),
    .PREADY  (intf.pready),
    .PSLVERR (intf.pslverr)
  );

  test_regression t;

  task automatic check_reset_during_transfer();
    intf.psel    = 1'b1;
    intf.penable = 1'b0;
    intf.pwrite  = 1'b1;
    intf.paddr   = 9'd50;
    intf.pwdata  = 32'hCAFEBABE;
    intf.pstrb   = {`STROBE_WIDTH{1'b1}};
    @(posedge clk);
    intf.penable = 1'b1;
    @(posedge clk);

    intf.rstn = 1'b0;                 // assert reset mid-transfer
    @(posedge clk);
    $display("RESET_CHECK: %s - PREADY=%0b during reset at time=%0t",
              intf.pready ? "FAIL" : "PASS", intf.pready, $time);

    intf.psel = 1'b0; intf.penable = 1'b0;
    repeat (3) @(posedge clk);
    intf.rstn = 1'b1;
  endtask

  initial begin
    t = new(intf.driver_mp, intf.monitor_mp, intf.reference_mp);
    t.run();

    check_reset_during_transfer();

    intf.psel = 1'b0; intf.penable = 1'b1;
    @(posedge clk);
    intf.penable = 1'b0;

    #100;
    $display("TESTBENCH COMPLETE");
    $finish;
  end

endmodule
