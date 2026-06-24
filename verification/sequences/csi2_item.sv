`include "uvm_macros.svh"
import uvm_pkg::*;

class csi2_item extends uvm_sequence_item;
  rand logic [1:0]  vc;
  rand logic [5:0]  dt;
  rand logic [15:0] wc;
  rand byte         pl[];

  rand logic corrupt_ecc;
  rand logic corrupt_crc;

  constraint c_payload_size {
    if (dt <= 6'h0f) {
      pl.size() == 0;
    } else {
      pl.size() == wc;
      pl.size() < 1024;
      pl.size() > 0;
    }
  }

  `uvm_object_utils_begin(csi2_item)
    `uvm_field_int(vc,          UVM_ALL_ON)
    `uvm_field_int(dt,          UVM_ALL_ON)
    `uvm_field_int(wc,          UVM_ALL_ON)
    `uvm_field_array_int(pl,    UVM_ALL_ON)
    `uvm_field_int(corrupt_ecc, UVM_ALL_ON)
    `uvm_field_int(corrupt_crc, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "csi2_item");
    super.new(name);
  endfunction

endclass