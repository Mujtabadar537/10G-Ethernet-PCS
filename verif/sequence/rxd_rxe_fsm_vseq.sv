class rxd_rxe_fsm_vseq extends uvm_sequence;

//===============================
// Factory registeration
//===============================
`uvm_object_utils(rxd_rxe_fsm_vseq)

//===============================
// Constructor
//===============================
function new(string name = "rxd_rxe_fsm_vseq");
	super.new(name);
endfunction

//===============================
// Sequence handles 
//===============================
data_seq data_char;
terminate_seq terminate_char;
error_seq error_char;
start_seq start_char;

//===============================
// Sequencer handles 
//===============================
tx_sequencer sequencer;

//===============================
// pre body
//===============================
task pre_body();
	data_char = data_seq::type_id::create("data_char");
	terminate_char = terminate_seq::type_id::create("terminate_char");
	error_char = error_seq::type_id::create("error_char");
	start_char = start_seq::type_id::create("start_char");
endtask

//===============================
// Squence body 
//===============================
task body();
	// sending start character by setting xgmii_frame_count as 20 (this will check the condition when /S/ arrive after /S/)
	start_char.start(sequencer);
	// sending error character by staying in RX_D state (this will check that /E/ arrive after /S/)
	error_char.start(sequencer); 
endtask


endclass
