class rxc_rxe_fsm_vseq extends uvm_sequence;

//===============================
// Factory registeration
//===============================
`uvm_object_utils(rxc_rxe_fsm_vseq)

//===============================
// Constructor
//===============================
function new(string name = "rxc_rxe_fsm_vseq");
	super.new(name);
endfunction

//===============================
// Sequence handles 
//===============================
data_seq data_char;
terminate_seq terminate_char;
error_seq error_char;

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
endtask

//===============================
// Squence body 
//===============================
task body();
	data_char.start(sequencer);
	terminate_char.start(sequencer);
	error_char.start(sequencer);
endtask


endclass
