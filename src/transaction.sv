`include "defines.svh"

class transaction;
  rand logic [`DATA_WIDTH-1:0]   pwdata;
  rand logic [`ADDR_WIDTH-1:0]   paddr;
  rand logic                     pwrite;
  rand logic [`STROBE_WIDTH-1:0] pstrb;

  logic [`DATA_WIDTH-1:0] prdata;
  logic                   pslverr;
  logic                   pready;
  logic                   psel;
  logic                   penable;

  constraint pstrb_read_c {
    !pwrite -> pstrb == '0;
  }

  virtual function transaction copy();
    copy = new();
    copy.pwdata  = this.pwdata;
    copy.paddr   = this.paddr;
    copy.pwrite  = this.pwrite;
    copy.pstrb   = this.pstrb;
    copy.prdata  = this.prdata;
    copy.pslverr = this.pslverr;
    copy.pready  = this.pready;
    copy.psel    = this.psel;
    copy.penable = this.penable;
    return copy;
  endfunction
endclass


class transaction_read extends transaction;
  constraint dir_c  { pwrite == 1'b0; }
  constraint addr_c { paddr inside {9'd123}; }

  virtual function transaction copy();
    transaction_read c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_write extends transaction;
  constraint dir_c   { pwrite == 1'b1; }
  constraint addr_c  { paddr inside {9'd123}; }
  constraint strb_c  { pstrb == {`STROBE_WIDTH{1'b1}}; }

  virtual function transaction copy();
    transaction_write c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_read_invalid extends transaction;
  constraint dir_c  { pwrite == 1'b0; }
  constraint addr_c { paddr > 9'd255; }

  virtual function transaction copy();
    transaction_read_invalid c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_write_invalid extends transaction;
  constraint dir_c  { pwrite == 1'b1; }
  constraint addr_c { paddr > 9'd255; }

  virtual function transaction copy();
    transaction_write_invalid c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_strobe_all_high extends transaction;
  constraint dir_c  { pwrite == 1'b1; }
  constraint strb_c { pstrb == {`STROBE_WIDTH{1'b1}}; }

  virtual function transaction copy();
    transaction_strobe_all_high c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_strobe_zero extends transaction;
  constraint dir_c  { pwrite == 1'b1; }
  constraint strb_c { pstrb == '0; }

  virtual function transaction copy();
    transaction_strobe_zero c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_read_min extends transaction;
  constraint dir_c  { pwrite == 1'b0; }
  constraint addr_c { paddr inside {9'd0}; }

  virtual function transaction copy();
    transaction_read_min c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_read_max extends transaction;
  constraint dir_c  { pwrite == 1'b0; }
  constraint addr_c { paddr inside {9'd255}; }

  virtual function transaction copy();
    transaction_read_max c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_write_min extends transaction;
  constraint dir_c  { pwrite == 1'b1; }
  constraint addr_c { paddr inside {9'd0}; }
  constraint strb_c { pstrb == {`STROBE_WIDTH{1'b1}}; }

  virtual function transaction copy();
    transaction_write_min c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_write_max extends transaction;
  constraint dir_c  { pwrite == 1'b1; }
  constraint addr_c { paddr inside {9'd255}; }
  constraint strb_c { pstrb == {`STROBE_WIDTH{1'b1}}; }

  virtual function transaction copy();
    transaction_write_max c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_write_same extends transaction;
  constraint dir_c  { pwrite == 1'b1; }
  constraint addr_c { paddr == 9'd2; }
  constraint strb_c { pstrb == {`STROBE_WIDTH{1'b1}}; }

  virtual function transaction copy();
    transaction_write_same c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass


class transaction_read_same extends transaction;
  constraint dir_c  { pwrite == 1'b0; }
  constraint addr_c { paddr == 9'd2; }

  virtual function transaction copy();
    transaction_read_same c;
    c = new();
    c.pwdata = this.pwdata; c.paddr = this.paddr; c.pwrite = this.pwrite;
    c.pstrb = this.pstrb; c.prdata = this.prdata; c.pslverr = this.pslverr;
    c.pready = this.pready; c.psel = this.psel; c.penable = this.penable;
    return c;
  endfunction
endclass
