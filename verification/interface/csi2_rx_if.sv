interface csi2_rx_if (
  input logic clk,
  input logic rst_n
);

  logic [15:0] rx_word;
  logic        rx_valid;
  logic        rx_ready;

  clocking drv_csi2_cb @(posedge clk);
    default input #1ns output #1ns;

    output rx_word;
    output rx_valid;
    input  rx_ready;
  endclocking

  clocking mon_csi2_cb @(posedge clk);
    default input #1ns output #1ns;

    input rx_word;
    input rx_valid;
    input rx_ready;
  endclocking

  modport DRV2 (clocking drv_csi2_cb, input clk, rst_n);
  modport MON2 (clocking mon_csi2_cb, input clk, rst_n);

endinterface