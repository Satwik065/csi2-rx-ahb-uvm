class csi2_test_base extends base_test;
  `uvm_component_utils(csi2_test_base)

  function new(string name = "csi2_test_base", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task ahb_write(input logic [31:0] addr, input logic [31:0] data);
    ahb_write_item seq;

    seq = ahb_write_item::type_id::create("seq");
    seq.cfg_addr = addr;
    seq.cfg_data = data;
    seq.start(env.ahb_agt.sequencer);
  endtask

  task configure_dut(input logic [1:0] vc = 2'd0,
                     input logic raw8_enable = 1'b1);
    logic [31:0] ctrl;

    ctrl = {28'h0, raw8_enable, vc, 1'b1};

    ahb_write(32'h00, ctrl);
    ahb_write(32'h0c, 32'h0000_00ff);
  endtask

  task send_csi2(input logic [1:0]  vc,
                 input logic [5:0]  dt,
                 input logic [15:0] wc,
                 input bit corrupt_ecc = 0,
                 input bit corrupt_crc = 0);
    csi2_write_item seq;

    seq = csi2_write_item::type_id::create("seq");

    seq.force_vc = 1;
    seq.cfg_vc   = vc;

    seq.force_dt = 1;
    seq.cfg_dt   = dt;

    seq.force_wc = 1;
    seq.cfg_wc   = wc;

    seq.corrupt_ecc = corrupt_ecc;
    seq.corrupt_crc = corrupt_crc;

    seq.start(env.csi2_agt.sequencer);
  endtask

endclass