`include "defines.svh"

class reference_model;
  transaction tr;
  mailbox #(transaction) mail_dr;
  mailbox #(transaction) mail_rs;
  virtual slave_if.reference_mp vif;

  logic [`DATA_WIDTH-1:0] mem [0:`DATA_DEPTH-1];

  function new(mailbox #(transaction) mail_dr,
               mailbox #(transaction) mail_rs,
               virtual slave_if.reference_mp vif);
    this.mail_dr = mail_dr;
    this.mail_rs = mail_rs;
    this.vif     = vif;
    foreach (mem[k]) mem[k] = '0;
  endfunction

  task automatic rebind(mailbox #(transaction) mail_dr,
                         mailbox #(transaction) mail_rs,
                         virtual slave_if.reference_mp vif);
    this.mail_dr = mail_dr;
    this.mail_rs = mail_rs;
    this.vif     = vif;
  endtask

  task start();
    for (int i = 0; i < `NUM_TRANSACTIONS; i++) begin
      transaction exp;

      $display("REF: [%0d] before get from mail_dr at time=%0t", i, $time);
      mail_dr.get(tr);
      $display("REF: [%0d] after get %s paddr=%0d pwdata=%0h pstrb=%0b at time=%0t",
                i, tr.pwrite ? "WRITE" : "READ", tr.paddr, tr.pwdata, tr.pstrb, $time);

      exp = new();

      if (!vif.rstn) begin
        $display("REF: [%0d] reset asserted, expected outputs forced to 0 at time=%0t", i, $time);
        exp.prdata  = '0;
        exp.pslverr = 1'b0;
        exp.pready  = 1'b0;
      end
      else begin
        bit addr_valid = (tr.paddr < `DATA_DEPTH);
        exp.pready = 1'b1;

        if (tr.pwrite) begin
          if (addr_valid) begin
            $display("REF: [%0d] before write MEM[%0d]=%0h at time=%0t", i, tr.paddr, mem[tr.paddr], $time);
            for (int b = 0; b < `STROBE_WIDTH; b++)
              if (tr.pstrb[b])
                mem[tr.paddr][b*8 +: 8] = tr.pwdata[b*8 +: 8];
            $display("REF: [%0d] after write  MEM[%0d]=%0h at time=%0t", i, tr.paddr, mem[tr.paddr], $time);
            exp.pslverr = 1'b0;
            exp.prdata  = '0;
          end
          else begin
            $display("REF: [%0d] write to out-of-range paddr=%0d -> expect PSLVERR at time=%0t", i, tr.paddr, $time);
            exp.pslverr = 1'b1;
            exp.prdata  = '0;
          end
        end
        else begin
          if (addr_valid) begin
            exp.prdata  = mem[tr.paddr];
            exp.pslverr = 1'b0;
            $display("REF: [%0d] read MEM[%0d]=%0h at time=%0t", i, tr.paddr, exp.prdata, $time);
          end
          else begin
            exp.prdata  = '0;
            exp.pslverr = 1'b1;
            $display("REF: [%0d] read from out-of-range paddr=%0d -> expect PSLVERR at time=%0t", i, tr.paddr, $time);
          end
        end
      end

      exp.paddr  = tr.paddr;
      exp.pwrite = tr.pwrite;

      $display("REF: [%0d] before put exp_prdata=%0h exp_pslverr=%0b at time=%0t",
                i, exp.prdata, exp.pslverr, $time);
      mail_rs.put(exp);
      $display("REF: [%0d] after put into mail_rs at time=%0t", i, $time);
    end

    $display("REF: finished all %0d transactions at time=%0t", `NUM_TRANSACTIONS, $time);
  endtask
endclass
