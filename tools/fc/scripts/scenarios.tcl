

#Cleanup previous mode, corner and scenarios definitions.
remove_modes -all
remove_corners -all
remove_scenarios -all

#READ TECH FILES ##################################################################
read_parasitic_tech -tlup $TLUPLUS_MAX_FILE -layermap $TLUPLUS_MAP_FILE -name maxTLU
read_parasitic_tech -tlup $TLUPLUS_MIN_FILE -layermap $TLUPLUS_MAP_FILE -name minTLU
read_parasitic_tech -tlup $TLUPLUS_TYP_FILE -layermap $TLUPLUS_MAP_FILE -name typTLU

#CREATE MODE ######################################################################
create_mode func

###################################################################################
################################# Corner FF #######################################
###################################################################################
create_corner best_case
current_corner best_case


set_parasitic_parameters -corner worst_case -early_spec minTLU -late_spec minTLU
set_process_number 1.0
set_process_label fast
set_voltage -object_list VDD 1.16
set_voltage -object_list VSS 0.0
set_temperature -40


###################################################################################
################################# Corner TT #######################################
###################################################################################
create_corner typical_case
current_corner typical_case


set_parasitic_parameters -corner worst_case -early_spec typTLU -late_spec typTLU
set_process_number 1.0
set_process_label typ
set_voltage -object_list VDD 1.05
set_voltage -object_list VSS 0.0
set_temperature 25



###################################################################################
################################# Corner SS #######################################
###################################################################################
create_corner worst_case
current_corner best_case


set_parasitic_parameters -corner worst_case -early_spec maxTLU -late_spec maxTLU
set_process_number 1.0
set_process_label slow
set_voltage -object_list VDD 0.70
set_voltage -object_list VSS 0.0
set_temperature 125


###################################################################################
###################################################################################
################################# CREATE SCENARIOS ################################
###################################################################################
###################################################################################

##SCENARIO FF
create_scenario -name ff_scenario -mode func -corner best_case 
current_scenario ff_scenario

set_operating_conditions -analysis_type on_chip_variation -library [gest_libs *ff1p16vn40c*]
set_scenario_status func::best_case -setup true -hold true

set target_lybrary ".."
set link_library $target_library

##SCENARIO TT
create_scenario -name tt_scenario -mode func -corner typical_case 
current_scenario tt_scenario

set_operating_conditions -analysis_type on_chip_variation -library [gest_libs *tt1p05v25c*]
set_scenario_status func::best_case -setup true -hold true


##SCENARIO SS
create_scenario -name ss_scenario -mode func -corner worst_case 
current_scenario ss_scenario

set_operating_conditions -analysis_type on_chip_variation -library [gest_libs *ss0p7v125c*]
set_scenario_status func::best_case -setup true -hold true


set_scenarios_status -active true {ff_sceanrio tt_scenario ss_scenario}







