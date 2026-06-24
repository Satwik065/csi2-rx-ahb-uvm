`include "uvm_macros.svh"
import uvm_pkg::*;

class ahb_item extends uvm_sequence_item;
  rand logic [31:0] haddr;
  rand logic [31:0] hwdata;
  rand logic [1:0]  htrans;
  rand logic        hwrite;

  logic [31:0] hrdata;
  logic        hresp;
  logic        hready;

  `uvm_object_utils_begin(ahb_item)
    `uvm_field_int(haddr,  UVM_ALL_ON)
    `uvm_field_int(hwdata, UVM_ALL_ON)
    `uvm_field_int(htrans, UVM_ALL_ON)
    `uvm_field_int(hwrite, UVM_ALL_ON)
    `uvm_field_int(hrdata, UVM_ALL_ON)
    `uvm_field_int(hresp,  UVM_ALL_ON)
    `uvm_field_int(hready, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "ahb_item");
    super.new(name);
  endfunction

endclass