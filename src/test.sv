`include "defines.svh"

class test;
  virtual slave_if.driver_mp    drv_vif;
  virtual slave_if.monitor_mp   mon_vif;
  virtual slave_if.reference_mp ref_vif;
  environment env;

  function new(virtual slave_if.driver_mp    drv_vif,
               virtual slave_if.monitor_mp   mon_vif,
               virtual slave_if.reference_mp ref_vif);
    this.drv_vif = drv_vif;
    this.mon_vif = mon_vif;
    this.ref_vif = ref_vif;
  endfunction

  task run();
    $display("TEST: base test run() starting at time=%0t", $time);
    env = new(drv_vif, mon_vif, ref_vif);
    env.build();
    env.start();
    $display("TEST: base test run() complete at time=%0t", $time);
  endtask
endclass


class test_read extends test;
  function new(virtual slave_if.driver_mp    drv_vif,
               virtual slave_if.monitor_mp   mon_vif,
               virtual slave_if.reference_mp ref_vif);
    super.new(drv_vif, mon_vif, ref_vif);
  endfunction

  task run();
    $display("TEST: test_read starting at time=%0t", $time);
    env = new(drv_vif, mon_vif, ref_vif);
    env.build();
    env.gen.stim = transaction_read::new();
    env.start();
    $display("TEST: test_read complete at time=%0t", $time);
  endtask
endclass


class test_write extends test;
  function new(virtual slave_if.driver_mp    drv_vif,
               virtual slave_if.monitor_mp   mon_vif,
               virtual slave_if.reference_mp ref_vif);
    super.new(drv_vif, mon_vif, ref_vif);
  endfunction

  task run();
    $display("TEST: test_write starting at time=%0t", $time);
    env = new(drv_vif, mon_vif, ref_vif);
    env.build();
    env.gen.stim = transaction_write::new();
    env.start();
    $display("TEST: test_write complete at time=%0t", $time);
  endtask
endclass


class test_read_invalid extends test;
  function new(virtual slave_if.driver_mp    drv_vif,
               virtual slave_if.monitor_mp   mon_vif,
               virtual slave_if.reference_mp ref_vif);
    super.new(drv_vif, mon_vif, ref_vif);
  endfunction

  task run();
    $display("TEST: test_read_invalid starting at time=%0t", $time);
    env = new(drv_vif, mon_vif, ref_vif);
    env.build();
    env.gen.stim = transaction_read_invalid::new();
    env.start();
    $display("TEST: test_read_invalid complete at time=%0t", $time);
  endtask
endclass


class test_write_invalid extends test;
  function new(virtual slave_if.driver_mp    drv_vif,
               virtual slave_if.monitor_mp   mon_vif,
               virtual slave_if.reference_mp ref_vif);
    super.new(drv_vif, mon_vif, ref_vif);
  endfunction

  task run();
    $display("TEST: test_write_invalid starting at time=%0t", $time);
    env = new(drv_vif, mon_vif, ref_vif);
    env.build();
    env.gen.stim = transaction_write_invalid::new();
    env.start();
    $display("TEST: test_write_invalid complete at time=%0t", $time);
  endtask
endclass


class test_strobe_all extends test;
  function new(virtual slave_if.driver_mp    drv_vif,
               virtual slave_if.monitor_mp   mon_vif,
               virtual slave_if.reference_mp ref_vif);
    super.new(drv_vif, mon_vif, ref_vif);
  endfunction

  task run();
    $display("TEST: test_strobe_all starting at time=%0t", $time);
    env = new(drv_vif, mon_vif, ref_vif);
    env.build();
    env.gen.stim = transaction_strobe_all_high::new();
    env.start();
    $display("TEST: test_strobe_all complete at time=%0t", $time);
  endtask
endclass


class test_strobe_low extends test;
  function new(virtual slave_if.driver_mp    drv_vif,
               virtual slave_if.monitor_mp   mon_vif,
               virtual slave_if.reference_mp ref_vif);
    super.new(drv_vif, mon_vif, ref_vif);
  endfunction

  task run();
    $display("TEST: test_strobe_low starting at time=%0t", $time);
    env = new(drv_vif, mon_vif, ref_vif);
    env.build();
    env.gen.stim = transaction_strobe_zero::new();
    env.start();
    $display("TEST: test_strobe_low complete at time=%0t", $time);
  endtask
endclass

class test_back_to_back extends test;
  function new(virtual slave_if.driver_mp    drv_vif,
               virtual slave_if.monitor_mp   mon_vif,
               virtual slave_if.reference_mp ref_vif);
    super.new(drv_vif, mon_vif, ref_vif);
  endfunction

  task run();
    $display("TEST: test_back_to_back starting at time=%0t", $time);
    env = new(drv_vif, mon_vif, ref_vif);
    env.build();
    env.gen.stim = transaction_write::new();
    env.drv.back_to_back = 1'b1;
    env.start();
    $display("TEST: test_back_to_back complete at time=%0t", $time);
  endtask
endclass

class test_regression extends test;
  function new(virtual slave_if.driver_mp    drv_vif,
               virtual slave_if.monitor_mp   mon_vif,
               virtual slave_if.reference_mp ref_vif);
    super.new(drv_vif, mon_vif, ref_vif);
  endfunction

  task run();
    $display("REGRESSION: starting at time=%0t", $time);
    env = new(drv_vif, mon_vif, ref_vif);

    $display("REGRESSION: [1/12] transaction_write at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_write::new();
    env.start();
    $display("REGRESSION: [1/12] complete at time=%0t", $time);

    $display("REGRESSION: [2/12] transaction_read at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_read::new();
    env.start();
    $display("REGRESSION: [2/12] complete at time=%0t", $time);

    $display("REGRESSION: [3/12] transaction_write_same at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_write_same::new();
    env.start();
    $display("REGRESSION: [3/12] complete at time=%0t", $time);

    $display("REGRESSION: [4/12] transaction_read_same at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_read_same::new();
    env.start();
    $display("REGRESSION: [4/12] complete at time=%0t", $time);

    $display("REGRESSION: [5/12] transaction_write_invalid at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_write_invalid::new();
    env.start();
    $display("REGRESSION: [5/12] complete at time=%0t", $time);

    $display("REGRESSION: [6/12] transaction_read_invalid at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_read_invalid::new();
    env.start();
    $display("REGRESSION: [6/12] complete at time=%0t", $time);

    $display("REGRESSION: [7/12] transaction_strobe_all_high at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_strobe_all_high::new();
    env.start();
    $display("REGRESSION: [7/12] complete at time=%0t", $time);

    $display("REGRESSION: [8/12] transaction_strobe_zero at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_strobe_zero::new();
    env.start();
    $display("REGRESSION: [8/12] complete at time=%0t", $time);

    $display("REGRESSION: [9/12] transaction_write_min at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_write_min::new();
    env.start();
    $display("REGRESSION: [9/12] complete at time=%0t", $time);

    $display("REGRESSION: [10/12] transaction_write_max at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_write_max::new();
    env.start();
    $display("REGRESSION: [10/12] complete at time=%0t", $time);

    $display("REGRESSION: [11/12] transaction_read_min at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_read_min::new();
    env.start();
    $display("REGRESSION: [11/12] complete at time=%0t", $time);

    $display("REGRESSION: [12/12] transaction_read_max at time=%0t", $time);
    env.build();
    env.gen.stim = transaction_read_max::new();
    env.start();
    $display("REGRESSION: [12/12] complete at time=%0t", $time);

    $display("REGRESSION: all 12 directed tests complete at time=%0t", $time);
  endtask
endclass
