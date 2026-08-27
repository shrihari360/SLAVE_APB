`include "defines.svh"

class driver;
  transaction tr;
  mailbox #(transaction) mail_gd;
  mailbox #(transaction) mail_dr;
  virtual slave_if.driver_mp vif;

  bit back_to_back = 1'b0;

  function new(mailbox #(transaction) mail_gd,
               mailbox #(transaction) mail_dr,
               virtual slave_if.driver_mp vif);
    this.mail_gd = mail_gd;
    this.mail_dr = mail_dr;
    this.vif     = vif;
  endfunction

  task automatic drive_idle();
    vif.driver_cb.psel    <= 1'b0;
    vif.driver_cb.penable <= 1'b0;
    vif.driver_cb.pwrite  <= 1'b0;
    vif.driver_cb.paddr   <= '0;
    vif.driver_cb.pwdata  <= '0;
    vif.driver_cb.pstrb   <= '0;
  endtask

  task automatic drive_setup(transaction t);
    vif.driver_cb.psel    <= 1'b1;
    vif.driver_cb.penable <= 1'b0;
    vif.driver_cb.pwrite  <= t.pwrite;
    vif.driver_cb.paddr   <= t.paddr;
    vif.driver_cb.pwdata  <= t.pwdata;
    vif.driver_cb.pstrb   <= t.pstrb;
  endtask

  task start();
    $display("DRV: waiting for reset deassert at time=%0t", $time);
    drive_idle();
    @(vif.driver_cb);
    while (!vif.rstn) @(vif.driver_cb);
    $display("DRV: reset deasserted, starting at time=%0t", $time);

    $display("DRV: before get [0] from mail_gd at time=%0t", $time);
    tr = new();
    mail_gd.get(tr);
    $display("DRV: after get [0] paddr=%0d pwrite=%0b pwdata=%0h pstrb=%0b at time=%0t",
              tr.paddr, tr.pwrite, tr.pwdata, tr.pstrb, $time);

    drive_setup(tr);
    @(vif.driver_cb);                       
    $display("DRV: [0] SETUP phase driven psel=1 penable=0 paddr=%0d pwrite=%0b at time=%0t",
              tr.paddr, tr.pwrite, $time);

    for (int i = 0; i < `NUM_TRANSACTIONS; i++) begin
      transaction next_tr;

      vif.driver_cb.penable <= 1'b1;
      @(vif.driver_cb);                    
      $display("DRV: [%0d] ACCESS phase driven psel=1 penable=1 at time=%0t", i, $time);

      while (!vif.driver_cb.pready) begin
        $display("DRV: [%0d] PREADY low, wait state at time=%0t", i, $time);
        @(vif.driver_cb);
      end

      tr.psel    = 1'b1;
      tr.penable = 1'b1;
      tr.pready  = vif.driver_cb.pready;
      tr.pslverr = vif.driver_cb.pslverr;
      if (!tr.pwrite)
        tr.prdata = vif.driver_cb.prdata;

      $display("DRV: [%0d] TRANSFER COMPLETE %s paddr=%0d pwdata=%0h prdata=%0h pslverr=%0b at time=%0t",
                i, tr.pwrite ? "WRITE" : "READ", tr.paddr, tr.pwdata, tr.prdata,
                tr.pslverr, $time);

      mail_dr.put(tr);
      $display("DRV: [%0d] after put into mail_dr at time=%0t", i, $time);

      if (i == `NUM_TRANSACTIONS - 1)
        break;                             

      $display("DRV: before get [%0d] from mail_gd at time=%0t", i+1, $time);
      next_tr = new();
      mail_gd.get(next_tr);
      $display("DRV: after get [%0d] paddr=%0d pwrite=%0b pwdata=%0h pstrb=%0b at time=%0t", i+1, next_tr.paddr, next_tr.pwrite, next_tr.pwdata, next_tr.pstrb, $time);

      if (back_to_back) begin
        $display("DRV: [%0d] back-to-back - chaining SETUP with no IDLE at time=%0t", i+1, $time);
        drive_setup(next_tr);
        @(vif.driver_cb);
      end
      else begin

        drive_idle();
        @(vif.driver_cb);
        $display("DRV: [%0d] IDLE cycle at time=%0t", i+1, $time);
        if (!tr.pwrite) begin

          $display("DRV: [%0d] PRDATA during IDLE (correctly latched) = %0h at time=%0t",
                    i, vif.driver_cb.prdata, $time);
        end
        drive_setup(next_tr);
        @(vif.driver_cb);
        if (!tr.pwrite) begin

          $display("DRV: [%0d] PRDATA one cycle later (DUT bug: zeroed instead of held) = %0h at time=%0t",
                    i, vif.driver_cb.prdata, $time);
        end
      end
      $display("DRV: [%0d] SETUP phase driven psel=1 penable=0 paddr=%0d pwrite=%0b at time=%0t",
                i+1, next_tr.paddr, next_tr.pwrite, $time);

      tr = next_tr;

      if (!vif.rstn) begin
        $display("DRV: reset asserted mid-run, waiting for deassert at time=%0t", $time);
        while (!vif.rstn) @(vif.driver_cb);
        $display("DRV: reset deasserted, resuming at time=%0t", $time);
      end
    end

    $display("DRV: finished all %0d transactions at time=%0t", `NUM_TRANSACTIONS, $time);
  endtask
endclass
