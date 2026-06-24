`include "uvm_macros.svh"
import uvm_pkg::*;

class pss_env extends uvm_env;
  `uvm_component_utils(pss_env)

  ahb_agent ahb_agt;
  csi2_agent csi2_agt;
  pl_agent pl_agt;
  csi2_scoreboard scb;
  csi2_coverage cov;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    ahb_agt  = ahb_agent::type_id::create("ahb_agt", this);
    csi2_agt = csi2_agent::type_id::create("csi2_agt", this);
    pl_agt   = pl_agent::type_id::create("pl_agt", this);
    scb      = csi2_scoreboard::type_id::create("scb", this);
    cov      = csi2_coverage::type_id::create("cov", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    csi2_agt.monitor.ap.connect(scb.csi2_fifo.analysis_export);
    pl_agt.monitor.ap.connect(scb.pl_fifo.analysis_export);

    csi2_agt.monitor.ap.connect(cov.csi2_export);
    pl_agt.monitor.ap.connect(cov.pl_export);
  endfunction

endclass