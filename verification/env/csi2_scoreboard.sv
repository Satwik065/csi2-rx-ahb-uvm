`include "uvm_macros.svh"
import uvm_pkg::*;

class csi2_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(csi2_scoreboard)

  uvm_tlm_analysis_fifo #(csi2_item) csi2_fifo;
  uvm_tlm_analysis_fifo #(payload_item) pl_fifo;

  localparam logic [5:0] DT_RAW8 = 6'h2a;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    csi2_fifo = new("csi2_fifo", this);
    pl_fifo   = new("pl_fifo", this);
  endfunction

  task run_phase(uvm_phase phase);
    csi2_item expected_csi_pkt;
    payload_item actual_pl_pkt;
    bit match_failed;

    forever begin
      match_failed = 0;

      csi2_fifo.get(expected_csi_pkt);

      if (expected_csi_pkt.dt <= 6'h0f) begin
        `uvm_info("SCOREBOARD",
          $sformatf("Skipping short packet check DT=0x%0h", expected_csi_pkt.dt),
          UVM_HIGH)
        continue;
      end

      if (expected_csi_pkt.dt != DT_RAW8) begin
        `uvm_info("SCOREBOARD",
          $sformatf("Skipping non-RAW8 long packet DT=0x%0h", expected_csi_pkt.dt),
          UVM_HIGH)
        continue;
      end

      if (expected_csi_pkt.corrupt_ecc) begin
        `uvm_info("SCOREBOARD",
          "Skipping corrupt ECC packet because DUT may drop it",
          UVM_HIGH)
        continue;
      end

      pl_fifo.get(actual_pl_pkt);

      if (expected_csi_pkt.pl.size() != actual_pl_pkt.data.size()) begin
        `uvm_error("SCOREBOARD_FAIL",
          $sformatf("Size mismatch, expected %0d bytes, got %0d bytes",
                    expected_csi_pkt.pl.size(),
                    actual_pl_pkt.data.size()))
        match_failed = 1;
      end else begin
        for (int i = 0; i < expected_csi_pkt.pl.size(); i++) begin
          if (expected_csi_pkt.pl[i] !== actual_pl_pkt.data[i]) begin
            `uvm_error("SCOREBOARD_FAIL",
              $sformatf("Data mismatch at byte %0d: expected 0x%0h, got 0x%0h",
                        i,
                        expected_csi_pkt.pl[i],
                        actual_pl_pkt.data[i]))
            match_failed = 1;
            break;
          end
        end
      end

      if (!match_failed) begin
        `uvm_info("SCOREBOARD_PASS",
          $sformatf("Packet match, Successfully decoded %0d bytes for VC: %0d, DT: 0x%0h",
                    actual_pl_pkt.data.size(),
                    expected_csi_pkt.vc,
                    expected_csi_pkt.dt),
          UVM_LOW)
      end
    end
  endtask

endclass