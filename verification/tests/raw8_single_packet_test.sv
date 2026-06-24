class raw8_single_test extends csi2_test_base;
  `uvm_component_utils(raw8_single_test)

  function new(string name = "raw8_single_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);

    configure_dut(2'd0, 1'b1);
    send_csi2(2'd0, 6'h2a, 16'd8);

    #200ns;

    `uvm_info("TEST", "RAW8 single packet test finished", UVM_LOW)

    phase.drop_objection(this);
  endtask

endclass