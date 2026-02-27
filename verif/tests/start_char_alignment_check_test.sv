class start_char_alignment_check_test extends pcs_base_test;

//===============================
// Factory registeration
//===============================
`uvm_component_utils(start_char_alignment_check_test)

//===============================
// Constructor
//===============================
function new(string name = "start_char_alignment_check_test" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//========================================
// sequence to generate valid xgmi frames
//========================================
start_char_align_seq start_char_seq;
idle_sequence idle_seq;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	`uvm_info(get_type_name(), "__________Starting start_char_alignment_check_test build phase__________", UVM_NONE);
	start_char_seq = start_char_align_seq::type_id::create("start_char_seq");
	idle_seq = idle_sequence::type_id::create("idle_seq");
	idle_seq.set_idle_count(10);
	`uvm_info(get_type_name(), "__________Ending start_char_alignment_check_test build phase__________", UVM_NONE);
endfunction

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	super.main_phase(phase);
	`uvm_info(get_type_name() , "___________start_char_alignment_check_test__________" , UVM_NONE)
	phase.raise_objection(this);
	start_char_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
	idle_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
	phase.drop_objection(this);
endtask

endclass
