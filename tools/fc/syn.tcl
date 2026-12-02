# -----------------------------------------------------------------------------
#Id: initial_design.tcl_2026-10-22_by_DanielleFigueiredo
#
# Project: CI Expert/UFCG - Physical Design Track
# Version: 2.0
# -----------------------------------------------------------------------------

########################################################################################
# SINTESE LOGICA #######################################################################
########################################################################################
set_lib_cell_purpose -exclude optimization [get_lib_cells {*/*X0_LVT */*X1_LVT}]
set_lib_cell_purpose -exclude optimization [get_lib_cells */MUX41X*_LVT]

compile_fusion -to logic_opto

write_verilog ${OUT_DIR}/${DESIGN}_synth.v

save_block -as sintese_logica

set_svf -off

report_timing -scenarios [all_scenarios]          > ${RPT_DIR}/${DESIGN_STAGE}/report_timing_scenarios.rpt
report_design                                     > ${RPT_DIR}/${DESIGN_STAGE}/report_design.rpt
report_qor                                        > ${RPT_DIR}/${DESIGN_STAGE}/report_qor.rpt
report_qor -summary                               > ${RPT_DIR}/${DESIGN_STAGE}/report_qor_summary.rpt
report_area                                       > ${RPT_DIR}/${DESIGN_STAGE}/report_area.rpt
report_power                                      > ${RPT_DIR}/${DESIGN_STAGE}/report_power.rpt
report_scenarios                                  > ${RPT_DIR}/${DESIGN_STAGE}/report_scenarios.rpt
report_pvt                                        > ${RPT_DIR}/${DESIGN_STAGE}/report_pvt.rpt

report_constraint -all_violators -max_capacitance -scenarios [all_scenarios] > ${RPT_DIR}/${DESIGN_STAGE}/drc_cap.rpt
report_constraint -all_violators -max_transition -scenarios [all_scenarios] > ${RPT_DIR}/${DESIGN_STAGE}/drc_tran.rpt
########################################################################################
