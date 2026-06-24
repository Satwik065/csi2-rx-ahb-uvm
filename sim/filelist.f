+incdir+../verification/interface
+incdir+../verification/sequences
+incdir+../verification/agents/ahb_agent
+incdir+../verification/agents/csi_agent
+incdir+../verification/agents/pl_agent
+incdir+../verification/env
+incdir+../verification/coverage
+incdir+../verification/tests

../verification/interface/ahb_if.sv
../verification/interface/csi2_rx_if.sv
../verification/interface/payload_irq_if.sv

../rtl/csi2_rx_dut.sv

../verification/sequences/ahb_item.sv
../verification/sequences/ahb_write_item.sv
../verification/sequences/csi2_item.sv
../verification/sequences/csi2_write_item.sv
../verification/sequences/payload_item.sv

../verification/agents/ahb_agent/ahb_driver.sv
../verification/agents/ahb_agent/ahb_monitor.sv
../verification/agents/ahb_agent/ahb_agent.sv

../verification/agents/csi_agent/csi2_driver.sv
../verification/agents/csi_agent/csi2_monitor.sv
../verification/agents/csi_agent/csi2_agent.sv

../verification/agents/pl_agent/pl_monitor.sv
../verification/agents/pl_agent/pl_agent.sv

../verification/env/csi2_scoreboard.sv
../verification/coverage/csi2_coverage.sv
../verification/env/pss_env.sv

../verification/tests/base_tests.sv
../verification/tests/csi2_test_base.sv
../verification/tests/raw8_single_test.sv
../verification/tests/raw8_multi_packet_test.sv

../verification/tb/tb_top.sv