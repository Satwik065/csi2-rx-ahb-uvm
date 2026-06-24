`include "uvm_macros.svh"
import uvm_pkg::*;

`uvm_analysis_imp_decl(_cov_csi2)
`uvm_analysis_imp_decl(_cov_pl)

class csi2_coverage extends uvm_component;
  `uvm_component_utils(csi2_coverage)

  uvm_analysis_imp_cov_csi2 #(csi2_item, csi2_coverage) csi2_export;
  uvm_analysis_imp_cov_pl   #(payload_item, csi2_coverage) pl_export;

  logic [1:0] vc;
  logic [5:0] dt;
  int unsigned wc;
  int unsigned payload_size;
  bit corrupt_ecc;
  bit corrupt_crc;
  byte unsigned payload_byte;

  covergroup csi2_pkt_cg;
    option.per_instance = 1;

    cp_vc: coverpoint vc {
      bins vc0 = {2'd0};
      bins vc1 = {2'd1};
      bins vc2 = {2'd2};
      bins vc3 = {2'd3};
    }

    cp_dt: coverpoint dt {
      bins fs       = {6'h00};
      bins fe       = {6'h01};
      bins ls       = {6'h02};
      bins le       = {6'h03};
      bins gsp      = {[6'h08:6'h0f]};
      bins raw8     = {6'h2a};
      bins raw10    = {6'h2b};
      bins raw12_14 = {[6'h2c:6'h2d]};
      bins other    = default;
    }

    cp_wc: coverpoint wc {
      bins zero     = {0};
      bins b_small  = {[1:15]};
      bins b_medium = {[16:255]};
      bins b_large  = {[256:1023]};
    }

    cp_payload_size: coverpoint payload_size {
      bins none     = {0};
      bins b_small  = {[1:15]};
      bins b_medium = {[16:255]};
      bins b_large  = {[256:1023]};
    }

    cp_corrupt_ecc: coverpoint corrupt_ecc {
      bins clean   = {0};
      bins corrupt = {1};
    }

    cp_corrupt_crc: coverpoint corrupt_crc {
      bins clean   = {0};
      bins corrupt = {1};
    }

    cross_dt_vc: cross cp_dt, cp_vc;
  endgroup

  covergroup payload_cg;
    option.per_instance = 1;

    cp_payload_byte: coverpoint payload_byte {
      bins low  = {[8'h00:8'h3f]};
      bins mid  = {[8'h40:8'hbf]};
      bins high = {[8'hc0:8'hff]};
    }
  endgroup

  function new(string name = "csi2_coverage", uvm_component parent);
    super.new(name, parent);
    csi2_pkt_cg = new();
    payload_cg  = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    csi2_export = new("csi2_export", this);
    pl_export   = new("pl_export", this);
  endfunction

  function void write_cov_csi2(csi2_item item);
    vc           = item.vc;
    dt           = item.dt;
    wc           = item.wc;
    payload_size = item.pl.size();
    corrupt_ecc  = item.corrupt_ecc;
    corrupt_crc  = item.corrupt_crc;

    csi2_pkt_cg.sample();
  endfunction

  function void write_cov_pl(payload_item item);
    foreach (item.data[i]) begin
      payload_byte = item.data[i];
      payload_cg.sample();
    end
  endfunction

  function void final_phase(uvm_phase phase);
    super.final_phase(phase);

    `uvm_info("COVERAGE",
      $sformatf("CSI2 packet coverage = %0.2f%%", csi2_pkt_cg.get_coverage()),
      UVM_LOW)

    `uvm_info("COVERAGE",
      $sformatf("Payload coverage = %0.2f%%", payload_cg.get_coverage()),
      UVM_LOW)
  endfunction

endclass