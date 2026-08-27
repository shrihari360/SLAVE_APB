`include "defines.svh"

class scoreboard;
  transaction exp_tr, act_tr;
  mailbox #(transaction) mail_rs;
  mailbox #(transaction) mail_ms;
  int match, mismatch;

  function new(mailbox #(transaction) mail_rs,
               mailbox #(transaction) mail_ms);
    this.mail_rs = mail_rs;
    this.mail_ms = mail_ms;
  endfunction

  task start();
    for (int i = 0; i < `NUM_TRANSACTIONS; i++) begin
      $display("SCB: [%0d] waiting for expected (mail_rs) and actual (mail_ms) at time=%0t", i, $time);
      fork
        mail_rs.get(exp_tr);
        mail_ms.get(act_tr);
      join
      $display("SCB: [%0d] got expected exp_prdata=%0h exp_pslverr=%0b at time=%0t",
                i, exp_tr.prdata, exp_tr.pslverr, $time);
      $display("SCB: [%0d] got actual   act_prdata=%0h act_pslverr=%0b at time=%0t",
                i, act_tr.prdata, act_tr.pslverr, $time);
      compare(i);
    end
    report();
  endtask

  task automatic compare(int idx);
    bit pslverr_match, prdata_match;
    pslverr_match = (exp_tr.pslverr == act_tr.pslverr);
    prdata_match  = (!act_tr.pwrite && !exp_tr.pslverr) ?
                     (exp_tr.prdata === act_tr.prdata) : 1'b1;

    if (pslverr_match)
      $display("SCB: [%0d] PSLVERR match: exp=%0b act=%0b at time=%0t", idx, exp_tr.pslverr, act_tr.pslverr, $time);
    else
      $display("SCB: [%0d] PSLVERR MISMATCH: exp=%0b act=%0b at time=%0t", idx, exp_tr.pslverr, act_tr.pslverr, $time);

    if (!act_tr.pwrite && !exp_tr.pslverr) begin
      if (prdata_match)
        $display("SCB: [%0d] PRDATA match: exp=%0h act=%0h at time=%0t", idx, exp_tr.prdata, act_tr.prdata, $time);
      else
        $display("SCB: [%0d] PRDATA MISMATCH: exp=%0h act=%0h at time=%0t", idx, exp_tr.prdata, act_tr.prdata, $time);
    end

    if (pslverr_match && prdata_match) begin
      $display("SCB: [%0d] RESULT = MATCH paddr=%0d pwrite=%0b at time=%0t",
                idx, act_tr.paddr, act_tr.pwrite, $time);
      match++;
    end
    else begin
      $display("SCB: [%0d] RESULT = MISMATCH paddr=%0d pwrite=%0b at time=%0t",
                idx, act_tr.paddr, act_tr.pwrite, $time);
      mismatch++;
    end
  endtask

  task report();
    $display("=================================================");
    $display("SCOREBOARD SUMMARY: TOTAL=%0d MATCH=%0d MISMATCH=%0d at time=%0t",
              match+mismatch, match, mismatch, $time);
    $display("=================================================");
  endtask
endclass
