////////////////////////////////////////////////////////////////////////////////
//
// Filename : xgmi_interface.sv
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
// XGMII (10G Media Indpendent Interface) 
// SerDes interface
//
// ///////////////////////////////////////////////////////////////////////////////

interface xgmi_interface(input logic clk , input logic rstn_as_i);

logic [ 63:0]     txd;// transmit data
logic [  7:0]     txc;// transmit control
logic [ 63:0]     rxd;// receive data
logic [  7:0]     rxc;// recevie control
logic [  1:0] sgnl_ok;// status of SerDes
logic           valid;// data and control valid

logic 	      rxvalid;// valid data on RX
logic            lock;// lock state of RX
logic           ready;// tells when PCS is ready to accept valid data

logic [ 63:0]  serdes;// SerDes connection 
endinterface
