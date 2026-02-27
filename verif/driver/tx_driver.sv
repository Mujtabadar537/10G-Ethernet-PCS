////////////////////////////////////////////////////////////////////////////////
//
// Filename : tx_driver.sv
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
// Driver class for XGMII interface .  
//
// ///////////////////////////////////////////////////////////////////////////////

class tx_driver extends uvm_driver#(xgmii_seq_item);

//===============================
// Factory registeration
//===============================
`uvm_component_utils(tx_driver)

//===============================
// Constructor
//===============================
function new(string name = "tx_driver" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//===============================
// Virutal interface handle
//===============================
virtual xgmi_interface xgmi_vif;

//===============================
// XGMI sequence item handle
//===============================
xgmii_seq_item xgmi_frame;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	`uvm_info(get_type_name(), "__________Starting tx_driver build phase__________", UVM_MEDIUM);
	// getting virtual interfce
	if(!(uvm_config_db#(virtual xgmi_interface)::get(this, "", "xgmi_vif", xgmi_vif))) begin
      		`uvm_error(get_type_name(), "Failed to get virtual interface");
    	end
    	else begin
      		`uvm_info(get_type_name(), "Virtual interface recieved successfully", UVM_HIGH);
    	end
	`uvm_info(get_type_name(), "__________Ending tx_driver build phase__________", UVM_MEDIUM);
endfunction

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	super.main_phase(phase);
	`uvm_info(get_type_name() , "__________Starting main phase of tx driver__________" , UVM_MEDIUM)
	
	forever begin
		seq_item_port.get_next_item(xgmi_frame);
		xgmi_frame_drive(xgmi_frame);
		seq_item_port.item_done();
	end
	`uvm_info(get_type_name() , "__________Ending main phase of tx driver__________" , UVM_MEDIUM)
endtask

//===============================
// Driving logic 
//===============================
virtual task xgmi_frame_drive(xgmii_seq_item xgmi_frame);
    bit transfer_successful = 0;

    while (!transfer_successful) begin
        @(posedge xgmi_vif.clk);
        
        if (xgmi_vif.ready === 1) begin
            //Ready is high, so we drive Valid and the Data together
            xgmi_vif.valid  <= 1;
            xgmi_vif.txd    <= xgmi_frame.TXD;
            xgmi_vif.txc    <= xgmi_frame.TXC;
            xgmi_vif.sgnl_ok <= xgmi_frame.SGNL_OK;
            
            transfer_successful = 1; 
        end else begin
            //FIFO is full
            xgmi_vif.valid <= 0;
            `uvm_info(get_type_name() , "Backpressure detected: Holding data", UVM_HIGH)
        end
    end
endtask

endclass
