///////////////////////////////////////////////////////////////////////////////
//
// Filename : serdes_seq_item.sv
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
// Sequence item for SerDes
//
// ///////////////////////////////////////////////////////////////////////////////

class serdes_seq_item extends uvm_sequence_item;

//======================
// SerDes item
//======================
logic     [ 63:0]   serdes;

//======================
// UVM Object Utilities
//======================
`uvm_object_utils_begin(serdes_seq_item)
  `uvm_field_int(serdes    , UVM_HEX+UVM_ALL_ON);
`uvm_object_utils_end

//===============================
// Constructor
//===============================
function new(string name = "serdes_seq_item");
	super.new(name);
endfunction

//==================================
// Functions to print sequence item
//==================================
function void print_serdes(string tag, int verbosity);
      `uvm_info(tag, "--------------------------------------------", verbosity)
      `uvm_info(tag, "                  SerDes Data               ", verbosity)
      `uvm_info(tag, "--------------------------------------------", verbosity)

      `uvm_info(tag, $sformatf("SerDes_data___________0x%0h", serdes),   verbosity)
endfunction

endclass
