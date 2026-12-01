###############################################################################
# Tech Files Variables
###############################################################################

set TECH_FILE           "${TECH_DIR}/saed32nm_1p9m.tf"
set REFERENCE_LIBRARY   [list \
    "${NDM_DIR}/saed32lvt_c.ndm" \
    "${NDM_DIR}/saed32lvt.ndm"]

#-----------------------------------------------------------------------------------------------
# TLU plus file (similar to captable)
set TLUPLUS_TYP_FILE   "${TECH_DIR}/saed32nm_1p9m_nominal.tluplus"
set TLUPLUS_MAX_FILE   "${TECH_DIR}/saed32nm_1p9m_Cmax.tluplus"
set TLUPLUS_MIN_FILE   "${TECH_DIR}/saed32nm_1p9m_Cmin.tluplus"
set TLUPLUS_MAP_FILE   "${TECH_DIR}/saed32nm_1p9m_layer.map"
