class valid_tx_frames_test extends pcs_base_test;

//===============================
// Factory registeration
//===============================
`uvm_component_utils(valid_tx_frames_test)

//===============================
// Constructor
//===============================
function new(string name = "valid_tx_frames_test" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//========================================
// sequence to generate valid xgmi frames
//========================================
xgmii_valid_frames_sequence vld_xgmii_frms_seq;
idle_sequence idle_seq;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	`uvm_info(get_type_name(), "__________Starting valid_tx_frames_test build phase__________", UVM_NONE);
	// creating xgmii_valid_frames_sequence
	vld_xgmii_frms_seq = xgmii_valid_frames_sequence::type_id::create("vld_xgmii_frms_seq");
	// creating idle_sequence
	idle_seq = idle_sequence::type_id::create("idle_seq");
	idle_seq.set_idle_count(10);
	`uvm_info(get_type_name(), "__________Ending valid_tx_frames_test build phase__________", UVM_NONE);
endfunction

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	super.main_phase(phase);
	`uvm_info(get_type_name() , "___________valid_tx_frames_test__________" , UVM_NONE)
	phase.raise_objection(this);
		vld_xgmii_frms_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
		idle_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
	phase.drop_objection(this);
endtask

endclass
