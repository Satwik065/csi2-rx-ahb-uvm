class csi2_agent extends uvm_agent;
  `uvm_component_utils(csi2_agent)

  csi2_driver driver;
  uvm_sequencer #(csi2_item) sequencer;
  csi2_monitor monitor;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    monitor = csi2_monitor::type_id::create("monitor", this);

    if (get_is_active() == UVM_ACTIVE) begin
      driver    = csi2_driver::type_id::create("driver", this);
      sequencer = uvm_sequencer #(csi2_item)::type_id::create("sequencer", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (get_is_active() == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
  endfunction

endclass