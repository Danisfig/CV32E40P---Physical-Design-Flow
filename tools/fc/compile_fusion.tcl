# -----------------------------------------------------------------------------
#Id: compile.fuison.tcl_2026-10-22_by_DanielleFigueiredo
#
# Project: CI Expert/UFCG - Physical Design Track
# Version: 11_04_2026 0.2logi
# -----------------------------------------------------------------------------



compile_fusion -from initial_map -to initial_map
report_unloaded_registers
report_clock_gating           > ${RPT_DIR}/${DESIGN_STAGE}/report_clock_gating_initialmap.rpt
report_design                 > ${RPT_DIR}/${DESIGN_STAGE}/report_design.rpt
report_qor                    > ${RPT_DIR}/${DESIGN_STAGE}/report_qor.rpt



write_verilog ${OUT_DIR}/${DESIGN}.v
save_block -as initial_map

# Make a copy of last stage block and rename to the new stage ###########################

set PREV_STAGE "initial_map"
set DESIGN_STAGE "floorplan"
# Make a copy of last stage block and rename to the new stage
copy_block             -from ${PREV_STAGE} \
                       -to ${DESIGN_STAGE}
# Set the copy as the current design to work
current_block          ${DESIGN_STAGE}

save_block              -as ${DESIGN_STAGE} \
                        -compress   

############################  FLOORPLAN  ##############################################

compile_fusion -from logic_opto -to logic_opto
create_test_protocol
set_app_option -name dft.insertion_post_logic_opto -value true

file mkdir ${RPT_DIR}/${DESIGN_STAGE}
report_clock_gating           > ${RPT_DIR}/${DESIGN_STAGE}/report_clock_gating_initialmap.rpt
report_design                 > ${RPT_DIR}/${DESIGN_STAGE}/report_design.rpt
report_qor                    > ${RPT_DIR}/${DESIGN_STAGE}/report_qor.rpt

#########################################################################################
#################################### POWER GRID (PG) ####################################
#########################################################################################

# 1. PATTERNS
create_pg_ring_pattern ring_pattern \
    -horizontal_layer M9 -horizontal_width {1} -horizontal_spacing {1} \
    -vertical_layer M8   -vertical_width {1}   -vertical_spacing {1} \
    -track_alignment auto

set_pg_strategy core_ring \
   -pattern {{name: ring_pattern} \
   {nets: {VDD VSS}} {offset: {2 2}}} \
   -core

compile_pg -strategies core_ring -via_rule auto


create_pg_std_cell_conn_pattern rail_pattern \
    -layers {M1} \
    -rail_width {0.06}

set_pg_strategy M1_rails \
                 -pattern   { {name: rail_pattern} {nets: {VDD VSS}}} \
                 -extension  {{stop: inermost_ring} } \
                 -core

compile_pg -strategies M1_rails -via_rule auto

####### PG MESH 2
create_pg_mesh_pattern pg_mesh2 -layers { {{vertical_layer: M2 } {width: 0.15} {spacing: 3} {pitch: 4} {trim: true} }}  -via_rule {}
set_pg_strategy  pg_strategy2  -core  -pattern {{pattern: pg_mesh2}{nets: {VSS VDD }} } -extension {{stop: inermost_ring}}
compile_pg -strategies pg_strategy2 -ignore_drc


####### PG MESH 3
create_pg_mesh_pattern pg_mesh3 -layers { {{horizontal_layer: M3} {width: 0.4} {spacing: 5} {pitch: 10} {trim: true}}} -via_rule {}
set_pg_strategy  pg_strategy3  -core  -pattern {{pattern: pg_mesh3}{nets: {VSS VDD }} } -extension {{stop: outermost_ring}}
compile_pg -strategies pg_strategy3 


####### PG MESH 4
create_pg_mesh_pattern pg_mesh4 -layers { {{vertical_layer: M4 } {width: 0.5} {spacing: 3} {pitch: 5} {trim: true} }}  -via_rule {}
set_pg_strategy  pg_strategy4  -core  -pattern {{pattern: pg_mesh4}{nets: {VSS VDD }} } -extension {{stop: outermost_ring}}
compile_pg -strategies pg_strategy4 -via_rule auto -ignore_drc

check_pg_drc                 > ${RPT_DIR}/${DESIGN_STAGE}/check_pg_drc.rpt
check_pg_connectivity        > ${RPT_DIR}/${DESIGN_STAGE}/check_pg_connectivity.rpt






#######################################################################################
compile_fusion -from initial_place -to initial_place
# review layout: buffering aware timing driven placement
all_high_transitive_fanout -nets -threshold 100


set DESIGN_STAGE "placement"
file mkdir ${RPT_DIR}/${DESIGN_STAGE}
report_design                > ${RPT_DIR}/${DESIGN_STAGE}/report_design_initialplace.rpt
report_clock_gating           > ${RPT_DIR}/${DESIGN_STAGE}/report_clock_gating_initialmap.rpt
report_qor                    > ${RPT_DIR}/${DESIGN_STAGE}/report_qor.rpt


#######################################################################################
compile_fusion -from initial_drc -to initial_drc
report_design                > ${RPT_DIR}/${DESIGN_STAGE}/report_design_initialdrc.rpt


# cell count should have increased
all_high_transitive_fanout -nets -threshold 100
all_high_transitive_fanout -nets -threshold 40
get_scan_chain_count
# GUI: bring up congestion map
# This will run: report_congestion -rerun_global_router

#######################################################################################
compile_fusion -from initial_opto -to initial_opto
get_scan_chain_count
# GUI: visualize scan chains
check_legality               > ${RPT_DIR}/${DESIGN_STAGE}/check_legality_initialopto.rpt
report_optimization_history  > ${RPT_DIR}/${DESIGN_STAGE}/report_optimization_history_initialopto.rpt




#######################################################################################
compile_fusion -from final_place -to final_place
# review layout: final placement, placement legalized
check_legality            > ${RPT_DIR}/${DESIGN_STAGE}/check_legality_finalplace.rpt
report_qor -summary       > ${RPT_DIR}/${DESIGN_STAGE}/report_qor_finalplace.rpt
report_power              > ${RPT_DIR}/${DESIGN_STAGE}/report_power_finalplace.rpt





#######################################################################################
compile_fusion -from final_opto -to final_opto
report_power              > ${RPT_DIR}/${DESIGN_STAGE}/report_power_finalopto.rpt
report_qor -summary       > ${RPT_DIR}/${DESIGN_STAGE}/report_qor_finalopto.rpt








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
