class csi2_monitor extends uvm_monitor;
  `uvm_component_utils(csi2_monitor)

  virtual csi2_rx_if.MON2 vif;
  uvm_analysis_port #(csi2_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db #(virtual csi2_rx_if.MON2)::get(this, "", "vif_csi2", vif)) begin
      `uvm_fatal("NOVIF", "No virtual interface found")
    end
  endfunction

  task run_phase(uvm_phase phase);
    csi2_item item;
    byte unsigned pkt_q[$];
    byte unsigned temp_id;
    byte unsigned wc_lsb;
    byte unsigned wc_msb;
    byte unsigned dummy_ecc;
    byte unsigned dummy_crc0;
    byte unsigned dummy_crc1;
    int unsigned needed_bytes;

    if (!vif.rst_n) begin
      @(posedge vif.rst_n);
    end

    forever begin
      @(vif.mon_csi2_cb);

      if ((vif.mon_csi2_cb.rx_valid == 1'b1) &&
          (vif.mon_csi2_cb.rx_ready == 1'b1)) begin
        pkt_q.push_back(vif.mon_csi2_cb.rx_word[7:0]);
        pkt_q.push_back(vif.mon_csi2_cb.rx_word[15:8]);
      end

      if (pkt_q.size() >= 4) begin
        temp_id = pkt_q[0];
        wc_lsb  = pkt_q[1];
        wc_msb  = pkt_q[2];

        if (temp_id[5:0] <= 6'h0f) begin
          needed_bytes = 4;
        end else begin
          needed_bytes = 4 + {wc_msb, wc_lsb} + 2;
        end

        if (pkt_q.size() >= needed_bytes) begin
          item = csi2_item::type_id::create("item");

          temp_id   = pkt_q.pop_front();
          wc_lsb    = pkt_q.pop_front();
          wc_msb    = pkt_q.pop_front();
          dummy_ecc = pkt_q.pop_front();

          item.dt = temp_id[5:0];
          item.vc = temp_id[7:6];
          item.wc = {wc_msb, wc_lsb};

          if (item.dt > 6'h0f) begin
            item.pl = new[item.wc];

            for (int i = 0; i < item.wc; i++) begin
              item.pl[i] = pkt_q.pop_front();
            end

            dummy_crc0 = pkt_q.pop_front();
            dummy_crc1 = pkt_q.pop_front();
          end else begin
            item.pl = new[0];
          end

          ap.write(item);

          `uvm_info("CSI2_MON",
            $sformatf("Observed CSI2 packet: VC=0x%0h DT=0x%0h WC=0x%0h payload_size=%0d",
                      item.vc, item.dt, item.wc, item.pl.size()),
            UVM_MEDIUM)
        end
      end
    end
  endtask

endclass