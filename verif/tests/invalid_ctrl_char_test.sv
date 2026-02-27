class invalid_ctrl_char_test extends pcs_base_test;

//===============================
// Factory registeration
//===============================
`uvm_component_utils(invalid_ctrl_char_test)

//===============================
// Constructor
//===============================
function new(string name = "invalid_ctrl_char_test" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//========================================
// sequence to generate valid xgmi frames
//========================================
invld_ctrl_sequence invld_ctrl_seq;
idle_sequence idle_seq;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	// creating xgmii_valid_frames_sequence
	invld_ctrl_seq = invld_ctrl_sequence::type_id::create("invld_ctrl_seq");
	// creating idle_sequence
	idle_seq = idle_sequence::type_id::create("idle_seq");
	idle_seq.set_idle_count(10);
endfunction

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	super.main_phase(phase);
	`uvm_info(get_type_name() , "___________invalid_ctrl_char_test__________" , UVM_NONE)
	phase.raise_objection(this);
		invld_ctrl_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
		idle_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
	phase.drop_objection(this);
endtask

endclass
