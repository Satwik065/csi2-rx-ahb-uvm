
class ahb_monitor extends uvm_monitor;
  `uvm_component_utils(ahb_monitor)

  virtual ahb_if.MON1 vif;
  uvm_analysis_port #(ahb_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db #(virtual ahb_if.MON1)::get(this, "", "vif_ahb", vif)) begin
      `uvm_fatal("NOVIF", "No virtual interface found")
    end
  endfunction

  task run_phase(uvm_phase phase);
    ahb_item item;

    if (!vif.rst_n) begin
      @(posedge vif.rst_n);
    end

    forever begin
      @(vif.mon_ahb_cb);

      if ((vif.mon_ahb_cb.htrans == 2'b10) && (vif.mon_ahb_cb.hready == 1'b1)) begin
        item = ahb_item::type_id::create("item");

        item.haddr  = vif.mon_ahb_cb.haddr;
        item.hwrite = vif.mon_ahb_cb.hwrite;
        item.htrans = vif.mon_ahb_cb.htrans;

        @(vif.mon_ahb_cb);

        if (item.hwrite) begin
          item.hwdata = vif.mon_ahb_cb.hwdata;
        end else begin
          item.hrdata = vif.mon_ahb_cb.hrdata;
        end

        item.hresp  = vif.mon_ahb_cb.hresp;
        item.hready = vif.mon_ahb_cb.hready;

        ap.write(item);
      end
    end
  endtask

endclass