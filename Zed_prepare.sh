#!/bin/bash
# should run as ./shell.sh

ORIG=zc702
DEST=zedboard
PFM=${ORIG}_base
ORIG_TCL=vivado/${PFM}_xsa.tcl
DEST_TCL=vivado/${PFM//${ORIG}/${DEST}}_xsa.tcl
URL=https://github.com/Xilinx/Vitis_Embedded_Platform_Source.git

PATCH=$(cat <<EOF

# WARNING: UNOFFICIAL! - extracted from Vivado tcl console by hand
# Reconfigure ${ORIG} to ${DEST}
############################################################################################################################
	set_property board_part em.avnet.com:zed:part0:1.4 [current_project]
	reset_property board_connections [get_projects ${DEST}_base]
	report_ip_status -name ip_status
	upgrade_ip [get_ips  {${DEST}_base_ps7_0 ${DEST}_base_clk_wiz_0_0 ${DEST}_base_proc_sys_reset_41MHz_0 ${DEST}_base_proc_sys_reset_166MHz_0 ${DEST}_base_proc_sys_reset_50MHz_0 ${DEST}_base_proc_sys_reset_142MHz_0 ${DEST}_base_proc_sys_reset_100MHz_0 ${DEST}_base_proc_sys_reset_200MHz_0}]
	export_ip_user_files -of_objects [get_ips {${DEST}_base_ps7_0 ${DEST}_base_clk_wiz_0_0 ${DEST}_base_proc_sys_reset_41MHz_0 ${DEST}_base_proc_sys_reset_166MHz_0 ${DEST}_base_proc_sys_reset_50MHz_0 ${DEST}_base_proc_sys_reset_142MHz_0 ${DEST}_base_proc_sys_reset_100MHz_0 ${DEST}_base_proc_sys_reset_200MHz_0}] -no_script -sync -force -quiet
	set_property synth_checkpoint_mode None [get_files ./${DEST}_base_vivado/${DEST}_base.srcs/sources_1/bd/${DEST}_base/${DEST}_base.bd]
	generate_target all [get_files ./${DEST}_base_vivado/${DEST}_base.srcs/sources_1/bd/${DEST}_base/${DEST}_base.bd]
	export_ip_user_files -of_objects [get_files ./${DEST}_base_vivado/${DEST}_base.srcs/sources_1/bd/${DEST}_base/${DEST}_base.bd] -no_script -sync -force -quiet
	export_simulation -of_objects [get_files ./${DEST}_base_vivado/${DEST}_base.srcs/sources_1/bd/${DEST}_base/${DEST}_base.bd] -directory ./${DEST}_base_vivado/${DEST}_base.ip_user_files/sim_scripts -ip_user_files_dir ./${DEST}_base_vivado/${DEST}_base.ip_user_files -ipstatic_source_dir ./${DEST}_base_vivado/${DEST}_base.ip_user_files/ipstatic -lib_map_path [list {modelsim=./${DEST}_base_vivado/${DEST}_base.cache/compile_simlib/modelsim} {questa=./${DEST}_base_vivado/${DEST}_base.cache/compile_simlib/questa} {riviera=./${DEST}_base_vivado/${DEST}_base.cache/compile_simlib/riviera} {activehdl=./${DEST}_base_vivado/${DEST}_base.cache/compile_simlib/activehdl}] -use_ip_compiled_libs -force -quiet
	report_ip_status -name ip_status
	set_property -dict [list CONFIG.preset {ZedBoard}] [get_bd_cells ps7]
	delete_bd_objs [get_bd_nets xlconcat_0_dout] [get_bd_intf_nets axi_interconnect_0_M00_AXI]
	set_property -dict [list CONFIG.PCW_USE_S_AXI_HP0 {1} CONFIG.PCW_USE_FABRIC_INTERRUPT {1} CONFIG.PCW_IRQ_F2P_INTR {1}] [get_bd_cells ps7]
	apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config { Clk_master {/clk_wiz_0/clk_out1 (100 MHz)} Clk_slave {/clk_wiz_0/clk_out1 (100 MHz)} Clk_xbar {/clk_wiz_0/clk_out1 (100 MHz)} Master {/axi_vip_0/M_AXI} Slave {/ps7/S_AXI_HP0} ddr_seg {Auto} intc_ip {/interconnect_axifull} master_apm {0}}  [get_bd_intf_pins ps7/S_AXI_HP0]
	connect_bd_net [get_bd_pins xlconcat_0/dout] [get_bd_pins ps7/IRQ_F2P]
############################################################################################################################

EOF
)


CWD=${PWD}
if [ -n ${XILINX_VIVADO+x} ]; then
	if [ -f /opt/Xilinx/Vitis/2019.2/settings64.sh ]; then
		source /opt/Xilinx/Vitis/2019.2/settings64.sh
	else
		echo You must setup Vivado environment variables.
		exit
	fi
fi
git clone ${URL} > /dev/null 2> /dev/null
cd $(basename $URL .git)
git checkout 2019.2 > /dev/null 2> /dev/null
git reset --hard > /dev/null
git clean -fd > /dev/null
cd Xilinx_Official_Platforms/${PFM}

sed -i "s/${ORIG}/${DEST}/" Makefile
sed -i "s/the ${ORIG}.*\"/${DEST}.\"/" scripts/${PFM}_pfm.tcl
mv scripts/${PFM}_pfm.tcl scripts/${PFM//${ORIG}/${DEST}}_pfm.tcl
sed -i "s/${ORIG}/${DEST}/" vivado/src/a9/xrt/image/platform_desc.txt

sed -i "s/${ORIG}/${DEST}/g" ${ORIG_TCL}
sed -i "s/\*:${DEST}:\*/\*:${ORIG}:\*/" ${ORIG_TCL}
sed -i "s/CONFIG.preset {${DEST}}/CONFIG.preset {${ORIG^^}}/" ${ORIG_TCL}

N=$(grep -n 'create_root_design ""' ${ORIG_TCL} | cut -f1 -d ":")
head -n ${N} ${ORIG_TCL} > ${DEST_TCL}
printf "${PATCH}\n" >> ${DEST_TCL}
tail -n +$((${N}+1)) ${ORIG_TCL} >> ${DEST_TCL}
rm ${ORIG_TCL}
make -v > /dev/null 2> /dev/null || sudo apt install build-essential -y
make xsa
cp ${DEST_TCL//_xsa.tcl/.xsa} ${CWD}
cd ${CWD}
