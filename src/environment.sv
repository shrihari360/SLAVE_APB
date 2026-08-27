`include "defines.svh"

class environment;
  virtual slave_if.driver_mp    drv_vif;
  virtual slave_if.monitor_mp   mon_vif;
  virtual slave_if.reference_mp ref_vif;

  mailbox #(transaction) mail_gd; // generator  -> driver
  mailbox #(transaction) mail_dr; // driver     -> reference model
  mailbox #(transaction) mail_rs; // reference model -> scoreboard
  mailbox #(transaction) mail_ms; // monitor    -> scoreboard

  generator        gen;
  driver           drv;
  monitor          mon;
  reference_model  refm;
  scoreboard       sb;

  function new(virtual slave_if.driver_mp    drv_vif,
               virtual slave_if.monitor_mp   mon_vif,
               virtual slave_if.reference_mp ref_vif);
    this.drv_vif = drv_vif;
    this.mon_vif = mon_vif;
    this.ref_vif = ref_vif;
  endfunction

  task build();
    $display("ENV: build() starting at time=%0t", $time);
    mail_gd = new();
    mail_dr = new();
    mail_rs = new();
    mail_ms = new();

    gen = new(mail_gd);
    drv = new(mail_gd, mail_dr, drv_vif);
    mon = new(mail_ms, mon_vif);
    sb  = new(mail_rs, mail_ms);

    if (refm == null) begin
      refm = new(mail_dr, mail_rs, ref_vif);
    end
    else begin
      refm.rebind(mail_dr, mail_rs, ref_vif);
    end
    $display("ENV: build() complete at time=%0t", $time);
  endtask

  task start();
    $display("ENV: start() - launching gen/drv/mon/refm/sb at time=%0t", $time);
    fork
      gen.start();
      drv.start();
      mon.start();
      refm.start();
      sb.start();
    join
    $display("ENV: start() - all components finished at time=%0t", $time);
  endtask
endclass
