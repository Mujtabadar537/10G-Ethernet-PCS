class terminate_char_pos_check_test extends pcs_base_test;

//===============================
// Factory registeration
//===============================
`uvm_component_utils(terminate_char_pos_check_test)

//===============================
// Constructor
//===============================
function new(string name = "terminate_char_pos_check_test" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//========================================
// sequence to generate valid xgmi frames
//========================================
xgmii_terminate_char_sequence terminate_char_seq;
idle_sequence idle_seq;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	`uvm_info(get_type_name(), "__________Starting terminate_char_pos_check_test build phase__________", UVM_NONE);
	terminate_char_seq = xgmii_terminate_char_sequence::type_id::create("terminate_char_seq");
	idle_seq = idle_sequence::type_id::create("idle_seq");
	idle_seq.set_idle_count(10);
	`uvm_info(get_type_name(), "__________Ending terminate_char_pos_check_test build phase__________", UVM_NONE);
endfunction

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	super.main_phase(phase);
	`uvm_info(get_type_name() , "___________terminate_char_pos_check_test__________" , UVM_NONE)
	phase.raise_objection(this);
		terminate_char_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
		idle_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
	phase.drop_objection(this);
endtask

endclass
