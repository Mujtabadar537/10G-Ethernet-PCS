////////////////////////////////////////////////////////////////////////////////
//
// Filename : pcs_scoreboard.sv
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
// pcs_scoreboard receives packets from both tx and rx monitors and compare the
// TX and RX frames to ensure frame integrity of PCS .
//
// ///////////////////////////////////////////////////////////////////////////////
`uvm_analysis_imp_decl(_tx)
`uvm_analysis_imp_decl(_rx)
`uvm_analysis_imp_decl(_rxex)

class pcs_scoreboard extends uvm_scoreboard;

//===============================
// Factory registeration
//===============================
`uvm_component_utils(pcs_scoreboard)

//===============================
// Constructor
//===============================
function new(string name = "pcs_scoreboard" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//===============================
// Analysis implementation ports
//===============================
uvm_analysis_imp_rx#(xgmii_seq_item , pcs_scoreboard) rx_analysis_imp_port;
uvm_analysis_imp_rxex#(xgmii_seq_item , pcs_scoreboard) rxex_analysis_imp_port;

//=============================================
// Queues to store actual and expected packets
//=============================================
xgmii_seq_item rx_queue[$];
xgmii_seq_item rxex_queue[$];

xgmii_seq_item rx_clone;
xgmii_seq_item rxex_clone;

//=======================================
// Variables to track match and mismatch
//=======================================
int total;
int match;
int mismatch;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	`uvm_info(get_type_name(), "__________Starting pcs_scoreboard build phase__________", UVM_MEDIUM);	

	//creating analysis implementation ports
	rx_analysis_imp_port = new("rx_analysis_imp_port" , this);
	rxex_analysis_imp_port = new("rxex_analysis_imp_port" , this);

	`uvm_info(get_type_name(), "__________Ending pcs_scoreboard build phase__________", UVM_MEDIUM);
endfunction

//====================================
// Write functions for analysis ports
//====================================
function void write_rx(xgmii_seq_item xgmii_rx);
	$cast(rx_clone , xgmii_rx.clone());
	rx_queue.push_back(rx_clone);
endfunction

function void write_rxex(xgmii_seq_item xgmii_rxex);
	$cast(rxex_clone , xgmii_rxex.clone());
	rxex_queue.push_back(rxex_clone);
endfunction

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	//super.main_phase(phase);
	xgmii_seq_item rxex_seq_item;
	xgmii_seq_item rx_seq_item;

	forever begin
		`uvm_info(get_type_name() , "Waiting for rxex and rx queues to be populated" , UVM_HIGH);
		wait(rxex_queue.size() > 0 && rx_queue.size() > 0);
		// popping queues in seq_item variables
		rxex_seq_item = rxex_queue.pop_front();
		rx_seq_item = rx_queue.pop_front();	
		packet_comparison(rxex_seq_item , rx_seq_item);	
	end
endtask

//==================================
// Check phase
//==================================
function void check_phase(uvm_phase phase);
	super.check_phase(phase);
	
	total = match + mismatch;

	if(mismatch != 0) begin
		`uvm_error("MISMATCH_ERROR" , "Mismatches are reported from scoreboard")
		`uvm_info("SCOREBOARD_STATS",$sformatf("------------------------------------------------------------") , UVM_NONE)
		`uvm_info("SCOREBOARD_STATS",$sformatf("                      PCS SCOREBOARD STATS                  ") , UVM_NONE)
		`uvm_info("SCOREBOARD_STATS",$sformatf("------------------------------------------------------------") , UVM_NONE)
            	`uvm_info("SCOREBOARD_STATS",$sformatf("Total Comparisons : %0d                                     ",total) , UVM_NONE)
		`uvm_info("SCOREBOARD_STATS",$sformatf("Matches           : %0d                                     ",match) , UVM_NONE)
		`uvm_info("SCOREBOARD_STATS",$sformatf("Mismatches        : %0d                                     ",mismatch) , UVM_NONE)
		`uvm_info("SCOREBOARD_STATS",$sformatf("------------------------------------------------------------") , UVM_NONE)
	end
	else if(match == 0 && mismatch == 0)begin
		`uvm_error("NO_COMPARISONS" , "No comparisons are reported by scoreboard")
	end
	else begin 
		`uvm_info("SCOREBOARD_STATS",$sformatf("------------------------------------------------------------") , UVM_NONE)
		`uvm_info("SCOREBOARD_STATS",$sformatf("                      PCS SCOREBOARD STATS                  ") , UVM_NONE)
		`uvm_info("SCOREBOARD_STATS",$sformatf("------------------------------------------------------------") , UVM_NONE)
            	`uvm_info("SCOREBOARD_STATS",$sformatf("Total Comparisons : %0d                                     ",total) , UVM_NONE)
		`uvm_info("SCOREBOARD_STATS",$sformatf("Matches           : %0d                                     ",match) , UVM_NONE)
		`uvm_info("SCOREBOARD_STATS",$sformatf("Mismatches        : %0d                                     ",mismatch) , UVM_NONE)
		`uvm_info("SCOREBOARD_STATS",$sformatf("------------------------------------------------------------\n") , UVM_NONE)
	end
endfunction

//==================================
// Report phase
//==================================
function void report_phase(uvm_phase phase);
	//super.report_phase(phase);
	
	uvm_report_server srvr;
	int uvm_error_count;
	int uvm_fatal_count;
	int uvm_warning_count;

	srvr = uvm_report_server::get_server();
	uvm_error_count = srvr.get_severity_count(UVM_ERROR);
	uvm_fatal_count = srvr.get_severity_count(UVM_FATAL);
	uvm_warning_count = srvr.get_severity_count(UVM_WARNING);

	if(uvm_error_count != 0 || uvm_fatal_count != 0) begin
		`uvm_info("TEST_STATUS",$sformatf("----------------------------------") , UVM_NONE)
		`uvm_info("TEST_STATUS",$sformatf("            TEST FAILED           ") , UVM_NONE)
		`uvm_info("TEST_STATUS",$sformatf("----------------------------------") , UVM_NONE)
	end
	else if(uvm_warning_count != 0) begin
		`uvm_info("TEST_STATUS",$sformatf("----------------------------------") , UVM_NONE)
		`uvm_info("TEST_STATUS",$sformatf("     TEST PASSED WITH WARNINGS    ") , UVM_NONE)
		`uvm_info("TEST_STATUS",$sformatf("----------------------------------") , UVM_NONE)
	end
	else begin
		`uvm_info("TEST_STATUS",$sformatf("----------------------------------") , UVM_NONE)
		`uvm_info("TEST_STATUS",$sformatf("            TEST PASSED           ") , UVM_NONE)
		`uvm_info("TEST_STATUS",$sformatf("----------------------------------") , UVM_NONE)
	end
endfunction

//==================================
// Comparator task
//==================================
task packet_comparison(xgmii_seq_item rx_expected , xgmii_seq_item rx_actual);
	if(rx_actual.RXD == rx_expected.RXD) begin
		`uvm_info("MATCH" , $sformatf("Expected RXD = %0h" , rx_expected.RXD) , UVM_NONE);
		`uvm_info("MATCH" , $sformatf("Actual   RXD = %0h\n" , rx_actual.RXD) , UVM_NONE);
		match++;
	end
	else begin
		`uvm_info("MISMATCH" , $sformatf("Expected RXD = %0h" , rx_expected.RXD) , UVM_NONE);
		`uvm_info("MISMATCH" , $sformatf("Actual   RXD = %0h\n" , rx_actual.RXD) , UVM_NONE);
		mismatch++;
	end
endtask

endclass
