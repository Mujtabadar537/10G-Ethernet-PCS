//////////////////////////////////////////////////////////////////////////////////
//
// Filename : invld_ctrl_sequence.sv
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
// This sequence generates valid XGMII frames . It sends complete xgmi frame in the
// following format sfd --> premable + /S/ --> payload --> /T/ .
//
// /////////////////////////////////////////////////////////////////////////////////

class invld_ctrl_sequence extends uvm_sequence#(xgmii_seq_item);

//===============================
// Factory registeration
//===============================
`uvm_object_utils(invld_ctrl_sequence)

//===============================
// Constructor
//===============================
function new(string name = "invld_ctrl_sequence");
	super.new(name);
endfunction

//===============================
// XGMI sequence item handle
//===============================
xgmii_seq_item xgmi_frame;

//===============================
// Argument variables
//===============================
int xgmii_frame_count;
int payload_size;
int back_to_back_frames;

//===============================
// pre-body method
//===============================
task pre_body();
	// getting number of frames from config_db
	uvm_config_db#(int)::get(null, "", "frame_count", xgmii_frame_count);

	// getting payload size from config_db
	uvm_config_db#(int)::get(null, "", "payload_size", payload_size);

	// tells us that frames are sent in back-to-back manner or not 
	uvm_config_db#(int)::get(null, "", "back_to_back_frames", back_to_back_frames);
endtask

//=================================
// body method containing stimulus
//=================================
task body();
	`uvm_info(get_type_name(), "_________Starting invld_ctrl_sequence_________", UVM_NONE)
	xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
	repeat(xgmii_frame_count) begin
        	//xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        	start_item(xgmi_frame);
		xgmi_frame.TXD = 64'hDEAD_BEEF_DEAD_BEEF;
       	 	xgmi_frame.TXC = 8'b1111_1111;
		xgmi_frame.SGNL_OK = 2'b11;
        	finish_item(xgmi_frame);
	end

	// Making the link idle again after terminate control character if back_to_back is 0 
    	repeat(30) begin
        	//xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        	start_item(xgmi_frame);
        	xgmi_frame.TXD = 64'h0707_0707_0707_0707;
        	xgmi_frame.TXC = 8'b1111_1111;
		xgmi_frame.SGNL_OK = 2'b11;
        	//xgmi_frame.print_tx("XGMII_IDLE" , UVM_HIGH);
        	finish_item(xgmi_frame);
	end
	`uvm_info(get_type_name(), "_________Ending invld_ctrl_sequence_________", UVM_NONE)
endtask

endclass
