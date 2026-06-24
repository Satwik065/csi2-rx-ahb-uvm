# CSI-2 RX AHB UVM Verification Project

## Overview

This project implements and verifies a simplified CSI-2 receiver DUT with an AHB-style register interface. The DUT accepts a post-PHY CSI-2 byte stream, decodes packet headers, filters packets based on virtual channel and data type configuration, and outputs accepted RAW8 payload bytes through a payload interface.

The verification environment is built using SystemVerilog UVM and includes AHB, CSI-2, and payload agents, a scoreboard, functional coverage, and directed RAW8 tests.

## Project Structure

```text
csi2-rx-ahb-uvm/
  rtl/
    csi2_rx_dut.sv

  verification/
    interface/
      ahb_if.sv
      csi2_rx_if.sv
      payload_irq_if.sv

    sequences/
      ahb_item.sv
      ahb_write_item.sv
      csi2_item.sv
      csi2_write_item.sv
      payload_item.sv

    agents/
      ahb_agent/
        ahb_driver.sv
        ahb_monitor.sv
        ahb_agent.sv

      csi_agent/
        csi2_driver.sv
        csi2_monitor.sv
        csi2_agent.sv

      pl_agent/
        pl_monitor.sv
        pl_agent.sv

    env/
      csi2_scoreboard.sv
      pss_env.sv

    coverage/
      csi2_coverage.sv

    tests/
      base_tests.sv
      csi2_test_base.sv
      raw8_single_test.sv
      raw8_multi_packet_test.sv

    tb/
      tb_top.sv

  sim/
    filelist.f
    Makefile

  docs/
    architecture.png