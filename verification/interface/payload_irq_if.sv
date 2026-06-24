interface payload_irq_if (
  input logic clk,
  input logic rst_n
);

  logic        payload_valid;
  logic [7:0]  payload_data;
  logic        payload_last;
  logic [7:0]  irq;

  clocking mon_payload_cb @(posedge clk);
    default input #1ns output #1ns;

    input payload_valid;
    input payload_data;
    input payload_last;
    input irq;
  endclocking

  modport MON3 (clocking mon_payload_cb, input clk, rst_n);

endinterface