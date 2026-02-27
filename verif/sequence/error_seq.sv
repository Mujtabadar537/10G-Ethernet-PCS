//////////////////////////////////////////////////////////////////////////////////
//
// Filename : error_seq.sv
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
// This sequence just sends error N number of error character blocks .
// 
//
// /////////////////////////////////////////////////////////////////////////////////

class error_seq extends uvm_sequence#(xgmii_seq_item);

//===============================
// Factory registeration
//===============================
`uvm_object_utils(error_seq)

//===============================
// Constructor
//===============================
function new(string name = "error_seq");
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

logic [31:0] data_payload;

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
	`uvm_info(get_type_name(), "_________Starting error sequence_________", UVM_NONE)
	xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
	// Sending XGMII frames
	repeat(1) begin
    		repeat(1) begin
        		//xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        		start_item(xgmi_frame);		
			xgmi_frame.TXD = 64'hFEFEFEFEFEFEFEFE;
			xgmi_frame.TXC = 8'b1111_1111;
			xgmi_frame.SGNL_OK = 2'b11;
        		//xgmi_frame.print_tx("XGMII_PAYLOAD" , UVM_HIGH);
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
	end
	`uvm_info(get_type_name(), "_________Ending error sequence_________", UVM_NONE)
endtask

endclass
