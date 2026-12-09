package XrabiFormalTop;

import RegIf::*;
import Rvfi::*;

interface XrabiFormalIfc;
  (* always_ready *)
  method Bit#(32) applyStrb32(Bit#(32) oldVal, Bit#(32) newVal, Bit#(4) strb);
  (* always_ready *)
  method Bit#(32) rvfiRdX0Data(Bit#(5) rdAddr, Bit#(32) rdVal);
  (* always_ready *)
  method Bit#(32) rvfiRs1X0Data(Bit#(5) rs1Addr, Bit#(32) rs1Val);
endinterface

(* synthesize *)
module mkXrabiFormalTop(XrabiFormalIfc);
  method Bit#(32) applyStrb32(Bit#(32) oldVal, Bit#(32) newVal, Bit#(4) strb);
    return applyStrb(oldVal, newVal, strb);
  endmethod

  method Bit#(32) rvfiRdX0Data(Bit#(5) rdAddr, Bit#(32) rdVal);
    let r = writeRd(rdAddr, rdVal, idle);
    return r.rd_wdata;
  endmethod

  method Bit#(32) rvfiRs1X0Data(Bit#(5) rs1Addr, Bit#(32) rs1Val);
    let r = readRs(rs1Addr, rs1Val, 0, 0, idle);
    return r.rs1_rdata;
  endmethod
endmodule

endpackage
