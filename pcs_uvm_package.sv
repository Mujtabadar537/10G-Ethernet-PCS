////////////////////////////////////////////////////////////////////////////////
//
// Filename : pcs_uvm_package.sv
// Author : Mujtaba Waseem
//
// No portions of this material may be reproduced in any form without
// the written permission of CoMira Solutions Inc.
//
// All information contained in this document is CoMira Solutions
// private, proprietary and trade secret.
//
// Description
// ===========
// Package contaning UVM files for 10G-PCS 
//
// ///////////////////////////////////////////////////////////////////////////////

package pcs_uvm_package;
	import uvm_pkg::*;
	`include "uvm_macros.svh"
	
	// Sequence and sequence_item
	`include "verif/sequence_item/xgmii_seq_item.sv"
	`include "verif/sequence_item/serdes_seq_item.sv"
  	`include "verif/sequence/idle_sequence.sv"
	`include "verif/sequence/xgmii_valid_frames_seq.sv"
	`include "verif/sequence/error_char_seq.sv"
	`include "verif/sequence/sigok_deassert_seq.sv"
	`include "verif/sequence/xgmii_terminate_char_sequence.sv"
	`include "verif/sequence/start_char_align_seq.sv"
	`include "verif/sequence/invld_ctrl_sequence.sv"
	
	// verification components
	`include "verif/sequencer/tx_sequencer.sv"
	`include "verif/driver/tx_driver.sv"
	`include "verif/monitor/tx_monitor.sv"
	`include "verif/agent/tx_agent.sv"
	`include "verif/monitor/rx_monitor.sv"
	`include "verif/monitor/serdes_monitor.sv"
	`include "verif/agent/rx_agent.sv"
	`include "verif/reference_model/rxpcs_ref_model.sv"
	`include "verif/reference_model/pcs_scoreboard.sv"
	`include "verif/environment/pcs_env.sv"
	
	// sequence to just generate stimulus for error char , terminate char and data(payload)
	`include "verif/sequence/data_seq.sv"
	`include "verif/sequence/terminate_seq.sv"
	`include "verif/sequence/error_seq.sv"
	`include "verif/sequence/start_seq.sv"

	// sequecnes to generate stimulus for fsm transitions to error state 
	`include "verif/sequence/rxd_rxe_fsm_vseq.sv"
	`include "verif/sequence/rxc_rxe_fsm_vseq.sv"

	// test classes 
	`include "verif/tests/pcs_base_test.sv"
	`include "verif/tests/valid_tx_frames_test.sv"
	`include "verif/tests/error_char_injection_test.sv"
	`include "verif/tests/link_reinit_test.sv"
	`include "verif/tests/start_char_alignment_check_test.sv"
	`include "verif/tests/terminate_char_pos_check_test.sv"
	`include "verif/tests/rxc_to_rxe_fsm_test.sv"
	`include "verif/tests/rxd_to_rxe_fsm_test.sv"
	`include "verif/tests/invalid_ctrl_char_test.sv"
endpackage
