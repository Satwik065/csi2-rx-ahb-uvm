interface ahb_if (
  input logic clk,
  input logic rst_n
);

  logic [31:0] haddr;
  logic [1:0]  htrans;
  logic        hwrite;
  logic [31:0] hwdata;

  logic [31:0] hrdata;
  logic        hready;
  logic        hresp;

  clocking drv_ahb_cb @(posedge clk);
    default input #1ns output #1ns;

    input  hrdata;
    input  hready;
    input  hresp;
    output haddr;
    output htrans;
    output hwrite;
    output hwdata;
  endclocking

  clocking mon_ahb_cb @(posedge clk);
    default input #1ns output #1ns;

    input haddr;
    input htrans;
    input hwrite;
    input hwdata;
    input hrdata;
    input hready;
    input hresp;
  endclocking

  modport DRV1 (clocking drv_ahb_cb, input clk, rst_n);
  modport MON1 (clocking mon_ahb_cb, input clk, rst_n);

endinterface