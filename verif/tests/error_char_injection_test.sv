class error_char_injection_test extends pcs_base_test;

//===============================
// Factory registeration
//===============================
`uvm_component_utils(error_char_injection_test)

//===============================
// Constructor
//===============================
function new(string name = "error_char_injection_test" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//========================================
// sequence to generate valid xgmi frames
//========================================
error_char_seq err_inject_seq;
idle_sequence idle_seq;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	`uvm_info(get_type_name(), "__________Starting error_char_injection_test build phase__________", UVM_NONE);
	// creating error_char_seq
	err_inject_seq = error_char_seq::type_id::create("err_inject_seq");
	// creating idle_sequence
	idle_seq = idle_sequence::type_id::create("idle_seq");
	idle_seq.set_idle_count(10);
	`uvm_info(get_type_name(), "__________Ending error_char_injection_test build phase__________", UVM_NONE);
endfunction

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	super.main_phase(phase);
	`uvm_info(get_type_name() , "___________error_char_injection_test__________" , UVM_NONE)
	phase.raise_objection(this);
		err_inject_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
		idle_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
	phase.drop_objection(this);
endtask

endclass
