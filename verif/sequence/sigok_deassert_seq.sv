//////////////////////////////////////////////////////////////////////////////////
//
// Filename : sigok_deassert_seq.sv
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
// This sequence deassertes signal ok after link is gained for every packet .
//
// /////////////////////////////////////////////////////////////////////////////////

class sigok_deassert_seq extends uvm_sequence#(xgmii_seq_item);

//===============================
// Factory registeration
//===============================
`uvm_object_utils(sigok_deassert_seq)

//===============================
// Constructor
//===============================
function new(string name = "sigok_deassert_seq");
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

logic [31:0] data_payload;

//===============================
// pre-body method
//===============================
task pre_body();
	// getting number of frames from config_db
	uvm_config_db#(int)::get(null, "", "frame_count", xgmii_frame_count);

	// getting payload size from config_db
	uvm_config_db#(int)::get(null, "", "payload_size", payload_size);
endtask

//=================================
// body method containing stimulus
//=================================
task body();
	`uvm_info(get_type_name(), "_________Starting sgnl_ok sequence_________", UVM_NONE)
        xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        start_item(xgmi_frame);
	xgmi_frame.TXD = 64'h0707_0707_0707_0707;
	xgmi_frame.TXC = 8'b1111_1111;
	xgmi_frame.SGNL_OK = 2'b10;
        finish_item(xgmi_frame);
	`uvm_info(get_type_name(), "_________Ending sgnl_ok sequence_________", UVM_NONE)
endtask

endclass
