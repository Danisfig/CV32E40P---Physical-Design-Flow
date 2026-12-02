# -----------------------------------------------------------------------------
#Id: lec_rtl2synth.tcl_2026-10-22_by_DanielleFigueiredo
#
# Project: CI Expert/UFCG - Physical Design Track
# Version: 1.2
# -----------------------------------------------------------------------------

########################################################################
########################################################################
######################## FORMALITY LEC SETUP ###########################
########################################################################
########################################################################

set DESIGN      "cv32e40p_top"

set PRJT_BASE   "/home/danielle.figueiredo/backend"

set RTL_DIR     "${PRJT_BASE}/rtl"
set OUT_DIR     "${PRJT_BASE}/outputs"
set RPT_DIR     "${PRJT_BASE}/rpt"
set UPF_DIR     "${PRJT_BASE}/upf"

set DB_DIR      "${PRJT_BASE}/db"

set SVF_FILE    "${OUT_DIR}/${DESIGN}.svf"

set RTL_FLIST   "${RTL_DIR}/cv32e40p_manifest.flist"
set IMP_NETLIST "${OUT_DIR}/${DESIGN}_synth.v"

# If necessary to read UPF file
#set UPF_FILE    "${UPF_DIR}/${DESIGN}.upf"
#set USE_UPF     1   ;# 1 = verificacao power-aware | 0 = sem UPF

set LIB_DB    "${DB_DIR}/saed32lvt_tt1p05v25c.db"

########################################################################
# Create report directory
########################################################################
set DESIGN_STAGE "formality"
file mkdir ${RPT_DIR}/${DESIGN_STAGE}

########################################################################
########################################################################
######################## FORMALITY CONFIG ##############################
########################################################################
########################################################################

set synopsys_auto_setup true

# Read SVF generated during synthesis
set_svf ${SVF_FILE}

read_db -r ${LIB_DB}

########################################################################
########################################################################
######################## READ REFERENCE DESIGN #########################
########################################################################
########################################################################

read_sverilog -r -vcs "-f ${RTL_FLIST}"

set_top r:/WORK/${DESIGN}

#if {${USE_UPF}} {
#    load_upf -r ${UPF_FILE}
#}

########################################################################
###################### READ IMPLEMENTATION DESIGN ######################
########################################################################

read_db -i ${LIB_DB}

read_verilog -i -netlist ${IMP_NETLIST}

set_top i:/WORK/${DESIGN}

#if {${USE_UPF}} {
#    # O syn.tcl nao salva um UPF de saida, entao usamos o mesmo UPF
#    # de entrada (golden UPF). Se no futuro voce fizer save_upf no
#   # FC, troque aqui pelo UPF salvo.
#   load_upf -i ${UPF_FILE}
#}

########################################################################
######################## MATCH AND VERIFY ##############################
########################################################################

report_guidance -summary          > ${RPT_DIR}/${DESIGN_STAGE}/${DESIGN}_svf_guidance.rpt

# Match reference and implementation points
match

report_matched_points             > ${RPT_DIR}/${DESIGN_STAGE}/${DESIGN}_matched_points.rpt
report_unmatched_points           > ${RPT_DIR}/${DESIGN_STAGE}/${DESIGN}_unmatched_points.rpt

set VERIFY_OK [verify]

report_status                     > ${RPT_DIR}/${DESIGN_STAGE}/${DESIGN}_status.rpt
report_passing_points             > ${RPT_DIR}/${DESIGN_STAGE}/${DESIGN}_passing_points.rpt
report_failing_points             > ${RPT_DIR}/${DESIGN_STAGE}/${DESIGN}_failing_points.rpt
report_aborted_points             > ${RPT_DIR}/${DESIGN_STAGE}/${DESIGN}_aborted_points.rpt
report_unverified_points          > ${RPT_DIR}/${DESIGN_STAGE}/${DESIGN}_unverified_points.rpt
report_black_boxes                > ${RPT_DIR}/${DESIGN_STAGE}/${DESIGN}_black_boxes.rpt

if {!${VERIFY_OK}} {
    analyze_points -failing       > ${RPT_DIR}/${DESIGN_STAGE}/${DESIGN}_analyze_failing.rpt
}

save_session -replace ${OUT_DIR}/${DESIGN}_rtl2synth.fss

########################################################################
######################## FINISH LEC ####################################
########################################################################
echo "*************************************************************************"
if {${VERIFY_OK}} {
    puts "LEC RTL x ${DESIGN}_synth.v: SUCCEEDED"
} else {
    puts "LEC RTL x ${DESIGN}_synth.v: FAILED - ver ${RPT_DIR}/${DESIGN_STAGE}"
}
echo "*************************************************************************"
