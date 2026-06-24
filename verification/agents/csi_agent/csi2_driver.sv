class csi2_driver extends uvm_driver #(csi2_item);
  `uvm_component_utils(csi2_driver)

  virtual csi2_rx_if.DRV2 vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db #(virtual csi2_rx_if.DRV2)::get(this, "", "vif_csi2", vif)) begin
      `uvm_fatal("NOVIF", "CSI2 virtual interface not found")
    end
  endfunction

  function automatic logic [7:0] calc_ecc(input logic [23:0] d);
    begin
      calc_ecc[0] = d[0]  ^ d[1]  ^ d[2]  ^ d[4]  ^ d[5]  ^ d[7]  ^
                    d[10] ^ d[11] ^ d[13] ^ d[16] ^ d[20] ^ d[21] ^
                    d[22] ^ d[23];

      calc_ecc[1] = d[0]  ^ d[1]  ^ d[3]  ^ d[4]  ^ d[6]  ^ d[8]  ^
                    d[10] ^ d[12] ^ d[14] ^ d[17] ^ d[20] ^ d[21] ^
                    d[22] ^ d[23];

      calc_ecc[2] = d[0]  ^ d[2]  ^ d[3]  ^ d[5]  ^ d[6]  ^ d[9]  ^
                    d[11] ^ d[12] ^ d[15] ^ d[18] ^ d[20] ^ d[21] ^
                    d[22] ^ d[23];

      calc_ecc[3] = d[1]  ^ d[2]  ^ d[3]  ^ d[7]  ^ d[8]  ^ d[9]  ^
                    d[13] ^ d[14] ^ d[15] ^ d[19] ^ d[20] ^ d[21] ^
                    d[22] ^ d[23];

      calc_ecc[4] = d[4]  ^ d[5]  ^ d[6]  ^ d[7]  ^ d[8]  ^ d[9]  ^
                    d[16] ^ d[17] ^ d[18] ^ d[19] ^ d[20] ^ d[22] ^
                    d[23];

      calc_ecc[5] = d[10] ^ d[11] ^ d[12] ^ d[13] ^ d[14] ^ d[15] ^
                    d[16] ^ d[17] ^ d[18] ^ d[19] ^ d[21] ^ d[22] ^
                    d[23];

      calc_ecc[7:6] = 2'b00;
    end
  endfunction

  task run_phase(uvm_phase phase);
    csi2_item chip;

    vif.drv_csi2_cb.rx_valid <= 1'b0;
    vif.drv_csi2_cb.rx_word  <= '0;

    if (!vif.rst_n) begin
      @(posedge vif.rst_n);
    end

    forever begin
      seq_item_port.get_next_item(chip);
      drive_item(chip);
      seq_item_port.item_done();
    end
  endtask

  task drive_item(csi2_item item);
    byte unsigned pkt_q[$];
    logic [7:0] data_id;
    logic [7:0] wc_lsb;
    logic [7:0] wc_msb;
    logic [7:0] ecc;
    byte unsigned byte0;
    byte unsigned byte1;

    data_id = {item.vc, item.dt};
    wc_lsb  = item.wc[7:0];
    wc_msb  = item.wc[15:8];
    ecc     = calc_ecc({wc_msb, wc_lsb, data_id});

    if (item.corrupt_ecc) begin
      ecc = ~ecc;
    end

    pkt_q.push_back(data_id);
    pkt_q.push_back(wc_lsb);
    pkt_q.push_back(wc_msb);
    pkt_q.push_back(ecc);

    if (item.dt > 6'h0f) begin
      foreach (item.pl[i]) begin
        pkt_q.push_back(item.pl[i]);
      end

      if (item.corrupt_crc) begin
        pkt_q.push_back(8'h00);
        pkt_q.push_back(8'h00);
      end else begin
        pkt_q.push_back(8'hff);
        pkt_q.push_back(8'hff);
      end
    end

    while (pkt_q.size() > 0) begin
      @(vif.drv_csi2_cb);

      while (vif.drv_csi2_cb.rx_ready !== 1'b1) begin
        @(vif.drv_csi2_cb);
      end

      byte0 = pkt_q.pop_front();

      if (pkt_q.size() > 0) begin
        byte1 = pkt_q.pop_front();
      end else begin
        byte1 = 8'h00;
      end

      @(vif.drv_csi2_cb);
      vif.drv_csi2_cb.rx_valid <= 1'b1;
      vif.drv_csi2_cb.rx_word  <= {byte1, byte0};
    end

    @(vif.drv_csi2_cb);
    vif.drv_csi2_cb.rx_valid <= 1'b0;
    vif.drv_csi2_cb.rx_word  <= 16'h0000;

    @(vif.drv_csi2_cb);

    `uvm_info("CSI2_DRV",
      $sformatf("Drove CSI2 packet: VC=0x%0h DT=0x%0h WC=0x%0h payload=%0d",
                item.vc, item.dt, item.wc, item.pl.size()),
      UVM_MEDIUM)
  endtask

endclass