package XrabiTb;

import XrabiCfg::*;
import ChanAbi::*;
import SysAtom::*;
import RegIf::*;
import MemIf::*;
import Stream::*;
import CohIf::*;
import D2DIf::*;
import EventIf::*;
import SysIf::*;
import Pad::*;
import TechAbi::*;
import SocketAbi::*;
import Rvfi::*;
import RvfiPins::*;

(* synthesize *)
module mkXrabiTb(Empty);
  Reg#(Bit#(4)) step <- mkReg(0);

  rule test_contracts;
    if (step == 0) begin
      // RegIf applyStrb lane check across configured DW
      Bit#(DW) base = 0;
      Bit#(DW) newv = ~0;
      Bit#(TDiv#(DW, 8)) strb = 1;
      Bit#(DW) masked = applyStrb(base, newv, strb);
      if (masked[7:0] != 8'hFF || (masked >> 8) != 0) begin
        $display("FAIL applyStrb masked=%h", masked);
        $finish(1);
      end

      // RVFI x0 invariants
      let r1 = writeRd(0, 32'hDEAD_BEEF, idle);
      let r2 = readRs(0, 32'h1234_5678, 5, 32'hAAAA_BBBB, r1);
      if (r2.rd_wdata != 0 || r2.rs1_rdata != 0 || r2.rs2_rdata != 32'hAAAA_BBBB) begin
        $display("FAIL RVFI x0 invariant");
        $finish(1);
      end

      // Sublayer 1A/1B struct/enum elaboration
      PortSigma sig = sigmaCombinational;
      MemReq#(AW, DW, 4) mreq = defaultMemReq(0, False, 0, 0);
      CohAcquire#(AW, 4) caq = CohAcquire {
        addr: 0, fromPerm: PermNone, toPerm: PermTip, srcId: 1, dirty: False
      };
      D2DFlit#(64) df = D2DFlit { vc: 0, linkId: 1, payload: 64'hCAFE, last: True };
      TechSramReq#(AW, DW) sreq = TechSramReq { addr: 0, write: True, wdata: 0, wstrb: 0 };
      if (!sig.reqToRdy || mreq.burst != 1 || caq.toPerm != PermTip || !df.last || !sreq.write) begin
        $display("FAIL struct check");
        $finish(1);
      end
      $display("PASS XrabiTb: 1A/1B/1C contracts verified (AW=%0d DW=%0d)", valueOf(AW), valueOf(DW));
      $finish(0);
    end
    step <= step + 1;
  endrule
endmodule

endpackage
