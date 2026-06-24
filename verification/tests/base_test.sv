class base_test extends uvm_test;
  `uvm_component_utils(base_test)

  pss_env env;

  function new(string name = "base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    env = pss_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    ahb_write_item ahb_ctrl_seq;
    ahb_write_item ahb_irq_seq;
    csi2_write_item csi2_seq;

    phase.raise_objection(this);

    ahb_ctrl_seq = ahb_write_item::type_id::create("ahb_ctrl_seq", this);
    ahb_irq_seq  = ahb_write_item::type_id::create("ahb_irq_seq", this);
    csi2_seq     = csi2_write_item::type_id::create("csi2_seq", this);

    ahb_ctrl_seq.cfg_addr = 32'h00;
    ahb_ctrl_seq.cfg_data = 32'h0000_0009;
    ahb_ctrl_seq.start(env.ahb_agt.sequencer);

    ahb_irq_seq.cfg_addr = 32'h0c;
    ahb_irq_seq.cfg_data = 32'h0000_00ff;
    ahb_irq_seq.start(env.ahb_agt.sequencer);

    csi2_seq.force_dt = 1;
    csi2_seq.cfg_dt   = 6'h2a;
    csi2_seq.force_vc = 1;
    csi2_seq.cfg_vc   = 2'h0;
    csi2_seq.force_wc = 1;
    csi2_seq.cfg_wc   = 16'd8;
    csi2_seq.corrupt_ecc = 0;
    csi2_seq.corrupt_crc = 0;

    csi2_seq.start(env.csi2_agt.sequencer);

    #200ns;

    `uvm_info("TEST", "Test finished! Dropping objection", UVM_LOW)

    phase.drop_objection(this);
  endtask

endclass