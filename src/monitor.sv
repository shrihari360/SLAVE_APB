`include "defines.svh"

class monitor;
  transaction tr;
  mailbox #(transaction) mail_ms;
  virtual slave_if.monitor_mp vif;

  covergroup bus_cg;
    psel_cp:    coverpoint vif.monitor_cb.psel;
    penable_cp: coverpoint vif.monitor_cb.penable;
    psel_penable_cross: cross psel_cp, penable_cp {
      bins idle      = binsof(psel_cp) intersect {0} && binsof(penable_cp) intersect {0};
      bins setup     = binsof(psel_cp) intersect {1} && binsof(penable_cp) intersect {0};
      bins access    = binsof(psel_cp) intersect {1} && binsof(penable_cp) intersect {1};
      bins illegal   = binsof(psel_cp) intersect {0} && binsof(penable_cp) intersect {1};
    }
  endgroup

  covergroup xfer_cg;
    paddr_cp: coverpoint tr.paddr {
      bins addr = {[0:`DATA_DEPTH-1]};
      bins oob    = {[`DATA_DEPTH:$]};
    }
    //pready_cp:  coverpoint tr.pready;
    //pslverr_cp: coverpoint tr.pslverr;
    pwrite_cp:  coverpoint tr.pwrite;
    pstrb_cp: coverpoint tr.pstrb {
      bins zero  = {0};
      bins mid[] = {[1:{`STROBE_WIDTH{1'b1}}-1]};
      bins full  = {{`STROBE_WIDTH{1'b1}}};
    }
    pwdata_cp: coverpoint tr.pwdata {
      bins low  = {[32'h0000_0000        : 32'h5555_5554]};
      bins mid  = {[32'h5555_5555        : 32'hAAAA_AAA9]};
      bins high = {[32'hAAAA_AAAA        : 32'hFFFF_FFFF]};
    }
  endgroup

  function new(mailbox #(transaction) mail_ms,
               virtual slave_if.monitor_mp vif);
    this.mail_ms = mail_ms;
    this.vif     = vif;
    bus_cg  = new();
    xfer_cg = new();
  endfunction

  task automatic sample_bus();
    forever begin
      @(vif.monitor_cb);
      bus_cg.sample();
    end
  endtask

  task start();
    $display("MON: waiting for reset deassert at time=%0t", $time);
    @(vif.monitor_cb);
    while (!vif.rstn) @(vif.monitor_cb);
    $display("MON: reset deasserted, starting at time=%0t", $time);

    fork
      sample_bus();
    join_none

    for (int i = 0; i < `NUM_TRANSACTIONS; i++) begin
      tr = new();
      forever begin
        @(vif.monitor_cb);
        if (vif.monitor_cb.psel && vif.monitor_cb.penable && vif.monitor_cb.pready) begin
          tr.psel    = vif.monitor_cb.psel;
          tr.penable = vif.monitor_cb.penable;
          tr.pready  = vif.monitor_cb.pready;
          tr.pwrite  = vif.monitor_cb.pwrite;
          tr.paddr   = vif.monitor_cb.paddr;
          tr.pwdata  = vif.monitor_cb.pwdata;
          tr.pstrb   = vif.monitor_cb.pstrb;
          tr.pslverr = vif.monitor_cb.pslverr;

          if (!tr.pwrite) begin
            @(vif.monitor_cb);
            tr.prdata = vif.monitor_cb.prdata;
          end
          break;
        end
      end

      xfer_cg.sample();

      $display("MON: [%0d] TRANSFER SEEN %s paddr=%0d pwdata=%0h prdata=%0h pslverr=%0b at time=%0t",
                i, tr.pwrite ? "WRITE" : "READ", tr.paddr, tr.pwdata, tr.prdata, tr.pslverr, $time);
      mail_ms.put(tr);
      $display("MON: [%0d] after put into mail_ms at time=%0t", i, $time);
    end

    $display("MON: finished all %0d transactions at time=%0t", `NUM_TRANSACTIONS, $time);
  endtask
endclass
