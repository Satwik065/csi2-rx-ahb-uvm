class ahb_driver extends uvm_driver #(ahb_item);
  `uvm_component_utils(ahb_driver)

  virtual ahb_if.DRV1 vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db #(virtual ahb_if.DRV1)::get(this, "", "vif_ahb", vif)) begin
      `uvm_fatal("NOVIF", "Virtual interface not found")
    end
  endfunction

  task run_phase(uvm_phase phase);
    vif.drv_ahb_cb.hwrite <= 1'b0;
    vif.drv_ahb_cb.htrans <= 2'b00;
    vif.drv_ahb_cb.haddr  <= '0;
    vif.drv_ahb_cb.hwdata <= '0;

    if (!vif.rst_n) begin
      @(posedge vif.rst_n);
    end

    `uvm_info("DRV1", "Starting drive...", UVM_LOW)

    @(vif.drv_ahb_cb);

    forever begin
      seq_item_port.get_next_item(req);
      drive_item(req);
      seq_item_port.item_done();
    end
  endtask

  task drive_item(ahb_item item);
    @(vif.drv_ahb_cb);

    vif.drv_ahb_cb.haddr  <= item.haddr;
    vif.drv_ahb_cb.hwrite <= item.hwrite;
    vif.drv_ahb_cb.htrans <= item.htrans;
    vif.drv_ahb_cb.hwdata <= item.hwdata;

    @(vif.drv_ahb_cb);

    if (!item.hwrite) begin
      item.hrdata = vif.drv_ahb_cb.hrdata;
      item.hresp  = vif.drv_ahb_cb.hresp;
      item.hready = vif.drv_ahb_cb.hready;
    end

    vif.drv_ahb_cb.hwrite <= 1'b0;
    vif.drv_ahb_cb.htrans <= 2'b00;
    vif.drv_ahb_cb.haddr  <= '0;
    vif.drv_ahb_cb.hwdata <= '0;

    @(vif.drv_ahb_cb);
  endtask

endclass