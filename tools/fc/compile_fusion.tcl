# -----------------------------------------------------------------------------
#Id: compile.fuison.tcl_2026-10-22_by_DanielleFigueiredo
#
# Project: CI Expert/UFCG - Physical Design Track
# Version: 1.2
# -----------------------------------------------------------------------------

#########################################################################################
############################## Sintese Fisica Inicial ###################################
#########################################################################################


set PREV_STAGE "sintese_logica"
set DESIGN_STAGE "Floorplan_and_Placement"

copy_block             -from ${PREV_STAGE} \
                       -to ${DESIGN_STAGE}

current_block          ${DESIGN_STAGE}

save_block              -as ${DESIGN_STAGE} \
                        -compress   

file mkdir ${RPT_DIR}/${DESIGN_STAGE}

#########################################################################################
#################################### POWER GRID (PG) ####################################
#########################################################################################
remove_pg_strategies -all
remove_pg_patterns   -all
remove_routes -net_types {power ground} -ring -stripe -lib_cell_pin_connect


connect_pg_net -automatic

# 1. RING
create_pg_ring_pattern ring_pattern \
    -horizontal_layer M9 -horizontal_width {1} -horizontal_spacing {1} \
    -vertical_layer M8   -vertical_width {1}   -vertical_spacing {1} \
    -track_alignment auto

set_pg_strategy core_ring \
   -pattern {{name: ring_pattern} \
   {nets: {VDD VSS}} {offset: {2 2}}} \
   -core

compile_pg -strategies core_ring -via_rule auto

# RAILS M1

create_pg_std_cell_conn_pattern rail_pattern \
    -layers {M1} \
    -rail_width {0.06}

set_pg_strategy M1_rails \
                 -pattern   { {name: rail_pattern} {nets: {VDD VSS}}} \
                 -extension  {{stop: inermost_ring} } \
                 -core

compile_pg -strategies M1_rails -via_rule auto

####### PG MESH M7 AND M8

create_pg_mesh_pattern pg_mesh \
    -layers { {{horizontal_layer: M7} {width: 1} {spacing: interleaving} {pitch: 25} {offset: 5} {trim: true}} \
              {{vertical_layer: M8}   {width: 1} {spacing: interleaving} {pitch: 25} {offset: 5} {trim: true}} }

set_pg_strategy pg_mesh_strat -core \
    -pattern {{name: pg_mesh} {nets: {VDD VSS}}} \
    -extension {{stop: outermost_ring}}

compile_pg -strategies pg_mesh_strat

# REPORTS 

check_pg_drc          > ${RPT_DIR}/${DESIGN_STAGE}/check_pg_drc.rpt
check_pg_missing_vias > ${RPT_DIR}/${DESIGN_STAGE}/check_pg_missing_vias.rpt
check_pg_connectivity > ${RPT_DIR}/${DESIGN_STAGE}/check_pg_connectivity.rpt


#######################################################################################
################################# INITIAL PLACE #######################################
#######################################################################################

compile_fusion -from initial_place -to initial_place



report_design        > ${RPT_DIR}/${DESIGN_STAGE}/report_design_initial_place.rpt
report_clock_gating  > ${RPT_DIR}/${DESIGN_STAGE}/report_clock_gating_initial_place.rpt
report_qor -summary  > ${RPT_DIR}/${DESIGN_STAGE}/report_qor_initial_place.rpt


#########################################################################################
##################################### INITIAL_DRC #######################################
#########################################################################################
compile_fusion -from initial_drc -to initial_drc


report_design        > ${RPT_DIR}/${DESIGN_STAGE}/report_design_initial_drc.rpt
report_qor -summary  > ${RPT_DIR}/${DESIGN_STAGE}/report_qor_initial_drc.rpt
report_constraint -all_violators -max_capacitance -scenarios [all_scenarios] > ${RPT_DIR}/${DESIGN_STAGE}/drc_cap_initial_drc.rpt
report_constraint -all_violators -max_transition  -scenarios [all_scenarios] > ${RPT_DIR}/${DESIGN_STAGE}/drc_tran_initial_drc.rpt


#########################################################################################
##################################### INITIAL_OPTO ######################################
#########################################################################################
compile_fusion -from initial_opto -to initial_opto

report_qor -summary          > ${RPT_DIR}/${DESIGN_STAGE}/report_qor_initial_opto.rpt
check_legality               > ${RPT_DIR}/${DESIGN_STAGE}/check_legality_initial_opto.rpt
report_optimization_history  > ${RPT_DIR}/${DESIGN_STAGE}/report_optimization_history_initial_opto.rpt

#########################################################################################
############################## FINAL_PLACE AND FINAL_OPTO #################################
#########################################################################################
compile_fusion -from final_place -to final_opto

check_legality       > ${RPT_DIR}/${DESIGN_STAGE}/check_legality_final_opto.rpt
report_qor           > ${RPT_DIR}/${DESIGN_STAGE}/report_qor_final_opto.rpt
report_qor -summary  > ${RPT_DIR}/${DESIGN_STAGE}/report_qor_summary_final_opto.rpt
report_constraint -all_violators -max_capacitance -scenarios [all_scenarios] > ${RPT_DIR}/${DESIGN_STAGE}/drc_cap_final_opto.rpt
report_constraint -all_violators -max_transition  -scenarios [all_scenarios] > ${RPT_DIR}/${DESIGN_STAGE}/drc_tran_final_opto.rpt
report_timing -scenarios [all_scenarios] > ${RPT_DIR}/${DESIGN_STAGE}/report_timing_final_opto.rpt
report_area          > ${RPT_DIR}/${DESIGN_STAGE}/report_area_final_opto.rpt
report_power         > ${RPT_DIR}/${DESIGN_STAGE}/report_power_final_opto.rpt
check_pg_connectivity > ${RPT_DIR}/${DESIGN_STAGE}/check_pg_connectivity_final_opto.rpt

save_block -as ${DESIGN_STAGE}

################################################################################
################################################################################
######################## FINISH Floorplan&Placement stage ######################
################################################################################
################################################################################
echo "*************************************************************************"
echo "*************************************************************************"
puts "The ${DESIGN_STAGE} for the ${DESIGN} has been completed."
echo "*************************************************************************"
echo "*************************************************************************"
date
after 5000
#start_gui 
return
