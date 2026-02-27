////////////////////////////////////////////////////////////////////////////////
//
// Filename : idle_sequence.sv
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
// This sequence establishes the link by sending idle frames .
//
// ///////////////////////////////////////////////////////////////////////////////

class idle_sequence extends uvm_sequence#(xgmii_seq_item);

//===============================
// Factory registeration
//===============================
`uvm_object_utils(idle_sequence)

//===============================
// Constructor
//===============================
function new(string name = "idle_sequence");
	super.new(name);
endfunction

//===============================
// XGMI sequence item handle
//===============================
xgmii_seq_item xgmi_frame;
int idle_count;

//=================================
// body method containing stimulus
//=================================
task body();
	`uvm_info(get_type_name(), "_________Starting idle_sequence_________", UVM_NONE)
	xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
	// Establishing link between TX and RX
	repeat(idle_count) begin
		//xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
		//inter frame
		start_item(xgmi_frame);
		xgmi_frame.TXD = 64'h0707_0707_0707_0707;
		xgmi_frame.TXC = 8'b1111_1111;
		xgmi_frame.SGNL_OK = 2'b11;
		xgmi_frame.print_tx("XGMII_IDLE" , UVM_DEBUG);
		finish_item(xgmi_frame);
	end
	`uvm_info(get_type_name(), "_________Ending idle_sequence_________", UVM_NONE)
endtask

//==========================================================
// function to control number of idles from test classes
//==========================================================
function void set_idle_count(int count);
	idle_count = count;
endfunction

endclass
