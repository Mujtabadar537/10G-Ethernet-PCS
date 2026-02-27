////////////////////////////////////////////////////////////////////////////////
//
// Filename : xgmii_terminate_char_sequence.sv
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
// This sequence sends terminate character one by one on every octet of TXD .
//
///////////////////////////////////////////////////////////////////////////////////

class xgmii_terminate_char_sequence extends uvm_sequence#(xgmii_seq_item);

//===============================
// Factory registeration
//===============================
`uvm_object_utils(xgmii_terminate_char_sequence)

//===============================
// Constructor
//===============================
function new(string name = "xgmii_terminate_char_sequence");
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
int terminate_pos;
int back_to_back_frames;

//===============================
// Pre-body method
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
// Body method containing stimulus
//=================================
task body();
	`uvm_info(get_type_name(), "_________Starting xgmi_terminate_char_sequence_________", UVM_NONE)
	xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
	// Sending XGMII frames
	repeat(xgmii_frame_count) begin
    		// Sending preamble and SFD(start frame delimeter)
    		repeat(1) begin
        		//xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        		start_item(xgmi_frame);
			xgmi_frame.TXD = 64'hD555_5555_5555_55FB;
        		xgmi_frame.TXC = 8'b0000_0001;
			xgmi_frame.SGNL_OK = 2'b11;
        		finish_item(xgmi_frame);
    		end
			
		// Payload in case of start character at 1st octet
    		repeat(payload_size) begin
        		//xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        		start_item(xgmi_frame);			
			xgmi_frame.TXD = {$urandom() , $urandom()};
        		xgmi_frame.TXC = 8'b0000_0000;
			xgmi_frame.SGNL_OK = 2'b11;
        		//xgmi_frame.print_tx("XGMII_PAYLOAD" , UVM_HIGH);
        		finish_item(xgmi_frame);
    		end

    		// Sending terminate control character
    		repeat(1) begin
        		//xgmi_frame = xgmii_seq_item::type_id::create("xgmi_frame");
        		start_item(xgmi_frame);
			terminate_pos = $urandom_range(0 , 7);// randomizing position of /T/ on TXD
			case(terminate_pos)
				0: begin
					xgmi_frame.TXD = 64'h0707_0707_0707_07FD;
					xgmi_frame.TXC = 8'b1111_1111;
				end
				1: begin 
					xgmi_frame.TXD = 64'h0707_0707_0707_FDDE;
					xgmi_frame.TXC = 8'b1111_1110;
				end
				2: begin 
					xgmi_frame.TXD = 64'h0707_0707_07FD_DEAD;
					xgmi_frame.TXC = 8'b1111_1100;
				end
				3: begin
					xgmi_frame.TXD = 64'h0707_0707_FDDE_ADBE;
					xgmi_frame.TXC = 8'b1111_1000;
				end
				4: begin 
					xgmi_frame.TXD = 64'h0707_07FD_DEAD_BEEF;
					xgmi_frame.TXC = 8'b1111_0000;
				end
				5: begin 
					xgmi_frame.TXD = 64'h0707_FDDE_ADBE_EFDE;
					xgmi_frame.TXC = 8'b1110_0000;
				end
				6: begin 
					xgmi_frame.TXD = 64'h07FD_DEAD_BEEF_DEAD;
					xgmi_frame.TXC = 8'b1100_0000;
				end
				7: begin 
					xgmi_frame.TXD = 64'hFDDE_ADBE_EFDE_ADBE;
					xgmi_frame.TXC = 8'b1000_0000;
				end
			endcase
			xgmi_frame.SGNL_OK = 2'b11;
        		//xgmi_frame.print_tx("XGMII_EFD" , UVM_HIGH);
        		finish_item(xgmi_frame);
    		end

    		// Making the link idle again after terminate control character if back_to_back is 0
    		if(back_to_back_frames == 0) begin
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
	end

	`uvm_info(get_type_name(), "_________Ending xgmi_terminate_char_sequence_________", UVM_NONE)
endtask

endclass
