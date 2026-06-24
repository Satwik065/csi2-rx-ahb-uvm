class pl_monitor extends uvm_monitor;
  `uvm_component_utils(pl_monitor)

  virtual payload_irq_if.MON3 vif;
  uvm_analysis_port #(payload_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db #(virtual payload_irq_if.MON3)::get(this, "", "vif_payload", vif)) begin
      `uvm_fatal("NOVIF", "No virtual interface found")
    end
  endfunction

  task run_phase(uvm_phase phase);
    payload_item item;

    if (!vif.rst_n) begin
      @(posedge vif.rst_n);
    end

    forever begin
      item = payload_item::type_id::create("item");
      item.data = new[0];

      do begin
        @(vif.mon_payload_cb);
      end while (vif.mon_payload_cb.payload_valid !== 1'b1);

      forever begin
        if (vif.mon_payload_cb.payload_valid) begin
          item.data = new[item.data.size() + 1](item.data);
          item.data[item.data.size() - 1] = vif.mon_payload_cb.payload_data;

          item.payload_valid = vif.mon_payload_cb.payload_valid;
          item.payload_last  = vif.mon_payload_cb.payload_last;
          item.irq           = vif.mon_payload_cb.irq;

          if (vif.mon_payload_cb.payload_last) begin
            ap.write(item);

            `uvm_info("PL_MON",
              $sformatf("Observed payload packet: size=%0d last=%0b irq=0x%0h",
                        item.data.size(),
                        item.payload_last,
                        item.irq),
              UVM_MEDIUM)

            break;
          end
        end

        @(vif.mon_payload_cb);
      end
    end
  endtask

endclass