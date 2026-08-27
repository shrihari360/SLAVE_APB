`include "defines.svh"

class generator;
  transaction stim;
  mailbox #(transaction) mail_gd;

  function new(mailbox #(transaction) mail_gd);
    this.mail_gd = mail_gd;
    stim = new();
  endfunction

  task start();
    for (int i = 0; i < `NUM_TRANSACTIONS; i++) begin
      $display("GEN: [%0d] before randomize at time=%0t", i, $time);
      assert(stim.randomize())
      else $fatal(1, "GENERATOR: randomize failed");
      $display("GEN: [%0d] after randomize paddr=%0d pwrite=%0b pwdata=%0h pstrb=%0b at time=%0t",
                i, stim.paddr, stim.pwrite, stim.pwdata, stim.pstrb, $time);
      mail_gd.put(stim.copy());
      $display("GEN: [%0d] after put into mail_gd at time=%0t", i, $time);
    end
  endtask
endclass
