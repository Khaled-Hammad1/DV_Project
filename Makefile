# ============================================================
# Makefile for BIRD Verification
# ============================================================

VCS      = vcs
URG      = urg
SIMV     = ./simv
FLIST    = flist.f

CM_OPTS  = line+cond+tgl+branch+fsm+assert
CM_DIR   = coverage_db/bird.vdb
REPORT   = coverage_report

VCS_OPTS = -sverilog -full64 -debug_access+all


# ------------------------------------------------------------
# Default
# ------------------------------------------------------------
all: run


# ------------------------------------------------------------
# Compile and run without coverage
# ------------------------------------------------------------
compile:
	$(VCS) $(VCS_OPTS) -f $(FLIST) -l compile.log


run: compile
	$(SIMV) -l sim.log


# ------------------------------------------------------------
# Compile and run with GUI simulation
# ------------------------------------------------------------
gui_compile:
	$(VCS) $(VCS_OPTS) -gui -kdb -f $(FLIST) -l compile.log


gui: gui_compile
	$(SIMV) -gui -l sim_gui.log


# ------------------------------------------------------------
# Compile and run with DVE GUI
# ------------------------------------------------------------
dve_compile:
	$(VCS) $(VCS_OPTS) -debug_access+all -f $(FLIST) -l compile.log


dve: dve_compile
	$(SIMV) -gui -l sim_gui.log


# ------------------------------------------------------------
# Compile and run with code coverage
# ------------------------------------------------------------
cov_compile:
	$(VCS) $(VCS_OPTS) \
	-cm $(CM_OPTS) \
	-cm_dir $(CM_DIR) \
	-f $(FLIST) \
	-l compile.log


cov_run: cov_compile
	$(SIMV) \
	-cm $(CM_OPTS) \
	-cm_dir $(CM_DIR) \
	-l sim.log


# ------------------------------------------------------------
# Generate code coverage HTML report
# ------------------------------------------------------------
code_cov: cov_run
	$(URG) \
	-dir $(CM_DIR) \
	-report $(REPORT) \
	-metric line+cond+tgl+branch+fsm > urg.log


# ------------------------------------------------------------
# Generate functional coverage report
# If group fails on your URG version, use code_cov and read
# functional coverage from sim.log.
# ------------------------------------------------------------
func_cov: cov_run
	$(URG) \
	-dir $(CM_DIR) \
	-report $(REPORT) \
	-metric group > urg.log


# ------------------------------------------------------------
# Generate full coverage report
# ------------------------------------------------------------
full_cov: cov_run
	$(URG) \
	-dir $(CM_DIR) \
	-report $(REPORT) \
	-metric line+cond+tgl+branch+fsm+group > urg.log


# ------------------------------------------------------------
# Compile + run + open coverage report
# ------------------------------------------------------------
cov_open: code_cov
	firefox $(REPORT)/dashboard.html &


full_cov_open: full_cov
	firefox $(REPORT)/dashboard.html &


# ------------------------------------------------------------
# Open reports
# ------------------------------------------------------------
open:
	firefox $(REPORT)/dashboard.html &


open_hierarchy:
	firefox $(REPORT)/hierarchy.html &


open_modlist:
	firefox $(REPORT)/modlist.html &


open_groups:
	firefox $(REPORT)/groups.html &


# ------------------------------------------------------------
# Open simulation waveform / GUI after normal compile
# ------------------------------------------------------------
sim_gui: gui


# ------------------------------------------------------------
# Clean generated files
# ------------------------------------------------------------
clean:
	rm -rf simv simv.daidir csrc
	rm -rf coverage_db coverage_report
	rm -rf *.log *.key ucli.key
	rm -rf DVEfiles novas.* verdiLog






