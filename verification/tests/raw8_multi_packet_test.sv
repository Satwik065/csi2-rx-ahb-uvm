class raw8_multi_packet_test extends csi2_test_base;
  `uvm_component_utils(raw8_multi_packet_test)

  function new(string name = "raw8_multi_packet_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);

    configure_dut(2'd0, 1'b1);

    // Use even WC values because this simplified post-PHY stream
    // carries two valid bytes per cycle.
    send_csi2(2'd0, 6'h2a, 16'd2);
    #200ns;

    send_csi2(2'd0, 6'h2a, 16'd8);
    #200ns;

    send_csi2(2'd0, 6'h2a, 16'd16);
    #500ns;

    `uvm_info("TEST", "RAW8 multi-packet test finished", UVM_LOW)

    phase.drop_objection(this);
  endtask

endclass