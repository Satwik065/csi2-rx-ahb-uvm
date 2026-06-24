class csi2_write_item extends uvm_sequence #(csi2_item);
  `uvm_object_utils(csi2_write_item)

  logic [1:0]  cfg_vc;
  logic [5:0]  cfg_dt;
  logic [15:0] cfg_wc;

  bit force_dt = 0;
  bit force_wc = 0;
  bit force_vc = 0;
  bit corrupt_ecc;
  bit corrupt_crc;

  function new(string name = "csi2_write_item");
    super.new(name);
  endfunction

  virtual task body();
    csi2_item chip;

    chip = csi2_item::type_id::create("chip");

    start_item(chip);

    if (!chip.randomize() with {
      if (local::force_dt) {
        dt == local::cfg_dt;
      }

      if (local::force_wc) {
        wc == local::cfg_wc;
      }

      if (local::force_vc) {
        vc == local::cfg_vc;
      }
    }) begin
      `uvm_fatal("CSI2_WRITE_ITEM", "Randomization failed!")
    end

    chip.corrupt_ecc = corrupt_ecc;
    chip.corrupt_crc = corrupt_crc;

    finish_item(chip);

    `uvm_info("CSI2_WRITE_ITEM",
      $sformatf("Completed write type DT: 0x%0h, WC: %0xh", chip.dt, chip.wc),
      UVM_MEDIUM)
  endtask

endclass