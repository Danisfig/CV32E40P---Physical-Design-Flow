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

set DESIGN_RTL_DIR "/home/danielle.figueiredo/beckend/rtl"

set DESIGN_STAGE "sintese_lógica"
file mkdir ${RPT_DIR}/{DESIGN_STAGE}

#TECH FILE######################################################################
source /home/danielle.figueiredo/backend/tools/fc/scripts/tech_setup.tcl
###############################################################################
# UPF file
###############################################################################

load_upf ${UPF_DIR}/cv32e40p_top.upf
commit_upf

###############################################################################
# Creation of Design Library
###############################################################################

set DESIGN_LIBRARY cv32e40p_top.dlib
file delete -force $DESIGN_LIBRARY
create_lib -technology $TECH_FILE -ref_libs $REFERENCE_LIBRARY $DESIGN_LIBRARY

###############################################################################
# WORK library
###############################################################################

define_design_lib WORK -path ./WORK

###############################################################################
############################ READ RTL #########################################
###############################################################################

file delete -force $DESIGN_LIBRARY
create_lib -technology $TECH_FILE -ref_libs $REFERENCE_LIBRARY $DESIGN_LIBRARY

analyze -format verilog -vcs {-f ${RTL_DIR}/cv32e40p_manifest.flist}

elaborate ${DESIGN}
set_top_module ${DESIGN}

###############################################################################
# Constraints
###############################################################################

read_sdc ${SDC_DIR}/cv32e40p_core.sdc

################################################################################
# Create analysis scenarios
################################################################################
#source ${PRJT_BASE}/tools/fc/scripts/scenarios.tcl -echo -verbose

#current_scenario <scenario_name>

#report_lib -parasitic_tech <file.dlib>

#report_parasitic_parameters > ${RPT_DIR}/report_parasitic_parameters.rpt

#get_corners
#all_corners

# Adding app option to avoid assign in netlist
#set_app_options -name opt.port.eliminate_verilog_assign -value true


#report_design        > ${RPT_DIR}/${DESIGN_STAGE}/report_design.rpt
#report_qor           > ${RPT_DIR}/${DESIGN_STAGE}/report_qor.rpt
#report_clocks        > ${RPT_DIR}/${DESIGN_STAGE}/report_clocks.rpt
#report_scenarios     > ${RPT_DIR}/${DESIGN_STAGE}/report_scenarios.rpt

###############################################################################
# Power optimization strategy
###############################################################################

set_qor_strategy -stage synthesis -metric total_power
set_app_options -name opt.power.mode -value total

set_dont_touch [get_lib_cells */TIE*] false
set_lib_cell_purpose -include optimization [get_lib_cells */TIE*]

###############################################################################
# Inicialization Floorplan and Pin Placement
###############################################################################

set_auto_floorplan_constraints -core_utilization 0.7 -side_ratio {1 2} -core_offset 6

set_block_pin_constraints -self -allowed_layers "M3 M4 M5 M6"

# Optimizations
source ../scripts/cts_setup.tcl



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
date
after 5000
start_gui 
return
