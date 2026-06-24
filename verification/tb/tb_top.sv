`include "uvm_macros.svh"
import uvm_pkg::*;

module tb_top;
  logic clk;
  logic rst_n;

  ahb_if ahb_vif (
    .clk   (clk),
    .rst_n (rst_n)
  );

  csi2_rx_if csi2_vif (
    .clk   (clk),
    .rst_n (rst_n)
  );

  payload_irq_if out_vif (
    .clk   (clk),
    .rst_n (rst_n)
  );

  csi2_rx_dut dut (
    .clk     (clk),
    .rst_n   (rst_n),

    .rx_word  (csi2_vif.rx_word),
    .rx_valid (csi2_vif.rx_valid),
    .rx_ready (csi2_vif.rx_ready),

    .haddr  (ahb_vif.haddr),
    .htrans (ahb_vif.htrans),
    .hwrite (ahb_vif.hwrite),
    .hwdata (ahb_vif.hwdata),
    .hrdata (ahb_vif.hrdata),
    .hready (ahb_vif.hready),
    .hresp  (ahb_vif.hresp),

    .payload_valid (out_vif.payload_valid),
    .payload_data  (out_vif.payload_data),
    .payload_last  (out_vif.payload_last),

    .irq (out_vif.irq)
  );

  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  initial begin
    rst_n = 1'b0;
    repeat (5) @(posedge clk);
    rst_n = 1'b1;
  end

  initial begin
    uvm_config_db #(virtual ahb_if.DRV1)::set(
      null,
      "uvm_test_top.env.ahb_agt.driver",
      "vif_ahb",
      ahb_vif
    );

    uvm_config_db #(virtual ahb_if.MON1)::set(
      null,
      "uvm_test_top.env.ahb_agt.monitor",
      "vif_ahb",
      ahb_vif
    );

    uvm_config_db #(virtual csi2_rx_if.DRV2)::set(
      null,
      "uvm_test_top.env.csi2_agt.driver",
      "vif_csi2",
      csi2_vif
    );

    uvm_config_db #(virtual csi2_rx_if.MON2)::set(
      null,
      "uvm_test_top.env.csi2_agt.monitor",
      "vif_csi2",
      csi2_vif
    );

    uvm_config_db #(virtual payload_irq_if.MON3)::set(
      null,
      "uvm_test_top.env.pl_agt.monitor",
      "vif_payload",
      out_vif
    );

    run_test();
  end

endmodule