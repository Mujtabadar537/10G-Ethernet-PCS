////////////////////////////////////////////////////////////////////////////////
//
// Filename : rx_monitor.sv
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
// This monitor captures RX packets on PCS . 
//
// ///////////////////////////////////////////////////////////////////////////////

class rx_monitor extends uvm_monitor;

//===============================
// Factory registeration
//===============================
`uvm_component_utils(rx_monitor)

//===============================
// Constructor
//===============================
function new(string name = "rx_monitor" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//===============================
// Virutal interface handle
//===============================
virtual xgmi_interface xgmi_vif;

//===============================
// XGMI sequence item handle
//===============================
xgmii_seq_item xgmi_item;

//===================================================
// Analysis port for sending RX frames to scoreboard
//===================================================
uvm_analysis_port #(xgmii_seq_item) rx_analysis_port;
uvm_analysis_port #(xgmii_seq_item) rxref_analysis_port;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	// creating xgmi item
	xgmi_item = xgmii_seq_item::type_id::create("xgmi_item");
	
	// creating analysis port
	rx_analysis_port = new("rx_analysis_port" , this);
	rxref_analysis_port = new("rxref_analysis_port" , this);
	
	// getting vitual interface
	if(!uvm_config_db#(virtual xgmi_interface)::get(this , "" , "xgmi_vif" , xgmi_vif)) begin
		`uvm_error(get_type_name(), "Failed to get virtual interface");
    	end
    	else begin
      		`uvm_info(get_type_name(), "Virtual interface recieved successfully", UVM_HIGH);
    	end
endfunction

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	super.main_phase(phase);
	`uvm_info(get_type_name() , "__________Starting main phase of rx monitor__________" , UVM_MEDIUM)
	forever begin
		sample_xgmi_frame();
	end
	`uvm_info(get_type_name() , "__________Ending main phase of rx monitor__________" , UVM_MEDIUM)
endtask

//================================
// Task to sample rx xgmii frames
//================================
task sample_xgmi_frame();
	@(posedge xgmi_vif.clk iff xgmi_vif.rstn_as_i && (xgmi_vif.rxvalid));
	if(xgmi_vif.rxd[7:0] == 8'hFB) begin
		`uvm_info(get_type_name() , "=========================================================================" , UVM_NONE)
		`uvm_info(get_type_name() , "                         XGMII MONITOR FOR RX-PCS"                         , UVM_NONE)
		`uvm_info(get_type_name() , "=========================================================================" , UVM_NONE)		
		 
		xgmi_item.RXD = xgmi_vif.rxd;
		xgmi_item.RXC = xgmi_vif.rxc;

		xgmi_item.VALID = xgmi_vif.valid;
		xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		rx_analysis_port.write(xgmi_item);
		rxref_analysis_port.write(xgmi_item);
		`uvm_info(get_type_name() , $sformatf("Start control character (%0h) detected on link" , xgmi_vif.rxd[7:0]) , UVM_NONE)
	end
	else if(xgmi_vif.rxd[39:32] == 8'hFB) begin//if(xgmi_vif.TXD[39:32] == 8'hFB) begin
		`uvm_info(get_type_name() , "=========================================================================" , UVM_NONE)
		`uvm_info(get_type_name() , "                         XGMII MONITOR FOR RX-PCS"                         , UVM_NONE)
		`uvm_info(get_type_name() , "=========================================================================" , UVM_NONE)		
		 
		xgmi_item.RXD = xgmi_vif.rxd;
		xgmi_item.RXC = xgmi_vif.rxc;

		xgmi_item.VALID = xgmi_vif.valid;
		xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		rx_analysis_port.write(xgmi_item);
		rxref_analysis_port.write(xgmi_item);
		`uvm_info(get_type_name() , $sformatf("Start control character (%0h) detected on link" , xgmi_vif.rxd[39:32]) , UVM_MEDIUM)
	end
	else if(xgmi_vif.rxc == 8'h00) begin
		xgmi_item.RXD = xgmi_vif.rxd;
		xgmi_item.RXC = xgmi_vif.rxc;

		xgmi_item.VALID = xgmi_vif.valid;
		xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		rx_analysis_port.write(xgmi_item);
		rxref_analysis_port.write(xgmi_item);
		`uvm_info(get_type_name() , $sformatf("Payload is begin driven on link") , UVM_MEDIUM)
	end
	/*else if(xgmi_vif.rxc == 8'h1 || xgmi_vif.rxc == 8'h2 || xgmi_vif.rxc == 8'h4 || xgmi_vif.rxc == 8'h8 || xgmi_vif.rxc == 8'h10 || xgmi_vif.rxc == 8'h20 || xgmi_vif.rxc == 8'h40 || xgmi_vif.rxc == 8'h40 || xgmi_vif.rxc == 8'h80) begin
		 xgmi_item.RXD = xgmi_vif.rxd;
		 xgmi_item.RXC = xgmi_vif.rxc;

		 xgmi_item.VALID = xgmi_vif.valid;
		 xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		 xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		 rx_analysis_port.write(xgmi_item);
		`uvm_info(get_type_name() , $sformatf("Control is begin driven on link\n") , UVM_MEDIUM)
	end*/
	else if(xgmi_vif.rxd[7:0] == 8'hFD) begin
		xgmi_item.RXD = xgmi_vif.rxd;
		xgmi_item.RXC = xgmi_vif.rxc;

		xgmi_item.VALID = xgmi_vif.valid;
		xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		rx_analysis_port.write(xgmi_item);
		rxref_analysis_port.write(xgmi_item);
		`uvm_info(get_type_name() , $sformatf("Terminate control character (%0h) detected on link" , xgmi_vif.rxd[7:0]) , UVM_MEDIUM);
	end
	else if(xgmi_vif.rxd[15:8] == 8'hFD) begin
		 xgmi_item.RXD = xgmi_vif.rxd;
		 xgmi_item.RXC = xgmi_vif.rxc;

		 xgmi_item.VALID = xgmi_vif.valid;
		 xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		 xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		 rx_analysis_port.write(xgmi_item);
		 rxref_analysis_port.write(xgmi_item);
		 `uvm_info(get_type_name() , $sformatf("Terminate control character (%0h) detected on 2nd octet" , xgmi_vif.rxd[15:8]) , UVM_MEDIUM);
	end
	else if(xgmi_vif.rxd[23:16] == 8'hFD) begin
		 xgmi_item.RXD = xgmi_vif.rxd;
		 xgmi_item.RXC = xgmi_vif.rxc;

		 xgmi_item.VALID = xgmi_vif.valid;
		 xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		 xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		 rx_analysis_port.write(xgmi_item);
		 rxref_analysis_port.write(xgmi_item);
		 `uvm_info(get_type_name() , $sformatf("Terminate control character (%0h) detected on 3rd octet" , xgmi_vif.rxd[23:16]) , UVM_MEDIUM);
	end
	else if(xgmi_vif.rxd[31:24] == 8'hFD) begin
		 xgmi_item.RXD = xgmi_vif.rxd;
		 xgmi_item.RXC = xgmi_vif.rxc;

		 xgmi_item.VALID = xgmi_vif.valid;
		 xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		 xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		 rx_analysis_port.write(xgmi_item);
		 rxref_analysis_port.write(xgmi_item);
		 `uvm_info(get_type_name() , $sformatf("Terminate control character (%0h) detected on 4th octet" , xgmi_vif.rxd[31:24]) , UVM_MEDIUM);
	end
	else if(xgmi_vif.rxd[39:32] == 8'hFD) begin
		 xgmi_item.RXD = xgmi_vif.rxd;
		 xgmi_item.RXC = xgmi_vif.rxc;

		 xgmi_item.VALID = xgmi_vif.valid;
		 xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		 xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		 rx_analysis_port.write(xgmi_item);
		 rxref_analysis_port.write(xgmi_item);
		 `uvm_info(get_type_name() , $sformatf("Terminate control character (%0h) detected on 5th octet" , xgmi_vif.rxd[39:32]) , UVM_MEDIUM);
	end
	else if(xgmi_vif.rxd[47:40] == 8'hFD) begin
		 xgmi_item.RXD = xgmi_vif.rxd;
		 xgmi_item.RXC = xgmi_vif.rxc;

		 xgmi_item.VALID = xgmi_vif.valid;
		 xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		 xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		 rx_analysis_port.write(xgmi_item);
		 rxref_analysis_port.write(xgmi_item);
		 `uvm_info(get_type_name() , $sformatf("Terminate control character (%0h) detected on 6th octet" , xgmi_vif.rxd[47:40]) , UVM_MEDIUM);
	end	
	else if(xgmi_vif.rxd[55:48] == 8'hFD) begin
		 xgmi_item.RXD = xgmi_vif.rxd;
		 xgmi_item.RXC = xgmi_vif.rxc;

		 xgmi_item.VALID = xgmi_vif.valid;
		 xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		 xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		 rx_analysis_port.write(xgmi_item);
		 rxref_analysis_port.write(xgmi_item);
		 `uvm_info(get_type_name() , $sformatf("Terminate control character (%0h) detected on 7th octet" , xgmi_vif.rxd[55:48]) , UVM_MEDIUM);
	end
	else if(xgmi_vif.rxd[63:56] == 8'hFD) begin
		 xgmi_item.RXD = xgmi_vif.rxd;
		 xgmi_item.RXC = xgmi_vif.rxc;

		 xgmi_item.VALID = xgmi_vif.valid;
		 xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		 xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		 rx_analysis_port.write(xgmi_item);
		 rxref_analysis_port.write(xgmi_item);
		 `uvm_info(get_type_name() , $sformatf("Terminate control character (%0h) detected on 8th octet" , xgmi_vif.rxd[63:56]) , UVM_MEDIUM);
	end
	else if(xgmi_vif.rxd == 64'hFEFEFEFEFEFEFEFE) begin
		 xgmi_item.RXD = xgmi_vif.rxd;
		 xgmi_item.RXC = xgmi_vif.rxc;

		 xgmi_item.VALID = xgmi_vif.valid;
		 xgmi_item.SGNL_OK = xgmi_vif.sgnl_ok;
		 xgmi_item.print_rx("RX_MONITOR" , UVM_NONE);
		 rxref_analysis_port.write(xgmi_item);
		 rx_analysis_port.write(xgmi_item);
	end
	else if(xgmi_vif.rxd == 64'h0100009C0100009C) begin
		xgmi_item.RXD = xgmi_vif.rxd;
		xgmi_item.RXC = xgmi_vif.rxc;

		//xgmi_item.VALID = xgmi_vif.VALID;
		//xgmi_item.SGNL_OK = xgmi_vif.SGNL_OK;
		//rxref_analysis_port.write(xgmi_item);
		`uvm_info("LOCAL_FAULT_AT_RX" , $sformatf("RXD = %0h" , xgmi_item.RXD) , UVM_DEBUG)
	end
endtask

endclass
