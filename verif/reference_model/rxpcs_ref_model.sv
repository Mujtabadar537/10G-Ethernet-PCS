///////////////////////////////////////////////////////////////////////////////////
//
// Filename : rxpcs_ref_model.sv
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
// 1- rxpcs_ref_model implements behaviorial model for a rx_gearbox , descrambler
// and a decoder that takes data from SerDes and generates expected XGMII output .
// 2- This model also implements PCS-FSM to track the state transitions according to 
// IEEE 802.3 spec
// //////////////////////////////////////////////////////////////////////////////////

`uvm_analysis_imp_decl(_serdes)
`uvm_analysis_imp_decl(_rxref)

class rxpcs_ref_model extends uvm_scoreboard;

//===============================
// Factory registeration
//===============================
`uvm_component_utils(rxpcs_ref_model)

//===============================
// Constructor
//===============================
function new(string name = "rxpcs_ref_model" , uvm_component parent = null);
	super.new(name , parent);
endfunction

//===============================
// Analysis implementation ports
//===============================
uvm_analysis_imp_serdes#(serdes_seq_item , rxpcs_ref_model) serdes_analysis_imp_port;
uvm_analysis_imp_rxref#(xgmii_seq_item , rxpcs_ref_model) rxref_analysis_imp_port;

//===============================
// Analysis ports
//===============================
uvm_analysis_port #(xgmii_seq_item) rxex_analysis_port;

//===================================
// Queue to store serdes data
//===================================
serdes_seq_item serdes_queue[$];
xgmii_seq_item rx_queue[$];
logic [63:0] ex_q[$];

xgmii_seq_item rx_expected;

//===================================
// seq_item to store cloned data
//===================================
serdes_seq_item serdes_clone;
xgmii_seq_item rx_clone;

virtual debug_interface debug_vif;
int payload_size;

typedef enum logic [2:0] {
  RX_INIT,
  RX_C,
  RX_D,
  RX_T,
  RX_E
} rx_state_t;

rx_state_t rx_state;

// Shift register for the descrambler
bit [57:0] desc_state; 

int count;

//===============================
// Build phase
//===============================
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	`uvm_info(get_type_name(), "__________Starting rxpcs_ref_model build phase__________", UVM_MEDIUM);	
	
	// getting debug interface here just to see some signals in waveform
	uvm_config_db#(virtual debug_interface)::get(this , "" , "debug_vif" , debug_vif);	

	//creating analysis implementation ports
	serdes_analysis_imp_port = new("serdes_analysis_imp_port" , this);
	rxref_analysis_imp_port = new("rxref_analysis_imp_port" , this);
	
	// creating sequence item to store expected data from decoder and analysis_port to send expected data to scoreboard 
	rx_expected = xgmii_seq_item::type_id::create("rx_expected");
	rxex_analysis_port = new("rxex_analysis_port" , this);
	
	rx_state = RX_INIT;

	// getting payload size from config_db
	uvm_config_db#(int)::get(null, "", "payload_size", payload_size);
	`uvm_info(get_type_name(), "__________Ending rxpcs_ref_model build phase__________", UVM_MEDIUM);
endfunction

//====================================
// Write functions for analysis ports
//====================================
function void write_serdes(serdes_seq_item serdes);
	$cast(serdes_clone , serdes.clone());
	serdes_queue.push_back(serdes_clone);
endfunction

function void write_rxref(xgmii_seq_item rx);
	$cast(rx_clone , rx.clone());
	rx_queue.push_back(rx_clone);
	count++;
endfunction


//======================================
// Outputs and variables for PCS blocks
//======================================
bit [ 65:0] gearbox_out;// 66 bit output of gearbox
bit [ 63:0] descrambler_out;// 64 bit output of descrambler
bit [  1:0] synch;// variable to store sync header before passing it to descrambler
bit [ 63:0] decoder_out;// output of decoder indicating expected RXD of XGMII
bit [ 65:0] decoder_in;// decoder input is descrambled output with sync header
bit valid_frame;// flag to detect a valid frame {/S/ , PREAMBLE , DATA , /T/} 
int match , mismatch , total;
bit [63:0] fsm_out;
bit in_frame;
logic [63:0] ex;

//===============================
// Main phase
//===============================
task main_phase(uvm_phase phase);
	serdes_seq_item serdes_itm;
	xgmii_seq_item rx_seq_item;

	forever begin
		// waiting for serdes_queue to be populated
		wait(serdes_queue.size() > 0);

		// popping queues in seq_item variables
		serdes_itm = serdes_queue.pop_front();	

		// processing SerDes data 
		if(receiver_gearbox(serdes_itm, gearbox_out)) begin
			//synch = gearbox_out[1:0];
			synch = {gearbox_out[0], gearbox_out[1]};// separating synch header
			debug_vif.sync_header = synch;// driving on debug interface for debugging only
			
    			descrambler(gearbox_out[65:2] , descrambler_out);// descrambling payload
			decoder_in = {descrambler_out , synch};// attaching sync header with descrambled payload
			check_rx_pcs_fsm(decoder_in , fsm_out);// behavorial model for RX state machine
			
			decoder(fsm_out , decoder_in , decoder_out);// giving descrambled data to decoder
			
			// telling the compartor when to compare a frame 
			if(decoder_out[7:0] == 8'hFB || decoder_out[39:32] == 8'hFB) begin
				valid_frame = 1;
			end
			if(decoder_out == 64'h0707070707070707) begin
				valid_frame = 0;
			end

			if(decoder_out == 64'hFEFEFEFEFEFEFEFE) begin
				valid_frame = 1;
			end
			if(terminate_detected(decoder_out)) begin
				valid_frame = 1;	
			end
			
			if(valid_frame) begin
				rx_expected.RXD = decoder_out;
				rxex_analysis_port.write(rx_expected);
			end
			
			/*if(valid_frame) begin
				ex_q.push_back(decoder_out);
    				wait(rx_queue.size() > 0 && ex_q.size() > 0);
    				rx_seq_item = rx_queue.pop_front();
				ex = ex_q.pop_front();
				packet_comparison(ex , rx_seq_item);
			end*/
		end
		else begin
			`uvm_info(get_type_name() , "gearbox returned 0" , UVM_HIGH);
		end
	end
