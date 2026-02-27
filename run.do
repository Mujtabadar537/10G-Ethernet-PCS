# Setup Environment
vdel -all -lib work
vlib work
vmap work work

# Define Paths (Using relative paths is cleaner for sharing code)
set UVM_SRC "/home/comira/Desktop/Mujtaba/modelsim_ase/verilog_src/uvm-1.2/src"
set BIN_PATH "/home/comira/Desktop/Mujtaba/modelsim_ase/bin"
set PRJ_PATH "/home/comira/Desktop/Mujtaba/10G_pcs_verification"
set RTL_DIR  "/home/comira/Desktop/Mujtaba/10G_pcs_verification/rtl"
set VERIF_DIR "/home/comira/Desktop/Mujtaba/10G_pcs_verification/verif"

# Compilation
# 1. UVM Package
vlog -sv -mfcu +define+UVM_NO_DPI +incdir+$UVM_SRC $UVM_SRC/uvm_pkg.sv

# 2. RTL Files (Scanning the rtl directory)
vlog -sv -work work +incdir+$UVM_SRC +incdir+$RTL_DIR $RTL_DIR/*.svp

# 3. Verification Components
# We add +incdir+ for every subdirectory so `include statements work correctly
vlog -sv -work work \
     +incdir+$UVM_SRC \
     +incdir+$VERIF_DIR \
     +incdir+$VERIF_DIR/environment \
     +incdir+$VERIF_DIR/agent \
     +incdir+$VERIF_DIR/sequence \
     +incdir+$VERIF_DIR/interface \
     +incdir+$VERIF_DIR/sequence_item \
     +incdir+$VERIF_DIR/sequencer \
     +incdir+$VERIF_DIR/driver	\
     +incdir+$VERIF_DIR/monitor \
     +incdir+$VERIF_DIR/reference_model \
     +incdir+$VERIF_DIR/tests	\
     +incdir+$VERIF_DIR/tb_top \
     $PRJ_PATH/pcs_uvm_package.sv

# 4. Top Level Testbench
vlog -sv -work work +incdir+$UVM_SRC +incdir+$VERIF_DIR $VERIF_DIR/tb_top/pcs_tb_top.sv

#Regression lists 
set fsm_error_transition_regress {
    rxd_to_rxe_fsm_test
    rxc_to_rxe_fsm_test
    error_char_injection_test
}

#set pcs_regress {
#    valid_tx_frames_test
#    terminate_char_pos_check_test
#    start_char_alignment_check_test
#    link_reinit_test
#    invalid_ctrl_char_test
#}

set pcs_regress {
    link_reinit_test
}

# Running regression
foreach test $pcs_regress {
    set current_log "${test}.log"
    
    transcript file $current_log
    
    puts "----------------------------------------------------"
    puts "STARTING TEST: $test"
    puts "----------------------------------------------------"

    vsim -c -voptargs=+acc -onfinish stop -l $current_log umac10l1p5c1 \
        +UVM_TESTNAME=$test \
        +FRAME_COUNT=10 +BACK_TO_BACK=1 \
        +PAYLOAD_SIZE=1 +UVM_VERBOSITY=UVM_NONE \
        work.pcs_tb_top \
        -do "run -all; quit -sim"
 	
    
    #vcd2wlf $BIN_PATH/wave_dump.vcd $BIN_PATH/wave_dump.wlf
    #add wave -recursive
    #run -all
    # Stop transcripting for this test and end simulation
    transcript file "" 
    #quit -sim
}

puts "Regression Complete."
