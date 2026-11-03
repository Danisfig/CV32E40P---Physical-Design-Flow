export DESIGN_RTL_DIR="/home/danielle.figueiredo/backend/rtl"

vcs -R -full64 -sverilog -debug_access+all -kdb -gui -f ../../rtl/cv32e40p_manifest.flist -top tb_top -o simv
