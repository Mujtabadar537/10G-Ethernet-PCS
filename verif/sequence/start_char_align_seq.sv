////////////////////////////////////////////////////////////////////////////////
//
// Filename : start_char_align_seq.sv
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
// 
//
// ///////////////////////////////////////////////////////////////////////////////

class start_char_align_seq extends uvm_sequence#(xgmii_seq_item);

//===============================
// Factory registeration
//===============================
`uvm_object_utils(start_char_align_seq)

//===============================
// Constructor
//===============================
function new(string name = "start_char_align_seq");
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
int start_align;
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
	`uvm_info(get_type_name(), "_________Starting xgmi_tx_sequence_________", UVM_NONE)
	//xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
	// Sending XGMII frames
	repeat(xgmii_frame_count) begin
    		// Sending preamble and SFD(start frame delimeter)
    		repeat(1) begin
        		xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        		start_item(xgmi_frame);
			start_align = $urandom_range(0 , 1) * 4;
			if(start_align == 4) begin
				xgmi_frame.TXD = 64'h5555_55FB_0707_0707;  
        			xgmi_frame.TXC = 8'b0001_1111;
				xgmi_frame.SGNL_OK = 2'b11;
			end
			
			if(start_align == 0) begin
				xgmi_frame.TXD = 64'hD555_5555_5555_55FB;
        			xgmi_frame.TXC = 8'b0000_0001;
				xgmi_frame.SGNL_OK = 2'b11;
			end
        		//xgmi_frame.print_tx("XGMII_PREAMBLE_SFD" , UVM_HIGH);
        		finish_item(xgmi_frame);
    		end
			
		// payload in case of start character at 4th octet
		if(start_align == 4) begin
			xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        		start_item(xgmi_frame);
				xgmi_frame.TXD = {$urandom() , 8'hD5 , 24'h555555};
				xgmi_frame.TXC = 8'b0000_0000;
				xgmi_frame.SGNL_OK = 2'b11;
			finish_item(xgmi_frame);
		end
		// Payload in case of start character at 0th octet
		if(start_align == 0) begin
    			repeat(payload_size) begin
        			xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        			start_item(xgmi_frame);			
				xgmi_frame.TXD = {$urandom() , $urandom()};
        			xgmi_frame.TXC = 8'b0000_0000;
				xgmi_frame.SGNL_OK = 2'b11;
        			//xgmi_frame.print_tx("XGMII_PAYLOAD" , UVM_HIGH);
        			finish_item(xgmi_frame);
    			end
		end

    		// Sending terminate control character
    		repeat(1) begin
        		xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        		start_item(xgmi_frame);
        		xgmi_frame.TXD = 64'h0707_0707_0707_07FD;
        		xgmi_frame.TXC = 8'b1111_1111;
			xgmi_frame.SGNL_OK = 2'b11;
        		//xgmi_frame.print_tx("XGMII_EFD" , UVM_HIGH);
        		finish_item(xgmi_frame);
    		end

    		// Making the link idle again after terminate control character
    		if(back_to_back_frames == 0) begin
    			repeat(30) begin
        			xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        			start_item(xgmi_frame);
        			xgmi_frame.TXD = 64'h0707_0707_0707_0707;
        			xgmi_frame.TXC = 8'b1111_1111;
				xgmi_frame.SGNL_OK = 2'b11;
        			//xgmi_frame.print_tx("XGMII_IDLE" , UVM_HIGH);
        			finish_item(xgmi_frame);
    			end
		end
	end
	`uvm_info(get_type_name(), "_________Ending xgmi_tx_sequence_________", UVM_NONE)
endtask

endclass
