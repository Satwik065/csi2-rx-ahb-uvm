SIMV      = simv
FILELIST  = filelist.f
TESTNAME ?= base_test

VCS_OPTS = -full64 \
           -sverilog \
           -ntb_opts uvm-1.2 \
           -timescale=1ns/1ps \
           -debug_access+all \
           -kdb \
           -l compile.log

RUN_OPTS = +UVM_TESTNAME=$(TESTNAME) \
           +UVM_NO_RELNOTES \
           -l sim.log

.PHONY: all compile run clean

all: compile run

compile:
	vcs $(VCS_OPTS) -f $(FILELIST) -o $(SIMV)

run:
	./$(SIMV) $(RUN_OPTS)

raw8_single: compile
	./$(SIMV) +UVM_TESTNAME=raw8_single_test +UVM_NO_RELNOTES -l raw8_single.log

raw8_multi: compile
	./$(SIMV) +UVM_TESTNAME=raw8_multi_packet_test +UVM_NO_RELNOTES -l raw8_multi.log

clean:
	rm -rf $(SIMV) $(SIMV).daidir csrc *.log *.key *.fsdb *.fsdb.* novas.* ucli.key DVEfiles AN.DB urgReport *.vdb