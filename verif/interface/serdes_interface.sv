////////////////////////////////////////////////////////////////////////////////
//
// Filename : serdes_interface.sv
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
// SerDes interface
//
// ///////////////////////////////////////////////////////////////////////////////

interface serdes_interface(input logic clk , input logic rstn_as_i);
	logic [ 63:0]  serdes;// SerDes connection 
endinterface