endtask

//===================================
// function to detect terminate char
//===================================
function bit terminate_detected(input bit [63:0] decoder_out);
	if(decoder_out[7:0] == 8'hFD || decoder_out[15:8] == 8'hFD || decoder_out[23:16] == 8'hFD || decoder_out[31:24] == 8'hFD || decoder_out[39:32] == 8'hFD || decoder_out[47:40] == 8'hFD || decoder_out[55:48] == 8'hFD || decoder_out[63:56] == 8'hFD) begin
		return 1;	
	end
	else return 0;
endfunction

//=================================
// Behavorial model for rx_gearbox
//=================================
bit [127:0] bit_accum;// buffer to store 128 bits of incoming data
int         accum_cnt;// counter to accumulate next 64 bits
bit         block_lock;// flag to indicate that lock is achieved
int         sync_hdr_cnt = 0;// counter to count valid sync headers
typedef bit [127 : 0] bit128_t;// user defined bit , used to type cast 64 bit serdes data to 128 bit to prevent any loss of data 

function bit receiver_gearbox(serdes_seq_item itm, output bit [65:0] block_out);
    // Storing the data in 128 bit buffer
    bit_accum |= (bit128_t'(itm.serdes) << accum_cnt);
    accum_cnt += 64;

    // Checking only when data is 66bits or greater in bit_accum
    while (accum_cnt >= 66) begin
        if (!block_lock) begin
            // Detecting valid sync headers
            if (bit_accum[1:0] == 2'b01 || bit_accum[1:0] == 2'b10) begin
                sync_hdr_cnt++; 
                if (sync_hdr_cnt >= 64) begin
                    `uvm_info("receiver_gearbox" , "Lock achieved", UVM_MEDIUM) 
                    block_lock = 1;
                end
                
                // Extract this potential block and slide 66 bits
                block_out = bit_accum[65:0];
                bit_accum >>= 66;
                accum_cnt -= 66;
		//`uvm_info(get_type_name(), $sformatf("Block_out = %h", block_out), UVM_MEDIUM)
                return 1; // Found a valid header
	
            end 
	    // Slipping logic
	    else begin
                sync_hdr_cnt = 0; 
                bit_accum >>= 1;
                accum_cnt -= 1;
                // Loop continues to check next bit alignment
            end
        end 

	// Lock mode
        else begin
            block_out = bit_accum[65:0];
            bit_accum >>= 66;
            accum_cnt -= 66;
            return 1; 
        end
    end
    return 0; // Waiting for more data
endfunction


//==================================
// Behavorial model for descrambler
//==================================
function bit [63:0] descrambler(bit [63:0] scrambled_in , output logic [63:0] descrambled_out);
	for (int i = 0; i < 64; i++) begin
        	// XOR current bit with bits at taps 39 and 58
        	descrambled_out[i] = scrambled_in[i] ^ desc_state[38] ^ desc_state[57];
        	// Update state with the incoming scrambled bit
        	desc_state = {desc_state[56:0], scrambled_in[i]};
    	end
    	return descrambled_out;
endfunction


//==================================
// Behavorial model for decoder
//==================================
function void decoder(input logic [63:0] fsm_out , bit [65:0] decoder_in , output bit [63:0] RXD_ex);
    bit [1:0]  sync;
    bit [7:0]  block_type;
    bit [63:0] payload;

    sync       = decoder_in[1:0];
    block_type = decoder_in[9:2];
    payload    = decoder_in[65:2];
    
    // DATA BLOCK (sync = 01)
    if (sync == 2'b01) begin
        `uvm_info("DECODER", "Payload (data block) detected", UVM_HIGH)
	`uvm_info("decoder" , $sformatf("66b_block = %h  |  Payload = %h  |  synch = %b" ,decoder_in,decoder_in[65:2] , decoder_in[1:0]) , UVM_HIGH);
        RXD_ex = payload;
	`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
        return;
    end

    // INVALID SYNC
    if (sync != 2'b10) begin
        `uvm_error("DECODER", $sformatf("Invalid sync header = %b", sync))
        return;
    end
  
   // RXD expeceted will be all error characters in case of an error case 
   if(fsm_out == 64'hFEFEFEFEFEFEFEFE) begin
	RXD_ex = 64'hFEFEFEFEFEFEFEFE;
   end
   
   else begin
    // CONTROL BLOCK (sync = 10)
    case (block_type)
        // All control blocks
        8'h1E: begin
	    	if(decoder_in[65:10] == '0) begin
            		`uvm_info("decoder" , "Idle frame detected" , UVM_DEBUG)
			`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_DEBUG);
			RXD_ex = (decoder_in >> 2);// removing synch
			RXD_ex = 64'h0707070707070707;// xgmii frame for idles
			`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_DEBUG);
		end
		if(decoder_in[65:10] == 56'h3C78F1E3C78F1E) begin
			`uvm_info("decoder" , "Error frame detected" , UVM_HIGH)
			`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
			RXD_ex = (decoder_in >> 2);// removing synch
			RXD_ex = 64'hFEFEFEFEFEFEFEFE;// xgmii frame for error characters
			`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
		end
        end

        // START at octet 0
        8'h78: begin
		`uvm_info("decoder" , "Start of frame (/S/) detected at 1st octet" , UVM_HIGH)
	    	`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
		RXD_ex = (decoder_in >> 2);// removing synch
		RXD_ex[7:0] = 8'hFB;// xgmii code for /S/
		`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH)
        end

        // TERMINATE at octet 0 
        8'h87: begin
            	`uvm_info("decoder" , "Terminate character /T/ detected at 0th octet ." , UVM_HIGH)
		`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
		RXD_ex = (decoder_in >> 2);// removing synch
		RXD_ex[7:0] = 8'hFD;// xgmii code for /T/
		RXD_ex[63:8] = 57'h07070707070707;
		`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
        end

        // START at octet 4 
        8'h33: begin
            	`uvm_info("decoder" , "Start of frame /S/ detected at 5th octet" , UVM_HIGH)
		`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
		RXD_ex = (decoder_in >> 2);// removing synch
		RXD_ex[31:0] = 32'h07070707;
		RXD_ex[39:32] = 8'hFB; 
		RXD_ex[63:40] = 24'h555555;
		`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
        end

        // TERMINATE at octet 1 
        8'h99: begin
		`uvm_info("decoder" , "Terminate character /T/ detected at 1st octet ." , UVM_HIGH)
		`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
		RXD_ex = (decoder_in >> 2);// removing synch
		RXD_ex[7:0] = 8'hDE;// D0 
		RXD_ex[15:8] = 8'hFD;// xgmii code for /T/
		RXD_ex[63:16] = 48'h070707070707;
		`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
        end

	// TERMINATE at octet 2 
        8'hAA: begin
		`uvm_info("decoder" , "Terminate character /T/ detected at 2nd octet ." , UVM_HIGH)
		`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
		RXD_ex = (decoder_in >> 2);// removing synch
		RXD_ex[15:0] = 16'hDEAD;// D1 , D0 
		RXD_ex[23:16] = 8'hFD;// xgmii code for /T/
		RXD_ex[63:24] = 40'h0707070707;
		`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
        end
	
	// TERMINATE at octet 3
        8'hB4: begin
		`uvm_info("decoder" , "Terminate character /T/ detected at 3rd octet ." , UVM_HIGH)
		`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
		RXD_ex = (decoder_in >> 2);// removing synch
		RXD_ex[23:0] = 24'hDEAD_BE;// D2 , D1 , D0 
		RXD_ex[31:24] = 8'hFD;// xgmii code for /T/
		RXD_ex[63:32] = 32'h07070707;
		`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
        end

	// TERMINATE at octet 4
        8'hCC: begin
		`uvm_info("decoder" , "Terminate character /T/ detected at 4th octet ." , UVM_HIGH)
		`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
		RXD_ex = (decoder_in >> 2);// removing synch
		RXD_ex[31:0] = 32'hDEAD_BEEF;// D3 , D2 , D1 , D0 
		RXD_ex[39:32] = 8'hFD;// xgmii code for /T/
		RXD_ex[63:40] = 24'h070707;
		`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
        end

	// TERMINATE at octet 5
        8'hD2: begin
		`uvm_info("decoder" , "Terminate character /T/ detected at 5th octet ." , UVM_HIGH)
		`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
		RXD_ex = (decoder_in >> 2);// removing synch
		RXD_ex[39:0] = 40'hDEAD_BEEF_DE;// D0 
		RXD_ex[47:40] = 8'hFD;// xgmii code for /T/
		RXD_ex[63:48] = 16'h0707;
		`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
        end

	// TERMINATE at octet 6
        8'hE1: begin
		`uvm_info("decoder" , "Terminate character /T/ detected at 6th octet ." , UVM_HIGH)
		`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
		RXD_ex = (decoder_in >> 2);// removing synch
		RXD_ex[47:0] = 48'hDEAD_BEEF_DEAD;// D0 
		RXD_ex[55:48] = 8'hFD;// xgmii code for /T/
		RXD_ex[63:56] = 8'h07;
		`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
        end

	// TERMINATE at octet 7
        8'hFF: begin
		`uvm_info("decoder" , "Terminate character /T/ detected at 7th octet ." , UVM_HIGH)
		`uvm_info("decoder" , $sformatf("66b_block = %h  |  Block_type_field = %h  |  synch = %b" ,decoder_in,decoder_in[9:2] , decoder_in[1:0]) , UVM_HIGH);
		RXD_ex = (decoder_in >> 2);// removing synch
		RXD_ex[55:0] = 56'hDEAD_BEEF_DEAD_BE;// D0 
		RXD_ex[63:56] = 8'hFD;// xgmii code for /T/
		`uvm_info("decoder" , $sformatf("RXD_ex = %h\n" ,RXD_ex) , UVM_HIGH);
        end
        //---------------------------------
        // Unknown control block
        //---------------------------------
        //default: begin
        //   	`uvm_info("DECODER" , $sformatf("Unknown block_type = %h", block_type) , UVM_MEDIUM)
	//	RXD_ex = 64'hFEFEFEFEFEFEFEFE;
        //end

    endcase
   end
endfunction

//==================================
// Functions for RX-FSM
//==================================
function bit is_sync_valid(bit [65:0] blk);
  return (blk[1:0] == 2'b01 || blk[1:0] == 2'b10);
endfunction

function bit is_data_block(bit [65:0] blk);
  return (blk[1:0] == 2'b01);
endfunction

function bit is_control_block(bit [65:0] blk);
  return (blk[1:0] == 2'b10);
endfunction

function bit is_idle_block(bit [65:0] blk);
  return (is_control_block(blk) && blk[9:2] == 8'h1E && blk[65:10] == '0);
endfunction

function bit is_error_block(bit [65:0] blk);
  return (is_control_block(blk) &&
          blk[9:2] == 8'h1E &&
          blk[65:10] == 56'h3C78F1E3C78F1E);
endfunction

function bit is_start_block(bit [65:0] blk);
  return (is_control_block(blk) &&
          (blk[9:2] == 8'h78 || blk[9:2] == 8'h33));
endfunction

function bit is_terminate_block(bit [65:0] blk);
  return (is_control_block(blk) && 
	 (blk[9:2] == 8'h87 || blk[9:2] == 8'h99 || blk[9:2] == 8'hAA || blk[9:2] == 8'hB4 || blk[9:2] == 8'hCC || blk[9:2] == 8'hD2 || blk[9:2] == 8'hE1 || blk[9:2] == 8'hFF ));
endfunction

function bit is_known_control_block(bit [65:0] blk);
  return ( blk[9:2] inside {8'h1E, 8'h78, 8'h33, 8'h87, 8'h99 , 8'hAA , 8'hB4 , 8'hCC , 8'hD2 , 8'hE1 , 8'hFF});
endfunction


//==================================
// Behavorial model for RX-FSM 
//==================================
task check_rx_pcs_fsm(bit [65:0] blk , output bit [63:0] RXD_ex);

  //==================================
  // Checking validity of synch 
  //==================================
  if (!is_sync_valid(blk)) begin
    	`uvm_error("RX_FSM", $sformatf("Invalid sync header: %b", blk[1:0]))
    	rx_state = RX_E;
    	RXD_ex = 64'hFEFEFEFEFEFEFEFE;
    return;
  end

  if (is_control_block(blk) && !is_known_control_block(blk)) begin
   	`uvm_warning("RX_FSM", $sformatf("Unknown block type field : %h", blk[9:2]))
   	rx_state = RX_E;
   	return;
  end

  if(is_control_block(blk)) begin
	`uvm_info("RX_FSM" , "Control block detected" , UVM_DEBUG)
  end

  case (rx_state)

  //==================================
  // RX_INIT state 
  //==================================
  RX_INIT: begin

    if (is_idle_block(blk)) begin
      	rx_state = RX_C;
    end

    else if (is_start_block(blk)) begin
      	`uvm_info("RX_FSM", "Start block detected by FSM , RX_INIT -> RX_D", UVM_MEDIUM)
      	rx_state = RX_D;
    end

    else if(is_error_block(blk)) begin
	`uvm_info("RX_FSM", "Error block detected in RX_INIT state , RX_INIT -> RX_E", UVM_MEDIUM)
	//RXD_ex = 64'hFEFEFEFEFEFEFEFE;
      	rx_state = RX_E;
    end

    else if(is_data_block(blk)) begin
	`uvm_info("RX_FSM", "Data block detected in RX_INIT state , RX_INIT -> RX_E", UVM_MEDIUM)
	`uvm_info("DATA_IN_RXINIT" , $sformatf("66b_block = %h" , blk) , UVM_MEDIUM)
	RXD_ex = 64'hFEFEFEFEFEFEFEFE;
      	rx_state = RX_E;
    end

    else begin
      	`uvm_warning("RX_FSM" , $sformatf("Unexpected block in RX_INIT: %h", blk))
    end
  end

  //==================================
  // RX_C state 
  //==================================
  RX_C: begin

    if (is_idle_block(blk)) begin
      	`uvm_info("RX_FSM" , "Idle block detected , RX_C -> RX_C" , UVM_DEBUG)
    end

    else if (is_start_block(blk)) begin
      	`uvm_info("RX_FSM", "Start block detected by FSM", UVM_MEDIUM)
      	rx_state = RX_D;
    end

    else if (is_data_block(blk)) begin
      	`uvm_info("RX_FSM", "Data block detected in RX_C state , RX_C -> RX_E", UVM_MEDIUM)
	RXD_ex = 64'hFEFEFEFEFEFEFEFE;
      	rx_state = RX_E;
    end

    else if (is_terminate_block(blk)) begin
      	`uvm_info("RX_FSM", "Terminate character detected in RX_C state , RX_C -> RX_E", UVM_MEDIUM)
	RXD_ex = 64'hFEFEFEFEFEFEFEFE;
      	rx_state = RX_E;
    end

    else if (is_error_block(blk)) begin
      	`uvm_info("RX_FSM", "Error character detected in RX_C state , RX_C -> RX_E", UVM_MEDIUM)
	//RXD_ex = 64'hFEFEFEFEFEFEFEFE;
      	rx_state = RX_E;
    end
  end

  //==================================
  // RX_D state 
  //==================================
  RX_D: begin

    if (is_data_block(blk)) begin
      	`uvm_info("RX_FSM" , "Staying in RX_D state , RX_D -> RX_D" , UVM_MEDIUM)
    end

    else if (is_terminate_block(blk)) begin
      	`uvm_info("RX_FSM", "Terminate character detected in RX_D , RX_D -> RX_T", UVM_MEDIUM)
      	rx_state = RX_T;
    end

    else if (is_idle_block(blk)) begin
      	`uvm_info("RX_FSM", "Idle detected inside RX_D , RX_D -> RX_E" , UVM_MEDIUM)
      	RXD_ex = 64'hFEFEFEFEFEFEFEFE;
	rx_state = RX_E;
    end

    else if (is_start_block(blk)) begin
      	`uvm_info("RX_FSM", "Start detected inside RX_D , RX_D -> RX_E", UVM_MEDIUM)
      	RXD_ex = 64'hFEFEFEFEFEFEFEFE;
	rx_state = RX_E;
    end

    else if (is_error_block(blk)) begin
      	`uvm_info("RX_FSM", "Error block detected inside RX_D , RX_D -> RX_E", UVM_MEDIUM)
      	//RXD_ex = 64'hFEFEFEFEFEFEFEFE;
	rx_state = RX_E;
    end
  end

  //==================================
  // RX_T state 
  //==================================
  RX_T: begin

    if (is_idle_block(blk)) begin
      	`uvm_info("RX_FSM" , "Idle block detected , RX_T -> RX_C" , UVM_DEBUG)
      	rx_state = RX_C;
    end

    else if (is_start_block(blk)) begin
      	`uvm_info("RX_FSM", "Start block detected in RX_T state , RX_T -> RX_D", UVM_MEDIUM)
      	rx_state = RX_D;
    end

    else begin
      	`uvm_warning("RX_FSM" , $sformatf("Unexpected block in RX_T: %h", blk))
    end
  end

  //==================================
  // RX_E state 
  //==================================
  RX_E: begin

    if (is_idle_block(blk)) begin
      	`uvm_info("RX_FSM" , "Idle block detected , RX_E -> RX_C" , UVM_DEBUG)
      	rx_state = RX_C;
    end
    else if(is_data_block(blk)) begin
	`uvm_info("RX_FSM", "Data block detected by FSM , RX_E -> RX_D", UVM_MEDIUM)
      	rx_state = RX_D;
    end
    else if (is_error_block(blk)) begin
      	`uvm_info("RX_FSM" , "Staying in RX_E state , RX_E -> RX_E" , UVM_MEDIUM)
    end

    else begin
      	`uvm_info("RX_FSM" , "Staying in RX_E state , RX_E -> RX_E" , UVM_MEDIUM)
	//RXD_ex = 64'hFEFEFEFEFEFEFEFE; 
    end
  end

  endcase

endtask

endclass
