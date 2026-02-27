class link_reinit_test extends pcs_base_test;

//===============================
// Factory registeration
//===============================
`uvm_component_utils(link_reinit_test)

//===============================
// Constructor
//===============================
function new(string name = "link_reinit_test" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//========================================
// sequence to generate valid xgmi frames
//========================================
sigok_deassert_seq sigok_dassrt_seq;
idle_sequence linkup_seq;
idle_sequence idle_seq;
xgmii_valid_frames_sequence vld_xgmii_frms_seq;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	`uvm_info(get_type_name(), "__________Starting link_reinit_test build phase__________", UVM_NONE);
	// creating xgmii_valid_frames_sequence
	sigok_dassrt_seq = sigok_deassert_seq::type_id::create("sigok_dassrt_seq");

	// creating idle_sequence
	linkup_seq = idle_sequence::type_id::create("linkup_seq");
	idle_seq = idle_sequence::type_id::create("linkup_seq");

	// creating xgmii_valid_frames_sequence
	vld_xgmii_frms_seq = xgmii_valid_frames_sequence::type_id::create("vld_xgmii_frms_seq");
	
	//setting idle count for second linkup
	linkup_seq.set_idle_count(200);
	// idles to be sent after all frames are sent
	idle_seq.set_idle_count(10);
	`uvm_info(get_type_name(), "__________Ending link_reinit_test build phase__________", UVM_NONE);
endfunction

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	super.main_phase(phase);
	`uvm_info(get_type_name() , "___________link_reinit_test__________" , UVM_NONE)
	phase.raise_objection(this);
		// starting seq to deassert SIGNAL_OK
		sigok_dassrt_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
		// starting linkup sequence 
		linkup_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
		// sending valid frames after 2nd linkup
		vld_xgmii_frms_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
		// sending idles
		idle_seq.start(pcs10g_env.tx_agnt.tx_sqncr);
	phase.drop_objection(this);
endtask

endclass
