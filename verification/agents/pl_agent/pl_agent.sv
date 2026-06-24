class pl_agent extends uvm_agent;
  `uvm_component_utils(pl_agent)

  pl_monitor monitor;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    monitor = pl_monitor::type_id::create("monitor", this);
  endfunction

endclass