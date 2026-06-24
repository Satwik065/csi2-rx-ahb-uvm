`include "uvm_macros.svh"
import uvm_pkg::*;

class payload_item extends uvm_sequence_item;
  logic        payload_valid;
  logic        payload_last;
  byte unsigned data[];
  logic [7:0]  irq;

  `uvm_object_utils_begin(payload_item)
    `uvm_field_int(payload_valid, UVM_ALL_ON)
    `uvm_field_int(payload_last,  UVM_ALL_ON)
    `uvm_field_array_int(data,    UVM_ALL_ON)
    `uvm_field_int(irq,           UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "payload");
    super.new(name);
  endfunction

endclass