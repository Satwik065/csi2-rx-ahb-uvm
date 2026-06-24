class ahb_write_item extends uvm_sequence #(ahb_item);
  `uvm_object_utils(ahb_write_item)

  logic [31:0] cfg_addr;
  logic [31:0] cfg_data;

  function new(string name = "ahb_write_item");
    super.new(name);
  endfunction

  virtual task body();
    ahb_item req;

    req = ahb_item::type_id::create("req");

    start_item(req);

    if (!req.randomize() with {
      haddr  == local::cfg_addr;
      hwdata == local::cfg_data;
      hwrite == 1'b1;
      htrans == 2'b10;
    }) begin
      `uvm_fatal("AHB_WRITE_SEQ", "Randomization failed!")
    end

    finish_item(req);

    `uvm_info("AHB_WRITE_SEQ",
      $sformatf("Completed write addr: 0x%0h, data: %0xh", cfg_addr, cfg_data),
      UVM_MEDIUM)
  endtask

endclass