class rxc_to_rxe_fsm_test extends pcs_base_test;

//===============================
// Factory registeration
//===============================
`uvm_component_utils(rxc_to_rxe_fsm_test)

//===============================
// Constructor
//===============================
function new(string name = "rxc_to_rxe_fsm_test" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//========================================
// sequence to generate valid xgmi frames
//========================================
rxc_rxe_fsm_vseq rxc_rxe;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	`uvm_info(get_type_name(), "__________Starting rxc_to_rxe_fsm_test build phase__________", UVM_NONE);
	// creating xgmii_valid_frames_sequence
	rxc_rxe = rxc_rxe_fsm_vseq::type_id::create("rxc_rxe");
	`uvm_info(get_type_name(), "__________Ending rxc_to_rxe_fsm_test build phase__________", UVM_NONE);
endfunction

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	super.main_phase(phase);
	`uvm_info(get_type_name() , "___________rxc_to_rxe_fsm_test__________" , UVM_NONE)
	phase.raise_objection(this);
		rxc_rxe.sequencer = pcs10g_env.tx_agnt.tx_sqncr;
		rxc_rxe.start(null);
	phase.drop_objection(this);
endtask

endclass
