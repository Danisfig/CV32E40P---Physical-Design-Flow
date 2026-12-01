# -----------------------------------------------------------------------------
#Id: initial_design.tcl_2026-10-22_by_DanielleFigueiredo
#
# Project: CI Expert/UFCG - Physical Design Track
# Version: 10_22_2026 0.1s
# -----------------------------------------------------------------------------


###############################################################################
# FC Setup
###############################################################################

set DESIGN "cv32e40p_top"

set PRJT_BASE "/home/danielle.figueiredo/backend"

set NDM_DIR   "${PRJT_BASE}/ndm_lib"
set RTL_DIR   "${PRJT_BASE}/rtl"
set OUT_DIR   "${PRJT_BASE}/outputs"
set RPT_DIR   "${PRJT_BASE}/rpt"
set SDC_DIR   "${PRJT_BASE}/constraints"
set UPF_DIR   "${PRJT_BASE}/upf"
set TECH_DIR  "${PRJT_BASE}/tech"
set DLIB_DIR  "${PRJT_BASE}/dlib"

set DESIGN_RTL_DIR "/home/danielle.figueiredo/backend/rtl"

set DESIGN_STAGE "init_design"
file mkdir ${RPT_DIR}/${DESIGN_STAGE}

#TECH FILE######################################################################
source /home/danielle.figueiredo/backend/tools/fc/scripts/tech_setup.tcl


###############################################################################
# Creation of Design Library
###############################################################################

set DESIGN_LIBRARY ${DLIB_DIR}/cv32e40p_top.dlib
file delete -force $DESIGN_LIBRARY
create_lib -technology $TECH_FILE -ref_libs $REFERENCE_LIBRARY $DESIGN_LIBRARY

###############################################################################
#SVF FLOW
###############################################################################
set_svf ${OUT_DIR}/${DESIGN}.svf

###############################################################################
############################ READ RTL #########################################
###############################################################################


analyze -format sv -vcs "-f ${RTL_DIR}/cv32e40p_manifest.flist"

elaborate ${DESIGN}
set_top_module ${DESIGN}


###############################################################################
# UPF file
###############################################################################

load_upf ${UPF_DIR}/cv32e40p_top.upf
commit_upf


################################################################################
# Create analysis scenarios
################################################################################
source ${PRJT_BASE}/tools/fc/scripts/scenarios.tcl -echo -verbose

current_scenario tt_scenario

report_lib -parasitic_tech cv32e40p_top.dlib

report_parasitic_parameters > ${RPT_DIR}/${DESIGN_STAGE}/report_parasitic_parameters.rpt

get_corners
all_corners

# Adding app option to avoid assign in netlist
set_app_options -name opt.port.eliminate_verilog_assign -value true


#report_design        > ${RPT_DIR}/${DESIGN_STAGE}/report_design.rpt
#report_qor           > ${RPT_DIR}/${DESIGN_STAGE}/report_qor.rpt
#report_clocks        > ${RPT_DIR}/${DESIGN_STAGE}/report_clocks.rpt
report_scenarios     > ${RPT_DIR}/${DESIGN_STAGE}/report_scenarios.rpt

###############################################################################
# Optimization strategy
###############################################################################

set_qor_strategy -stage synthesis -metric timing

set_dont_touch [get_lib_cells */TIE*] false
set_lib_cell_purpose -include optimization [get_lib_cells */TIE*]

###############################################################################
# Inicialization Floorplan and Pin Placement
###############################################################################

set_auto_floorplan_constraints -core_utilization 0.7 -side_ratio {1 1} -core_offset 6

set_block_pin_constraints -self -allowed_layers "M3 M4 M5 M6"



###############################################################################
###############################################################################
######################## FINISH INITIAL DESIGN ################################
###############################################################################
###############################################################################
echo "*************************************************************************"
echo "*************************************************************************"
puts "The ${DESIGN_STAGE} for the ${DESIGN} has been completed."
echo "*************************************************************************"
echo "*************************************************************************"
#date
#after 5000
#start_gui 
#return
