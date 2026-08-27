`include "defines.svh"

interface slave_if(input bit clk);

  logic                     rstn;
  logic [`DATA_WIDTH-1:0]   pwdata;
  logic [`DATA_WIDTH-1:0]   prdata;
  logic [`ADDR_WIDTH-1:0]   paddr;
  logic                     pwrite;
  logic                     psel;
  logic                     penable;
  logic                     pready;
  logic                     pslverr;
  logic [`STROBE_WIDTH-1:0] pstrb;

  clocking driver_cb @(posedge clk);
    default input #1step output #0;
    output pwrite, psel, penable, paddr, pwdata, pstrb;
    input  prdata, pready, pslverr;
  endclocking

  // Monitor only ever samples - never drives.
  clocking monitor_cb @(posedge clk);
    default input #1step output #0;
    input pwrite, psel, penable, paddr, pwdata, pstrb, prdata, pready, pslverr;
  endclocking

  modport driver_mp    (clocking driver_cb,  input rstn);
  modport monitor_mp   (clocking monitor_cb, input rstn);
  modport reference_mp (input rstn);

endinterface
